import SwiftUI

enum VoidWallpaper: String, CaseIterable {
    case abyss, void, onyx, obsidian

    var label: String {
        switch self {
        case .abyss: "Abyss"
        case .void: "V0ID"
        case .onyx: "Onyx"
        case .obsidian: "Obsidian"
        }
    }
}

struct VoidScreen: View {
    @EnvironmentObject var voidManager: VoidManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @Binding var showingPaywall: Bool
    var isObscured: Bool = false
    @State private var pulseScale: CGFloat = 0.8
    @State private var pulseOpacity: Double = 0.15
    @State private var elapsedSeconds: Int = 0
    @State private var timer: Timer?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // Breathing circle
            Circle()
                .fill(Color.white.opacity(pulseOpacity))
                .frame(width: 200, height: 200)
                .scaleEffect(pulseScale)
                .blur(radius: 60)

            VStack(spacing: 40) {
                Spacer()

                if subscriptionManager.hasCheckedEntitlement && !subscriptionManager.isActive {
                    Text("Subscribe to nothing.")
                        .font(.system(size: 22, weight: .ultraLight))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .onTapGesture { showingPaywall = true }
                }

                Spacer()
            }
        }
        .onAppear {
            startTimer()
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                pulseScale = 1.2
                pulseOpacity = 0.08
            }
        }
        .onDisappear {
            timer?.invalidate()
            timer = nil
        }
        .onChange(of: isObscured) { _, obscured in
            isCounting = !obscured
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            isCounting = false
            voidManager.syncToCloud()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            isCounting = !isObscured
        }
    }

    @State private var isCounting = true

    private func startTimer() {
        timer?.invalidate()
        elapsedSeconds = 0
        let sm = subscriptionManager
        let vm = voidManager
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                guard isCounting else { return }
                elapsedSeconds += 1
                if sm.isActive {
                    vm.addSecond()
                }
            }
        }
    }
}

