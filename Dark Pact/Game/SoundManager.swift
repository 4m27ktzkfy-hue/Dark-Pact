import AVFoundation

/// Синтезированный в коде звук: гул-эмбиент храма, удар при тапе, колокол на события.
/// Без внешних файлов — все буферы генерируются в памяти.
/// Если у устройства или симулятора нет доступного аудиовыхода, звук тихо отключается.
@MainActor
final class SoundManager {
    static let shared = SoundManager()
    private init() {}

    private var engine: AVAudioEngine?
    private var ambientPlayer: AVAudioPlayerNode?
    private var sfxPlayer: AVAudioPlayerNode?
    private var ambientBuffer: AVAudioPCMBuffer?
    private var tapBuffer: AVAudioPCMBuffer?
    private var bellBuffer: AVAudioPCMBuffer?
    private var unavailable = false

    // MARK: Публичное API

    func updateAmbient(on: Bool, volume: Double) {
        if on {
            startAmbient(volume: volume)
        } else {
            stopAmbient()
        }
    }

    func playTap() {
        setupIfNeeded()
        play(buffer: tapBuffer)
    }

    func playBell() {
        setupIfNeeded()
        play(buffer: bellBuffer)
    }

    func pauseAll() {
        engine?.pause()
    }

    // MARK: Движок

    private func setupIfNeeded() {
        guard engine == nil, !unavailable else { return }
        let newEngine = AVAudioEngine()
        let ambient = AVAudioPlayerNode()
        let sfx = AVAudioPlayerNode()
        newEngine.attach(ambient)
        newEngine.attach(sfx)

        // В симуляторе без аудиоустройства формат выхода может быть нулевым.
        // Тогда звук просто не включаем — приложение работает дальше без него.
        let hw = newEngine.outputNode.outputFormat(forBus: 0)
        guard hw.sampleRate > 0, hw.channelCount > 0 else {
            unavailable = true
            return
        }
        let channels = min(2, max(1, hw.channelCount))
        guard let format = AVAudioFormat(standardFormatWithSampleRate: hw.sampleRate, channels: channels) else {
            unavailable = true
            return
        }

        // Плееры и буферы используют один и тот же формат — иначе scheduleBuffer падает.
        newEngine.connect(ambient, to: newEngine.mainMixerNode, format: format)
        newEngine.connect(sfx, to: newEngine.mainMixerNode, format: format)

        ambientBuffer = Self.makeAmbientBuffer(format: format)
        tapBuffer = Self.makeTapBuffer(format: format)
        bellBuffer = Self.makeBellBuffer(format: format)

        engine = newEngine
        ambientPlayer = ambient
        sfxPlayer = sfx
    }

    private func ensureRunning() -> Bool {
        guard let engine = engine else { return false }
        if engine.isRunning { return true }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            // Сессия не критична для запуска движка — пробуем стартовать как есть.
        }
        engine.prepare()
        do {
            try engine.start()
            return true
        } catch {
            return false
        }
    }

    private func startAmbient(volume: Double) {
        setupIfNeeded()
        guard let ambient = ambientPlayer, let buffer = ambientBuffer else { return }
        ambient.volume = Float(volume) * 0.6
        guard ensureRunning() else { return }
        if !ambient.isPlaying {
            ambient.scheduleBuffer(buffer, at: nil, options: .loops)
            ambient.play()
        }
    }

    private func stopAmbient() {
        guard let engine = engine, let ambient = ambientPlayer else { return }
        if ambient.isPlaying {
            ambient.stop()
        }
        engine.pause()
    }

    private func play(buffer: AVAudioPCMBuffer?) {
        guard let sfx = sfxPlayer, let buffer = buffer else { return }
        guard ensureRunning() else { return }
        sfx.scheduleBuffer(buffer)
        if !sfx.isPlaying {
            sfx.play()
        }
    }

    // MARK: Генерация буферов

    private static func makeBuffer(
        format: AVAudioFormat,
        duration: Double,
        sample: (_ index: Int, _ sampleRate: Double) -> Double
    ) -> AVAudioPCMBuffer? {
        let sampleRate = format.sampleRate
        let frames = AVAudioFrameCount(max(1, sampleRate * duration))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else { return nil }
        buffer.frameLength = frames
        guard let data = buffer.floatChannelData else { return nil }
        let channelCount = Int(format.channelCount)
        for ch in 0..<channelCount {
            let ptr = data[ch]
            for i in 0..<Int(frames) {
                ptr[i] = Float(sample(i, sampleRate))
            }
        }
        return buffer
    }

    /// Гул храма: низкие обертоны с медленным дыханием. Все частоты дают целое
    /// число циклов на длину буфера — стык бесшовный.
    private static func makeAmbientBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        makeBuffer(format: format, duration: 6) { i, sr in
            let t = Double(i) / sr
            let breath = 0.72 + 0.28 * sin(2 * .pi * (2.0 / 6.0) * t)
            var v = 0.55 * sin(2 * .pi * 55 * t)
            v += 0.30 * sin(2 * .pi * 82.5 * t + 1.1)
            v += 0.16 * sin(2 * .pi * 110 * t + 2.3)
            return v * breath * 0.35
        }
    }

    /// Короткий удар по алтарю: падающий тон с быстрым затуханием.
    private static func makeTapBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        makeBuffer(format: format, duration: 0.09) { i, sr in
            let t = Double(i) / sr
            let attack = min(1.0, t / 0.004)
            let envelope = exp(-t * 45)
            let frequency = 320 - 180 * min(1, t / 0.09)
            let v = sin(2 * .pi * frequency * t) * envelope
            return v * attack * 0.5
        }
    }

    /// Колокол: набор негармоничных обертонов с долгим затуханием.
    private static func makeBellBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let partials: [(Double, Double, Double)] = [
            (196.0, 1.00, 1.9),
            (392.4, 0.55, 2.6),
            (470.4, 0.45, 3.1),
            (588.0, 0.30, 3.8),
            (816.4, 0.18, 4.4),
        ]
        return makeBuffer(format: format, duration: 2.2) { i, sr in
            let t = Double(i) / sr
            var v = 0.0
            for (f, a, d) in partials {
                v += a * sin(2 * .pi * f * t) * exp(-t * d)
            }
            let attack = min(1.0, t / 0.006)
            return v * attack * 0.4
        }
    }
}
