import SwiftUI

/// Цветная иконка в стиле системных «Настроек».
struct SettingsIcon: View {
    let systemName: String
    let color: Color

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 29, height: 29)
            .background(color.gradient, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
    }
}

struct SettingsRowLabel: View {
    let title: String
    let icon: String
    let color: Color
    var detail: String? = nil

    var body: some View {
        HStack(spacing: 12) {
            SettingsIcon(systemName: icon, color: color)
            Text(title)
            if let detail {
                Spacer()
                Text(detail).foregroundStyle(.secondary)
            }
        }
    }
}
