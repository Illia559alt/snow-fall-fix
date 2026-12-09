import SwiftUI

/// Симуляция снега: частицы + карта высот для сугробов.
/// Это обычный класс (не @Observable): его состояние меняется на каждом кадре внутри Canvas.
final class SnowEngine {
    private struct Flake {
        var x, y: CGFloat
        var base: CGFloat   // базовый радиус
        var fall: CGFloat   // базовая скорость падения
        var phase, freq, sway: CGFloat
        var alpha: CGFloat
    }

    private var flakes: [Flake] = []
    private var pile: [CGFloat] = []
    private var lastDate: Date?
    private var lastSize: CGSize = .zero
    private var meltRate: CGFloat = 0
    private var maxPile: CGFloat = 0

    private let column: CGFloat = 4
    private static let weights: [CGFloat] = [0.1, 0.2, 0.4, 0.2, 0.1]

    // MARK: - Public

    /// Плавно растопить все сугробы.
    func clearPile() { meltRate = 3 }

    func reset() {
        flakes.removeAll()
        pile = pile.map { _ in 0 }
        maxPile = 0
    }

    // MARK: - Simulation

    func step(date: Date, size: CGSize, params: SnowParams) {
        guard size.width > 1, size.height > 1 else { return }

        let dt = CGFloat(min(max(date.timeIntervalSince(lastDate ?? date), 0), 1.0 / 20))
        lastDate = date

        if size != lastSize {
            lastSize = size
            pile = Array(repeating: 0, count: Int(size.width / column) + 2)
            flakes.removeAll()
            maxPile = 0
        }

        let w = size.width, h = size.height
        let area = min(max((w * h) / (390 * 844), 0.15), 1.5)
        let target = Int((40 + 360 * params.intensity) * params.mode.countFactor * area)

        // Плавно подгоняем количество снежинок под интенсивность.
        if flakes.count < target {
            let initial = flakes.isEmpty
            let n = initial ? target : min(target - flakes.count, 4)
            for _ in 0..<n { flakes.append(makeFlake(width: w, height: h, anywhere: initial)) }
        } else if flakes.count > target {
            flakes.removeLast(min(flakes.count - target, 6))
        }

        let t = CGFloat(date.timeIntervalSinceReferenceDate)
        let sizeScale = CGFloat(params.size)
        let speed = CGFloat(params.speed * params.mode.speedFactor)
        let wind = CGFloat(params.mode.wind)
        let accumulates = params.mode.accumulates
        let pileLimit = h * 0.12

        for i in flakes.indices {
            var f = flakes[i]
            let r = f.base * sizeScale

            f.x += (sin(t * f.freq + f.phase) * f.sway + wind * (0.6 + f.base / 6)) * dt
            f.y += f.fall * speed * dt
            if f.x < -10 { f.x += w + 20 } else if f.x > w + 10 { f.x -= w + 20 }

            let col = min(max(Int(f.x / column), 0), pile.count - 1)

            if accumulates, f.y + r >= h - pile[col] {
                deposit(at: col, amount: r * r * 2.2, limit: pileLimit)
                f = makeFlake(width: w, height: h, anywhere: false)
            } else if f.y - r > h {
                f = makeFlake(width: w, height: h, anywhere: false)
            }
            flakes[i] = f
        }

        updatePile(dt: dt, accumulates: accumulates)
    }

    private func updatePile(dt: CGFloat, accumulates: Bool) {
        if meltRate > 0 || !accumulates {
            let rate: CGFloat = meltRate > 0 ? meltRate : 0.35
            for i in pile.indices {
                pile[i] = max(0, pile[i] * (1 - rate * dt) - 4 * dt)
            }
        }
        maxPile = pile.max() ?? 0
        if maxPile == 0 { meltRate = 0 }
    }

    private func deposit(at c: Int, amount: CGFloat, limit: CGFloat) {
        for (k, weight) in Self.weights.enumerated() {
            let idx = c + k - 2
            guard pile.indices.contains(idx) else { continue }
            pile[idx] = min(limit, pile[idx] + amount * weight)
        }
        // Сглаживаем, чтобы получались мягкие сугробы.
        let lo = max(1, c - 6), hi = min(pile.count - 2, c + 6)
        guard lo <= hi else { return }
        for j in lo...hi {
            let avg = (pile[j - 1] + pile[j] + pile[j + 1]) / 3
            pile[j] += (avg - pile[j]) * 0.4
        }
    }

    private func makeFlake(width: CGFloat, height: CGFloat, anywhere: Bool) -> Flake {
        let base = CGFloat.random(in: 1.2...3.6)
        return Flake(
            x: .random(in: 0...width),
            y: anywhere ? .random(in: 0...height) : -base * 3 - .random(in: 0...40),
            base: base,
            fall: .random(in: 22...45) + base * 10,   // крупные падают быстрее — эффект глубины
            phase: .random(in: 0...(2 * .pi)),
            freq: .random(in: 0.4...1.4),
            sway: .random(in: 6...20),
            alpha: .random(in: 0.55...1.0)
        )
    }

    // MARK: - Drawing

    func draw(in ctx: GraphicsContext, size: CGSize, color: Color, sizeScale: Double) {
        let s = CGFloat(sizeScale)

        for f in flakes {
            let r = f.base * s
            let rect = CGRect(x: f.x - r, y: f.y - r, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: rect), with: .color(color.opacity(f.alpha)))
        }

        guard maxPile > 0.3, pile.count > 1 else { return }
        var path = Path()
        path.move(to: CGPoint(x: 0, y: size.height))
        for i in pile.indices {
            path.addLine(to: CGPoint(x: CGFloat(i) * column, y: size.height - pile[i]))
        }
        path.addLine(to: CGPoint(x: size.width, y: size.height))
        path.closeSubpath()
        ctx.fill(path, with: .color(color.opacity(0.95)))
    }
}
