import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @EnvironmentObject var voidManager: VoidManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTier: String = SubscriptionManager.yearlyID

    private let features = [
        "Nothing",
        "More nothing",
        "Premium nothing",
        "Priority access to nothing",
        "Ad-free nothing",
        "Nothing in high definition",
        "Nothing, but faster",
    ]

    var body: some View {
        VoidSheet {
            Spacer()

            // Title
            VStack(spacing: 12) {
                Text("V0ID Premium")
                    .font(.system(size: 32, weight: .ultraLight))
                    .foregroundStyle(.white)
                Text("Unlock the full nothing experience.")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(Color(white: 0.4))
            }

            Spacer().frame(height: 36)

            // Features
            VStack(alignment: .leading, spacing: 14) {
                ForEach(features, id: \.self) { feature in
                    HStack(spacing: 12) {
                        Text("✓")
                            .font(.system(size: 14, weight: .light))
                            .foregroundStyle(Color(white: 0.3))
                        Text(feature)
                            .font(.system(size: 15, weight: .light))
                            .foregroundStyle(Color(white: 0.6))
                    }
                }
            }
            .padding(.horizontal, 40)

            Spacer().frame(height: 36)

            // Pricing tiers
            VStack(spacing: 10) {
                tierButton(
                    id: SubscriptionManager.yearlyID,
                    title: "Yearly",
                    subtitle: "Best value",
                    price: subscriptionManager.yearly?.displayPrice ?? "£4.99",
                    period: "/ year",
                    highlight: true
                )

                tierButton(
                    id: SubscriptionManager.monthlyID,
                    title: "Monthly",
                    subtitle: "A little nothing",
                    price: subscriptionManager.monthly?.displayPrice ?? "£0.99",
                    period: "/ month",
                    highlight: false
                )

                tierButton(
                    id: SubscriptionManager.lifetimeID,
                    title: "Lifetime",
                    subtitle: "Nothing, forever",
                    price: subscriptionManager.lifetime?.displayPrice ?? "£9.99",
                    period: "once",
                    highlight: false
                )
            }
            .padding(.horizontal, 24)

            Spacer()

            // CTA
            VStack(spacing: 16) {
                Button {
                    Task {
                        if subscriptionManager.products.isEmpty {
                            await subscriptionManager.loadProducts()
                        }
                        guard let product = subscriptionManager.products.first(where: { $0.id == selectedTier }) else {
                            return
                        }
                        await subscriptionManager.purchase(product)
                        await subscriptionManager.checkEntitlement()
                        if subscriptionManager.isSubscribed || subscriptionManager.purchaseState == .purchased {
                            subscriptionManager.isSubscribed = true
                            voidManager.activateSubscription()
                            dismiss()
                        }
                    }
                } label: {
                    Group {
                        switch subscriptionManager.purchaseState {
                        case .purchasing:
                            ProgressView()
                                .tint(.black)
                        default:
                            Text("Subscribe to Nothing")
                                .font(.system(size: 16, weight: .medium))
                        }
                    }
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                if case .failed(let msg) = subscriptionManager.purchaseState {
                    Text(msg)
                        .font(.system(size: 12))
                        .foregroundStyle(.red.opacity(0.6))
                }

                Button("Restore Purchases") {
                    Task {
                        await subscriptionManager.restore()
                        if subscriptionManager.isSubscribed {
                            voidManager.activateSubscription()
                            dismiss()
                        }
                    }
                }
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(Color(white: 0.35))

                Text("Auto-renews. Cancel anytime.\nYou're paying for nothing. Terms apply.")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(Color(white: 0.2))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
    }

    private func tierButton(id: String, title: String, subtitle: String, price: String, period: String, highlight: Bool) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTier = id
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(title)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.white)
                        if highlight {
                            Text("BEST VALUE")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.black)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                        }
                    }
                    Text(subtitle)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(Color(white: 0.4))
                }
                Spacer()
                HStack(spacing: 4) {
                    Text(price)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.white)
                    Text(period)
                        .font(.system(size: 12, weight: .light))
                        .foregroundStyle(Color(white: 0.4))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color(white: selectedTier == id ? 0.12 : 0.06))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(selectedTier == id ? Color.white : Color(white: 0.15), lineWidth: selectedTier == id ? 1.5 : 0.5)
            )
        }
    }
}

