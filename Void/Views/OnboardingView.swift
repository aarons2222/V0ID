import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0
    @State private var textOpacity: Double = 0

    private let pages = [
        "This is Void.",
        "It does nothing.",
        "You're welcome.",
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack {
                Spacer()

                Text(pages[currentPage])
                    .font(.system(size: 28, weight: .ultraLight))
                    .foregroundStyle(.white)
                    .opacity(textOpacity)
                    .id(currentPage)

                Spacer()

                if currentPage == pages.count - 1 {
                    Button {
                        hasCompletedOnboarding = true
                    } label: {
                        Text("Enter the void")
                            .font(.system(size: 16, weight: .light))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal, 24)
                    .opacity(textOpacity)
                } else {
                    Button {
                        withAnimation(.easeOut(duration: 0.3)) {
                            textOpacity = 0
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                            currentPage += 1
                            withAnimation(.easeIn(duration: 0.6)) {
                                textOpacity = 1
                            }
                        }
                    } label: {
                        Text("Continue")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(Color(white: 0.4))
                    }
                }

                Spacer().frame(height: 60)
            }
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.8)) {
                textOpacity = 1
            }
        }
    }
}

