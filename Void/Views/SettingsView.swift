import Combine
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var voidManager: VoidManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @StateObject private var cloudCounter = CloudCounter.shared
    @Environment(\.dismiss) private var dismiss
    @Binding var showingPaywall: Bool
    @State private var refreshTick = 0
    let refreshTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VoidSheet(title: "V0ID") {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {

                    // Hidden: triple-tap to toggle subscription (testing)
                    Color.clear
                        .frame(height: 1)
                        .onTapGesture(count: 5) {
                            subscriptionManager.toggleTestMode()
                        }

                    if subscriptionManager.isActive {
                        // Stats
                        VStack(spacing: 0) {
                            sectionHeader("Your waste")
                            VStack(spacing: 0) {
                                statRow("Money wasted", "£\(String(format: "%.2f", voidManager.totalWasted))")
                                divider
                                statRow("Days subscribed", "\(voidManager.daysSubscribed)")
                                divider
                                statRow("Sessions of nothing", "\(voidManager.sessionCount)")
                                divider
                                let _ = refreshTick
                                statRow("Time wasted", formattedTotalTime)
                            }
                            .background(Color(white: 0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        // Global counter
                        VStack(spacing: 8) {
                            Text("Humanity has wasted")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundStyle(Color(white: 0.3))
                            Text(cloudCounter.formattedGlobalTime)
                                .font(.system(size: 28, weight: .ultraLight, design: .monospaced))
                                .foregroundStyle(.white)
                            Text("on nothing.")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundStyle(Color(white: 0.3))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(Color(white: 0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .task {
                            await cloudCounter.syncUserTotal(voidManager.totalSecondsInVoid)
                        }

                        // Wallpaper
                        VStack(spacing: 0) {
                            sectionHeader("Wallpaper")
                            HStack(spacing: 10) {
                                ForEach(VoidWallpaper.allCases, id: \.self) { wp in
                                    VStack(spacing: 6) {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.black)
                                            .aspectRatio(1, contentMode: .fit)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(voidManager.selectedWallpaper == wp.rawValue ? Color.white : Color(white: 0.2), lineWidth: voidManager.selectedWallpaper == wp.rawValue ? 2 : 1)
                                            )
                                        Text(wp.label)
                                            .font(.system(size: 10))
                                            .foregroundStyle(voidManager.selectedWallpaper == wp.rawValue ? .white : Color(white: 0.4))
                                    }
                                    .frame(maxWidth: .infinity)
                                    .onTapGesture {
                                        withAnimation { voidManager.selectedWallpaper = wp.rawValue }
                                    }
                                }
                            }
                        }
                    }

                    // Subscription
                    VStack(spacing: 0) {
                        if subscriptionManager.isActive {
                            Button {
                                if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                Text("Manage Subscription")
                                    .font(.system(size: 15, weight: .regular))
                                    .foregroundStyle(Color(white: 0.5))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(Color(white: 0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        } else {
                            Button {
                                showingPaywall = true
                                dismiss()
                            } label: {
                                Text("Subscribe to Nothing")
                                    .font(.system(size: 15, weight: .regular))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(Color(white: 0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }

                    // FAQ
                    VStack(spacing: 0) {
                        sectionHeader("FAQ")
                        VStack(spacing: 0) {
                            faqRow(q: "What does this app do?", a: "Nothing.")
                            divider
                            faqRow(q: "Why?", a: "Exactly.")
                            divider
                            faqRow(q: "Can I get a refund?", a: "For what?")
                            divider
                            faqRow(q: "What features are planned?", a: "None.")
                            divider
                            faqRow(q: "Is my data safe?", a: "We collect nothing.")
                        }
                        .background(Color(white: 0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Share
                    ShareLink(
                        item: URL(string: "https://apps.apple.com/app/v0id/id6758951976")!,
                        subject: Text("V0ID"),
                        message: Text("I'm paying for nothing. You should too.")
                    ) {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 14))
                            Text("Share Nothing")
                                .font(.system(size: 15, weight: .regular))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color(white: 0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Debug (hidden, activated by 5-tap above)
                    if subscriptionManager.testOverride != nil {
                        VStack(spacing: 8) {
                            sectionHeader("Test Mode")
                            Button {
                                subscriptionManager.toggleTestMode()
                            } label: {
                                HStack {
                                    Text("Subscription")
                                        .font(.system(size: 15))
                                        .foregroundStyle(Color(white: 0.5))
                                    Spacer()
                                    Text(subscriptionManager.testOverride == true ? "ON" : "OFF")
                                        .font(.system(size: 15, design: .monospaced))
                                        .foregroundStyle(subscriptionManager.testOverride == true ? .green : .red)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(Color(white: 0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            Button {
                                voidManager.data.sessionCount = 0
                                voidManager.data.totalSecondsInVoid = 0
                                voidManager.data.subscriptionStartDate = nil
                                voidManager.data.isSubscribed = false
                                voidManager.save()
                            } label: {
                                Text("Reset All Stats")
                                    .font(.system(size: 15))
                                    .foregroundStyle(.red.opacity(0.6))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color(white: 0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }

                    // Footer
                    Text("Made with nothing in mind.")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(Color(white: 0.2))
                        .padding(.top, 8)
                        .padding(.bottom, 32)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .onReceive(refreshTimer) { _ in
                refreshTick += 1
            }
        }
    }

    // MARK: - Helpers

    private var divider: some View {
        Rectangle()
            .fill(Color(white: 0.15))
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }

    private func sectionHeader(_ text: String) -> some View {
        HStack {
            Text(text.uppercased())
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Color(white: 0.3))
                .tracking(1)
            Spacer()
        }
        .padding(.bottom, 8)
    }

    private var formattedTotalTime: String {
        let total = voidManager.totalSecondsInVoid
        let days = total / 86400
        let hours = (total % 86400) / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        if days > 0 {
            return "\(days)d \(hours)h \(minutes)m"
        } else if hours > 0 {
            return "\(hours)h \(minutes)m \(seconds)s"
        } else if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Color(white: 0.5))
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .regular, design: .monospaced))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func faqRow(q: String, a: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(q)
                .font(.system(size: 14))
                .foregroundStyle(.white)
            Text(a)
                .font(.system(size: 13))
                .foregroundStyle(Color(white: 0.4))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

