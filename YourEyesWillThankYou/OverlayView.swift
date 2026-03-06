import SwiftUI

// MARK: - Seeded RNG (deterministic, no flicker)
struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        // xorshift64
        state ^= state &<< 13
        state ^= state &>> 7
        state ^= state &<< 17
        return state
    }
}

// MARK: - Overlay View
struct OverlayView: View {
    let textureType: TextureType
    let screenSize: CGSize

    var body: some View {
        Canvas { context, size in
            switch textureType {
            case .paper:
                drawPaper(context: context, size: size)
            case .burlap:
                drawBurlap(context: context, size: size)
            case .filmGrain:
                drawFilmGrain(context: context, size: size)
            }
        }
        .frame(width: screenSize.width, height: screenSize.height)
        .allowsHitTesting(false)
    }

    // MARK: - Paper Texture
    private func drawPaper(context: GraphicsContext, size: CGSize) {
        let w = size.width
        let h = size.height
        var rng = SeededRNG(seed: 42)

        // Warm paper base tint
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .color(Color(red: 1.0, green: 0.97, blue: 0.90, opacity: 0.07))
        )

        // Thin wavy horizontal fiber lines
        let lineCount = Int(h / 3)
        for i in 0..<lineCount {
            let y = Double(i) * 3.0
            var path = Path()
            path.move(to: CGPoint(x: 0, y: y))

            var x: Double = 0
            while x < w {
                let wobble = Double(rng.nextFloat()) * 1.5 - 0.75
                x += Double(rng.nextFloat()) * 6.0 + 2.0
                path.addLine(to: CGPoint(x: min(x, w), y: y + wobble))
            }

            let alpha = Double(rng.nextFloat()) * 0.025 + 0.008
            let brown = Double(rng.nextFloat()) * 0.15 + 0.3
            context.stroke(
                path,
                with: .color(Color(red: brown, green: brown * 0.8, blue: brown * 0.5, opacity: alpha)),
                lineWidth: Double(rng.nextFloat()) * 0.4 + 0.2
            )
        }

        // Scattered noise dots
        let dotCount = Int(w * h / 200)
        for _ in 0..<dotCount {
            let x = Double(rng.nextFloat()) * w
            let y = Double(rng.nextFloat()) * h
            let r = Double(rng.nextFloat()) * 0.8 + 0.2
            let alpha = Double(rng.nextFloat()) * 0.03 + 0.005
            let shade = Double(rng.nextFloat()) * 0.3 + 0.25

            context.fill(
                Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                with: .color(Color(red: shade, green: shade * 0.85, blue: shade * 0.6, opacity: alpha))
            )
        }
    }

    // MARK: - Burlap Texture
    private func drawBurlap(context: GraphicsContext, size: CGSize) {
        let w = size.width
        let h = size.height
        var rng = SeededRNG(seed: 137)

        // Earthy base tint
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .color(Color(red: 0.95, green: 0.90, blue: 0.78, opacity: 0.06))
        )

        let spacing: Double = 4.0

        // Horizontal threads
        let hCount = Int(h / spacing)
        for i in 0..<hCount {
            let y = Double(i) * spacing
            var path = Path()
            path.move(to: CGPoint(x: 0, y: y))

            var x: Double = 0
            while x < w {
                let wobble = Double(rng.nextFloat()) * 2.0 - 1.0
                x += Double(rng.nextFloat()) * 4.0 + 2.0
                path.addLine(to: CGPoint(x: min(x, w), y: y + wobble))
            }

            let alpha = Double(rng.nextFloat()) * 0.02 + 0.01
            let shade = Double(rng.nextFloat()) * 0.15 + 0.35
            context.stroke(
                path,
                with: .color(Color(red: shade, green: shade * 0.82, blue: shade * 0.55, opacity: alpha)),
                lineWidth: Double(rng.nextFloat()) * 0.6 + 0.3
            )
        }

        // Vertical threads
        let vCount = Int(w / spacing)
        for i in 0..<vCount {
            let x = Double(i) * spacing
            var path = Path()
            path.move(to: CGPoint(x: x, y: 0))

            var y: Double = 0
            while y < h {
                let wobble = Double(rng.nextFloat()) * 2.0 - 1.0
                y += Double(rng.nextFloat()) * 4.0 + 2.0
                path.addLine(to: CGPoint(x: x + wobble, y: min(y, h)))
            }

            let alpha = Double(rng.nextFloat()) * 0.02 + 0.01
            let shade = Double(rng.nextFloat()) * 0.15 + 0.35
            context.stroke(
                path,
                with: .color(Color(red: shade, green: shade * 0.82, blue: shade * 0.55, opacity: alpha)),
                lineWidth: Double(rng.nextFloat()) * 0.6 + 0.3
            )
        }
    }

    // MARK: - Film Grain Texture
    private func drawFilmGrain(context: GraphicsContext, size: CGSize) {
        let w = size.width
        let h = size.height
        var rng = SeededRNG(seed: 7919)

        let dotCount = Int(w * h / 80)
        for _ in 0..<dotCount {
            let x = Double(rng.nextFloat()) * w
            let y = Double(rng.nextFloat()) * h
            let r = Double(rng.nextFloat()) * 1.0 + 0.3
            let bright = Double(rng.nextFloat())
            let shade = bright > 0.5 ? 0.85 : 0.15
            let alpha = Double(rng.nextFloat()) * 0.04 + 0.008

            context.fill(
                Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                with: .color(Color(white: shade, opacity: alpha))
            )
        }
    }
}

// MARK: - SeededRNG helpers
extension SeededRNG {
    mutating func nextFloat() -> Float {
        return Float(next() & 0xFFFFFF) / Float(0xFFFFFF)
    }
}
