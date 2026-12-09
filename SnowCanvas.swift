import SwiftUI

enum SnowPalette {
    case white      // для тёмных фонов (превью, показ)
    case adaptive   // белый в тёмной теме, голубоватый в светлой
}

/// TimelineView + Canvas: один кадр = один шаг симуляции + отрисовка.
struct SnowCanvas: View {
    let engine: SnowEngine
    let params: SnowParams
    var palette: SnowPalette = .white

    @Environment(\.colorScheme) private var scheme

    private var color: Color {
        switch palette {
        case .white: .white
        case .adaptive: scheme == .dark ? .white : Color(red: 0.45, green: 0.68, blue: 0.96)
        }
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { ctx, size in
                engine.step(date: timeline.date, size: size, params: params)
                engine.draw(in: ctx, size: size, color: color, sizeScale: params.size)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Глобальный оверлей снега поверх всего содержимого приложения.
struct GlobalSnowOverlay: ViewModifier {
    @Environment(SnowSettings.self) private var settings

    func body(content: Content) -> some View {
        content
            .overlay {
                if settings.isEnabled {
                    SnowCanvas(engine: settings.overlayEngine,
                               params: settings.params,
                               palette: .adaptive)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.6), value: settings.isEnabled)
    }
}

extension View {
    func snowOverlay() -> some View { modifier(GlobalSnowOverlay()) }
}
