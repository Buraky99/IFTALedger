import SwiftUI

struct OnboardingView: View {
    let onFinished: () -> Void
    @State private var page = 0

    private let pages: [(title: String, body: String, image: String)] = [
        ("onboarding.1.title", "onboarding.1.body", "doc.text.fill"),
        ("onboarding.2.title", "onboarding.2.body", "truck.box.fill"),
        ("onboarding.3.title", "onboarding.3.body", "checkmark.shield.fill")
    ]

    var body: some View {
        VStack(spacing: 24) {
            TabView(selection: $page) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                    VStack(spacing: 20) {
                        Image(systemName: item.image)
                            .font(.system(size: 64))
                            .foregroundStyle(Color.accentColor)
                            .padding(.top, 40)
                        Text(String(localized: String.LocalizationValue(item.title)))
                            .font(.largeTitle.weight(.bold))
                            .multilineTextAlignment(.center)
                        Text(String(localized: String.LocalizationValue(item.body)))
                            .font(.title3)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            Button(String(localized: "onboarding.continue")) {
                if page < pages.count - 1 {
                    withAnimation { page += 1 }
                } else {
                    onFinished()
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .background(
            LinearGradient(
                colors: [
                    Color(.systemBackground),
                    Color.accentColor.opacity(0.12)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }
}

struct PaywallView: View {
    @Environment(PurchaseManager.self) private var purchases
    let hasConsumedFreeTrial: Bool
    let onPurchased: () -> Void
    let onStartFreeTrial: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "lock.open.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color.accentColor)
            Text(String(localized: "paywall.title"))
                .font(.largeTitle.weight(.bold))
                .multilineTextAlignment(.center)
            Text(String(localized: hasConsumedFreeTrial ? "paywall.body.afterTrial" : "paywall.body"))
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Spacer()

            Button {
                Task {
                    let ok = await purchases.purchase()
                    if ok || purchases.isUnlocked {
                        onPurchased()
                    }
                }
            } label: {
                if purchases.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 56)
                } else if let product = purchases.product {
                    Text(String(localized: "paywall.buy.price \(product.displayPrice)"))
                } else {
                    Text(String(localized: "paywall.buy"))
                }
            }
            .buttonStyle(PrimaryButtonStyle(disabled: purchases.isLoading))
            .disabled(purchases.isLoading)

            if !hasConsumedFreeTrial {
                Button {
                    onStartFreeTrial()
                } label: {
                    Text(String(localized: "paywall.tryOnce"))
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 56)
                }
                .buttonStyle(.bordered)
                Text(String(localized: "paywall.tryOnce.hint"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Button(String(localized: "settings.restore")) {
                Task {
                    await purchases.restore()
                    if purchases.isUnlocked { onPurchased() }
                }
            }
            .frame(minHeight: 44)

#if DEBUG
            Button(String(localized: "debug.unlock")) {
                purchases.debugUnlock()
                onPurchased()
            }
            .font(.caption)
            .foregroundStyle(.secondary)
#endif
        }
        .padding(24)
        .task { await purchases.loadProduct() }
    }
}
