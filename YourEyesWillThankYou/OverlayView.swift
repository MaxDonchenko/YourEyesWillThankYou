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
    let intensity: Intensity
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
            case .space:
                drawSpace(context: context, size: size)
            case .eyelash:
                drawEyelash(context: context, size: size)
            }
        }
        .frame(width: screenSize.width, height: screenSize.height)
        .allowsHitTesting(false)
    }

    private func alpha(_ rng: inout SeededRNG) -> Double {
        let base = Double(rng.nextFloat()) * 0.06 + 0.015
        return min(base * intensity.alphaMultiplier, 1.0)
    }

    // MARK: - Paper Texture
    private func drawPaper(context: GraphicsContext, size: CGSize) {
        let w = size.width
        let h = size.height
        var rng = SeededRNG(seed: 42)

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

            let a = alpha(&rng)
            let lw = Double(rng.nextFloat()) * 0.4 + 0.2
            context.stroke(path, with: .color(Color(white: 0.15, opacity: a)), lineWidth: lw)
            context.stroke(path, with: .color(Color(white: 0.85, opacity: a)), lineWidth: lw)
        }

        // Scattered noise dots
        let dotCount = Int(w * h / 200)
        for _ in 0..<dotCount {
            let x = Double(rng.nextFloat()) * w
            let y = Double(rng.nextFloat()) * h
            let r = Double(rng.nextFloat()) * 0.8 + 0.2
            let a = alpha(&rng)
            let ellipse = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))

            context.fill(ellipse, with: .color(Color(white: 0.15, opacity: a)))
            context.fill(ellipse, with: .color(Color(white: 0.85, opacity: a)))
        }
    }

    // MARK: - Burlap Texture
    private func drawBurlap(context: GraphicsContext, size: CGSize) {
        let w = size.width
        let h = size.height
        var rng = SeededRNG(seed: 137)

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

            let a = alpha(&rng)
            let lw = Double(rng.nextFloat()) * 0.6 + 0.3
            context.stroke(path, with: .color(Color(white: 0.15, opacity: a)), lineWidth: lw)
            context.stroke(path, with: .color(Color(white: 0.85, opacity: a)), lineWidth: lw)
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

            let a = alpha(&rng)
            let lw = Double(rng.nextFloat()) * 0.6 + 0.3
            context.stroke(path, with: .color(Color(white: 0.15, opacity: a)), lineWidth: lw)
            context.stroke(path, with: .color(Color(white: 0.85, opacity: a)), lineWidth: lw)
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
            let a = alpha(&rng)
            let ellipse = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))

            context.fill(ellipse, with: .color(Color(white: 0.15, opacity: a)))
            context.fill(ellipse, with: .color(Color(white: 0.85, opacity: a)))
        }
    }

    // MARK: - Space Texture
    private func drawSpace(context: GraphicsContext, size: CGSize) {
        let w = size.width
        let h = size.height
        var rng = SeededRNG(seed: 3571)

        // --- Isolated tiny star dots ---
        let starCount = Int(w * h / 300)
        for _ in 0..<starCount {
            let x = Double(rng.nextFloat()) * w
            let y = Double(rng.nextFloat()) * h
            let r = Double(rng.nextFloat()) * 0.6 + 0.2
            let a = alpha(&rng)
            let dot = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
            context.fill(dot, with: .color(Color(white: 0.15, opacity: a)))
            context.fill(dot, with: .color(Color(white: 0.85, opacity: a)))
        }

        // --- Star clusters (groups of dots near a center) ---
        let clusterCount = Int(w * h / 80000)
        for _ in 0..<clusterCount {
            let cx = Double(rng.nextFloat()) * w
            let cy = Double(rng.nextFloat()) * h
            let members = Int(rng.nextFloat() * 20) + 10
            let spread = Double(rng.nextFloat()) * 30 + 15

            for _ in 0..<members {
                let ox = (Double(rng.nextFloat()) - 0.5) * spread * 2
                let oy = (Double(rng.nextFloat()) - 0.5) * spread * 2
                let r = Double(rng.nextFloat()) * 0.8 + 0.2
                let a = alpha(&rng)
                let dot = Path(ellipseIn: CGRect(x: cx + ox - r, y: cy + oy - r, width: r * 2, height: r * 2))
                context.fill(dot, with: .color(Color(white: 0.15, opacity: a)))
                context.fill(dot, with: .color(Color(white: 0.85, opacity: a)))
            }
        }

        // --- 4-point stars (cross shape, brighter) ---
        let brightStarCount = Int(w * h / 20000)
        for _ in 0..<brightStarCount {
            let cx = Double(rng.nextFloat()) * w
            let cy = Double(rng.nextFloat()) * h
            let arm = Double(rng.nextFloat()) * 4.0 + 2.0
            let a = alpha(&rng) * 1.5

            // Horizontal arm
            var hPath = Path()
            hPath.move(to: CGPoint(x: cx - arm, y: cy))
            hPath.addLine(to: CGPoint(x: cx + arm, y: cy))
            context.stroke(hPath, with: .color(Color(white: 0.15, opacity: a)), lineWidth: 0.5)
            context.stroke(hPath, with: .color(Color(white: 0.85, opacity: a)), lineWidth: 0.5)

            // Vertical arm
            var vPath = Path()
            vPath.move(to: CGPoint(x: cx, y: cy - arm))
            vPath.addLine(to: CGPoint(x: cx, y: cy + arm))
            context.stroke(vPath, with: .color(Color(white: 0.15, opacity: a)), lineWidth: 0.5)
            context.stroke(vPath, with: .color(Color(white: 0.85, opacity: a)), lineWidth: 0.5)

            // Center dot
            let cr = Double(rng.nextFloat()) * 0.8 + 0.4
            let center = Path(ellipseIn: CGRect(x: cx - cr, y: cy - cr, width: cr * 2, height: cr * 2))
            context.fill(center, with: .color(Color(white: 0.15, opacity: a)))
            context.fill(center, with: .color(Color(white: 0.85, opacity: a)))
        }

        // --- Comets (line with tapered tail) ---
        let cometCount = Int(w * h / 200000) + 2
        for _ in 0..<cometCount {
            let cx = Double(rng.nextFloat()) * w
            let cy = Double(rng.nextFloat()) * h
            let angle = Double(rng.nextFloat()) * .pi * 2
            let tailLen = Double(rng.nextFloat()) * 40 + 20
            let segments = 8

            for s in 0..<segments {
                let t0 = Double(s) / Double(segments)
                let t1 = Double(s + 1) / Double(segments)
                let x0 = cx + cos(angle) * tailLen * t0
                let y0 = cy + sin(angle) * tailLen * t0
                let x1 = cx + cos(angle) * tailLen * t1
                let y1 = cy + sin(angle) * tailLen * t1
                let fade = 1.0 - t0
                let a = alpha(&rng) * fade * 1.5
                let lw = fade * 1.2 + 0.2

                var seg = Path()
                seg.move(to: CGPoint(x: x0, y: y0))
                seg.addLine(to: CGPoint(x: x1, y: y1))
                context.stroke(seg, with: .color(Color(white: 0.15, opacity: a)), lineWidth: lw)
                context.stroke(seg, with: .color(Color(white: 0.85, opacity: a)), lineWidth: lw)
            }

            // Comet head
            let hr = Double(rng.nextFloat()) * 1.0 + 0.6
            let ha = alpha(&rng) * 1.5
            let head = Path(ellipseIn: CGRect(x: cx - hr, y: cy - hr, width: hr * 2, height: hr * 2))
            context.fill(head, with: .color(Color(white: 0.15, opacity: ha)))
            context.fill(head, with: .color(Color(white: 0.85, opacity: ha)))
        }

        // --- Planets (larger circles with a ring) ---
        let planetCount = Int(w * h / 500000) + 1
        for _ in 0..<planetCount {
            let cx = Double(rng.nextFloat()) * w
            let cy = Double(rng.nextFloat()) * h
            let pr = Double(rng.nextFloat()) * 3.0 + 2.0
            let a = alpha(&rng) * 1.2

            // Planet body
            let body = Path(ellipseIn: CGRect(x: cx - pr, y: cy - pr, width: pr * 2, height: pr * 2))
            context.fill(body, with: .color(Color(white: 0.15, opacity: a)))
            context.fill(body, with: .color(Color(white: 0.85, opacity: a)))

            // Ring (ellipse wider than tall)
            let ringW = pr * 2.8
            let ringH = pr * 0.7
            let ring = Path(ellipseIn: CGRect(x: cx - ringW, y: cy - ringH, width: ringW * 2, height: ringH * 2))
            context.stroke(ring, with: .color(Color(white: 0.15, opacity: a * 0.7)), lineWidth: 0.6)
            context.stroke(ring, with: .color(Color(white: 0.85, opacity: a * 0.7)), lineWidth: 0.6)
        }
    }

    // MARK: - Eyelash Texture
    private func drawEyelash(context: GraphicsContext, size: CGSize) {
        let w = size.width
        let h = size.height
        var rng = SeededRNG(seed: 4219)

        let hairCount = Int(w * h / 4000)
        for _ in 0..<hairCount {
            let x = Double(rng.nextFloat()) * w
            let y = Double(rng.nextFloat()) * h
            let len = Double(rng.nextFloat()) * 25 + 8
            let angle = Double(rng.nextFloat()) * .pi * 2
            let curve = (Double(rng.nextFloat()) - 0.5) * 0.8
            let a = alpha(&rng)
            let lw = Double(rng.nextFloat()) * 0.5 + 0.15

            // Each hair is a 3-point quadratic curve
            let ex = x + cos(angle) * len
            let ey = y + sin(angle) * len
            let perpAngle = angle + .pi / 2
            let cx0 = (x + ex) / 2 + cos(perpAngle) * len * curve
            let cy0 = (y + ey) / 2 + sin(perpAngle) * len * curve

            var path = Path()
            path.move(to: CGPoint(x: x, y: y))
            path.addQuadCurve(to: CGPoint(x: ex, y: ey),
                              control: CGPoint(x: cx0, y: cy0))

            context.stroke(path, with: .color(Color(white: 0.15, opacity: a)), lineWidth: lw)
            context.stroke(path, with: .color(Color(white: 0.85, opacity: a)), lineWidth: lw)
        }

        // Clusters — small clumps of hairs radiating from a point
        let clumpCount = Int(w * h / 120000)
        for _ in 0..<clumpCount {
            let cx = Double(rng.nextFloat()) * w
            let cy = Double(rng.nextFloat()) * h
            let members = Int(rng.nextFloat() * 6) + 3
            let baseAngle = Double(rng.nextFloat()) * .pi * 2
            let spread = Double(rng.nextFloat()) * 0.6 + 0.3

            for j in 0..<members {
                let angle = baseAngle + (Double(j) / Double(members) - 0.5) * spread
                let len = Double(rng.nextFloat()) * 20 + 10
                let curve = (Double(rng.nextFloat()) - 0.5) * 0.6
                let a = alpha(&rng)
                let lw = Double(rng.nextFloat()) * 0.5 + 0.2

                let ex = cx + cos(angle) * len
                let ey = cy + sin(angle) * len
                let perpAngle = angle + .pi / 2
                let ctrlX = (cx + ex) / 2 + cos(perpAngle) * len * curve
                let ctrlY = (cy + ey) / 2 + sin(perpAngle) * len * curve

                var path = Path()
                path.move(to: CGPoint(x: cx, y: cy))
                path.addQuadCurve(to: CGPoint(x: ex, y: ey),
                                  control: CGPoint(x: ctrlX, y: ctrlY))

                context.stroke(path, with: .color(Color(white: 0.15, opacity: a)), lineWidth: lw)
                context.stroke(path, with: .color(Color(white: 0.85, opacity: a)), lineWidth: lw)
            }
        }
    }
}

// MARK: - SeededRNG helpers
extension SeededRNG {
    mutating func nextFloat() -> Float {
        return Float(next() & 0xFFFFFF) / Float(0xFFFFFF)
    }
}
