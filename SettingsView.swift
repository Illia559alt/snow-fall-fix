import SwiftUI

struct SettingsView: View {
    @Environment(SnowSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings

        List {
            Section("Снегопад") {
                SliderRow(title: "Интенсивность", icon: "cloud.snow.fill", color: .blue,
                          value: $settings.intensity, range: 0...1,
                          format: { "\(Int($0 * 100))%" })
                SliderRow(title: "Размер снежинок", icon: "circle.dotted", color: .teal,
                          value: $settings.size, range: 0.5...2.5,
                          format: { String(format: "×%.1f", $0) })
                SliderRow(title: "Скорость падения", icon: "speedometer", color: .orange,
                          value: $settings.speed, range: 0.3...2.5,
                          format: { String(format: "×%.1f", $0) })
            }

            Section {
                Button("Сбросить настройки", role: .destructive) {
                    withAnimation { settings.resetToDefaults() }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Настройки")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct SliderRow: View {
    let title: String
    let icon: String
    let color: Color
    @Binding var value: Double
    let range: ClosedRange<Double>
    let format: (Double) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                SettingsRowLabel(title: title, icon: icon, color: color)
                Spacer()
                Text(format(value)).foregroundStyle(.secondary).monospacedDigit()
            }
            Slider(value: $value, in: range)
        }
        .padding(.vertical, 4)
    }
}
