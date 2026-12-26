import AVFoundation

/// Минималистичный синтезированный звук: очень тихий низкий гул храма,
/// мягкий короткий тап и такой же короткий низкий отклик на события.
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
    private var confirmBuffer: AVAudioPCMBuffer?
    private var lastTapAt = Date.distantPast
    private var lastConfirmAt = Date.distantPast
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
        let now = Date()
        guard now.timeIntervalSince(lastTapAt) >= 0.045 else { return }
        lastTapAt = now
        setupIfNeeded()
        play(buffer: tapBuffer)
    }

    /// Короткий мягкий отклик на покупку или событие. Без звона и высоких тонов.
    func playBell() {
        let now = Date()
        guard now.timeIntervalSince(lastConfirmAt) >= 0.12 else { return }
        lastConfirmAt = now
        setupIfNeeded()
        play(buffer: confirmBuffer)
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
        confirmBuffer = Self.makeConfirmBuffer(format: format)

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
        ambient.volume = Float(volume) * 0.26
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
        // Новый отклик заменяет предыдущий, чтобы звуки не наслаивались.
        sfx.stop()
        sfx.scheduleBuffer(buffer, at: nil, options: .interrupts)
        sfx.play()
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

    /// Тихий низкий гул храма: два простых тона без высоких обертонов.
    private static func makeAmbientBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        makeBuffer(format: format, duration: 8) { i, sr in
            let t = Double(i) / sr
            let breath = 0.75 + 0.25 * sin(2 * .pi * (1.5 / 8.0) * t)
            var v = 0.60 * sin(2 * .pi * 48 * t)
            v += 0.22 * sin(2 * .pi * 72 * t + 0.9)
            return v * breath * 0.22
        }
    }

    /// Мягкий короткий тап по алтарю.
    private static func makeTapBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        makeBuffer(format: format, duration: 0.055) { i, sr in
            let t = Double(i) / sr
            let attack = min(1.0, t / 0.003)
            let envelope = exp(-t * 70)
            let frequency = 175 - 65 * min(1, t / 0.055)
            let v = sin(2 * .pi * frequency * t) * envelope
            return v * attack * 0.24
        }
    }

    /// Спокойный низкий отклик на действие: один тон с быстрым затуханием.
    private static func makeConfirmBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        makeBuffer(format: format, duration: 0.11) { i, sr in
            let t = Double(i) / sr
            let attack = min(1.0, t / 0.004)
            let envelope = exp(-t * 34)
            let frequency = 196 - 28 * min(1, t / 0.11)
            let v = sin(2 * .pi * frequency * t) * envelope
            return v * attack * 0.26
        }
    }
}
