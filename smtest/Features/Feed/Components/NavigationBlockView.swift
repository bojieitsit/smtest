import SwiftUI

/// Добавочный блок ленты. Единый вид для всех трёх вариантов из дизайна
/// (All News in One Place / Be First to Know / Read. Learn. Share.):
/// опциональный символ над заголовком, опциональный подзаголовок и кнопка
/// с опциональной стрелкой — всё рисуется одним билдером.
struct NavigationBlockView: View {
    let block: NavigationBlock
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            title
                .padding(.top, 12)
                .padding(.horizontal, 16)

            if let subtitle = block.subtitle {
                Text(subtitle)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.appSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
                    .padding(.horizontal, 16)
            }

            actionButton
                .padding(.top, 8)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
        }
        .frame(maxWidth: .infinity)
        .background(Color.appSurface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    /// Символ (если есть) располагается над заголовком.
    private var title: some View {
        VStack(spacing: 4) {
            if let symbol = block.titleSymbol {
                Image(systemName: symbol)
                    .font(.system(size: 22))
                    .foregroundStyle(Color.appAccent)
            }
            Text(block.title)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.appPrimary)
                .multilineTextAlignment(.center)
        }
    }

    private var actionButton: some View {
        Button(action: onTap) {
            ZStack {
                Text(block.buttonTitle)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.appSurface)

                if block.buttonSymbol != nil {
                    HStack {
                        Spacer()
                        // Единая стрелка для всех блоков; для up-right вариантов
                        // тот же глиф поворачивается на −45° (против часовой).
                        Image(systemName: "arrow.right")
                            .font(.system(size: 20))
                            .foregroundStyle(Color.appSurface)
                            .rotationEffect(.degrees(arrowRotation))
                    }
                    .padding(.trailing, 12)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .accentGlassCapsule()
        }
        .buttonStyle(.plain)
    }

    private var arrowRotation: Double {
        block.buttonSymbol == "arrow.up.right" ? -45 : 0
    }
}
