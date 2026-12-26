import SwiftUI

/// Крупный пиксельный силуэт/эмблема чужой секты в её палитре.
struct RaidTargetArt: View {
    let def: RaidTargetDef
    var size: CGFloat = 72

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(def.palette.secondary.opacity(0.22))
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .fill(Color.black.opacity(0.35))
            RoundedRectangle(cornerRadius: UIStyle.smallRadius)
                .stroke(def.palette.primary.opacity(0.9), lineWidth: 2)
            Canvas { context, canvasSize in
                let glyph = def.glyph
                guard !glyph.isEmpty else { return }
                let rows = glyph.count
                let cols = glyph.map(\.count).max() ?? 9
                let cell = min(canvasSize.width / CGFloat(cols), canvasSize.height / CGFloat(rows))
                let ox = (canvasSize.width - cell * CGFloat(cols)) / 2
                let oy = (canvasSize.height - cell * CGFloat(rows)) / 2
                for (y, row) in glyph.enumerated() {
                    for (x, ch) in row.enumerated() {
                        let color: Color?
                        switch ch {
                        case "#": color = def.palette.primary
                        case "o": color = def.palette.secondary
                        default: color = nil
                        }
                        guard let color else { continue }
                        context.fill(
                            Path(CGRect(x: ox + CGFloat(x) * cell,
                                        y: oy + CGFloat(y) * cell,
                                        width: cell,
                                        height: cell)),
                            with: .color(color)
                        )
                    }
                }
            }
            .padding(size * 0.16)
        }
        .frame(width: size, height: size)
        .shadow(color: def.palette.primary.opacity(0.35), radius: 4, x: 0, y: 2)
    }
}
