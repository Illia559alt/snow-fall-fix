import SwiftUI
import Observation

/// Режимы снегопада.
enum SnowMode: String, CaseIterable, Identifiable {
    case classic, gentle, blizzard, accumulation

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classic: "Классический"
        case .gentle: "Лёгкий"
        case .blizzard: "Метель"
        case .accumulation: "Накопление"
        }
    }

    var subtitle: String {
        switch self {
        case .classic: "Ровный снегопад с лёгким дрейфом"
        case .gentle: "Редкие медленные снежинки"
        case .blizzard: "Густой снег с сильным боковым ветром"
        case .accumulation: "Снег оседает внизу и образует сугробы"
        }
    }

    var icon: String {
        switch self {
        case .classic: "snowflake"
        case .gentle: "cloud.snow"
        case .blizzard: "wind.snow"
        case .accumulation: "mountain.2.fill"
        }
    }

    var color: Color {
        switch self {
        case .classic: .blue
        case .gentle: .teal
        case .blizzard: .indigo
        case .accumulation: .cyan
        }
    }

    var speedFactor: Double {
        switch self {
        case .gentle: 0.6
        case .blizzard: 1.8
        default: 1.0
        }
    }

    var countFactor: Double {
        switch self {
        case .gentle: 0.6
        case .blizzard: 1.6
        default: 1.0
        }
    }

    /// Боковой ветер, pt/с.
    var wind: Double { self == .blizzard ? 70 : 0 }

    var accumulates: Bool { self == .accumulation }
}

/// Снимок параметров, который получает движок снега.
struct SnowParams: Equatable {
    var intensity: Double   // 0...1
    var size: Double        // множитель размера
    var speed: Double       // множитель скорости
    var mode: SnowMode
}

@Observable
final class SnowSettings {
    var isEnabled = true
    var mode: SnowMode = .classic
    var intensity = 0.5
    var size = 1.0
    var speed = 1.0

    /// Движок глобального оверлея (хранит сугробы между экранами).
    @ObservationIgnored let overlayEngine = SnowEngine()

    var params: SnowParams {
        SnowParams(intensity: intensity, size: size, speed: speed, mode: mode)
    }

    func resetToDefaults() {
        intensity = 0.5
        size = 1.0
        speed = 1.0
    }
}
