import SwiftUI
import SwiftData

@main
struct VoidApp: App {
    let modelContainer: ModelContainer

    @StateObject private var subscriptionManager = SubscriptionManager()
    @State private var voidManager: VoidManager?
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var showingSplash = true

    init() {
        let schema = Schema([VoidData.self])
        let config = ModelConfiguration(schema: schema)
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }

    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                Group {
                    if let vm = voidManager {
                        if hasCompletedOnboarding {
                            ContentView()
                                .environmentObject(vm)
                        } else {
                            OnboardingView()
                                .environmentObject(vm)
                        }
                    } else {
                        Color.black.ignoresSafeArea()
                    }
                }

                if showingSplash {
                    SplashView {
                        showingSplash = false
                    }
                    .ignoresSafeArea()
                    .zIndex(1)
                    .onAppear {
                        // Fallback timeout in case video fails
                        DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
                            showingSplash = false
                        }
                    }
                }
            }
            .environmentObject(subscriptionManager)
            .preferredColorScheme(.dark)
            .task {
                let vm = VoidManager(context: modelContainer.mainContext)
                voidManager = vm
                vm.incrementSessionCount()
                subscriptionManager.onTestSubscribe = { vm.activateSubscription() }
                subscriptionManager.onTestUnsubscribe = { vm.deactivateSubscription() }
                // Ensure global counter is at least this user's total
                await CloudCounter.shared.syncUserTotal(vm.totalSecondsInVoid)
                NotificationManager.shared.requestPermission()
                NotificationManager.shared.scheduleDeadpanNotifications()
            }
        }
    }
}
