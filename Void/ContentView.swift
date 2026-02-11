import SwiftUI

struct ContentView: View {
    @EnvironmentObject var voidManager: VoidManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var showingPaywall = false
    @State private var showingSettings = false
    @State private var pendingPaywall = false

    var body: some View {
        ZStack {
            VoidScreen(showingPaywall: $showingPaywall, isObscured: showingSettings || showingPaywall)

            // Subtle buttons
            VStack {
                HStack {
                    Spacer()
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 14))
                            .foregroundStyle(Color(white: 0.2))
                            .padding(20)
                    }
                }
                Spacer()
            }
        }
        .sheet(isPresented: $showingPaywall) {
            PaywallView()
        }
        .sheet(isPresented: $showingSettings, onDismiss: {
            if pendingPaywall {
                pendingPaywall = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showingPaywall = true
                }
            }
        }) {
            SettingsView(showingPaywall: $pendingPaywall)
        }
    }
}

