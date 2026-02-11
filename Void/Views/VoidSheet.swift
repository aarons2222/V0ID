import SwiftUI

struct VoidSheet<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    let title: String?
    @ViewBuilder let content: () -> Content
    @State private var appearOpacity: Double = 0

    init(title: String? = nil, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    if let title {
                        Text(title)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .light))
                            .foregroundStyle(Color(white: 0.4))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 8)

                // Content
                content()
            }
            .opacity(appearOpacity)
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.6)) {
                appearOpacity = 1
            }
        }
    }
}

