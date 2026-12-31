import SwiftUI

struct CodeCardView: View {
    let item: USSDCode
    let isFavorite: Bool
    var onCopy: () -> Void
    var onToggleFavorite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 8) {
                // عرض الرمز باتجاه LTR حتى لا ينعكس * و # مع واجهة اللغة العربية
                Text(item.displayCode)
                    .font(.system(.headline, design: .monospaced))
                    .foregroundColor(Color(red: 237 / 255, green: 28 / 255, blue: 36 / 255))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color(red: 237 / 255, green: 28 / 255, blue: 36 / 255).opacity(0.10))
                    .cornerRadius(8)
                    .environment(\.layoutDirection, .leftToRight)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Spacer()

                // شارة نوع الإجراء
                Label(item.actionType.label, systemImage: item.actionType.systemImage)
                    .font(.system(size: 15, weight: .semibold, design: .default))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(Color(.tertiarySystemFill))
                    .cornerRadius(6)

                Button(action: onToggleFavorite) {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .foregroundColor(isFavorite ? .yellow : .secondary)
                        .font(.body)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isFavorite ? "إزالة من المفضلة" : "إضافة إلى المفضلة")
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.headline)
                    .foregroundColor(.primary)

                Text(item.shortAction)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            HStack(spacing: 8) {
                Label(item.category.rawValue, systemImage: item.category.icon)
                    .font(.caption2)
                    .foregroundColor(item.category.tintColor)

                if item.isCustom {
                    Text("مضاف يدوياً")
                        .font(.system(size: 15, weight: .medium, design: .default))
                        .foregroundColor(.teal)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.teal.opacity(0.12))
                        .cornerRadius(5)
                } else if !item.parameters.isEmpty {
                    Text("يحتاج إدخال بيانات")
                        .font(.system(size: 15, weight: .medium, design: .default))
                        .foregroundColor(.orange)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.12))
                        .cornerRadius(5)
                }

                Spacer()

                if item.parameters.isEmpty {
                    Button(action: onCopy) {
                        Image(systemName: "doc.on.doc")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(6)
                            .background(Color(.tertiarySystemFill))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("نسخ الرمز")
                }
            }
        }
        .padding(.vertical, 6)
    }
}
