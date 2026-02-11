import SwiftUI
import AVKit

struct SplashView: View {
    var onFinished: () -> Void = {}
    @State private var opacity: Double = 1

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            SplashPlayerView {
                withAnimation(.easeOut(duration: 1.0)) {
                    opacity = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                    onFinished()
                }
            }
            .ignoresSafeArea()
        }
        .opacity(opacity)
        .allowsHitTesting(false)
    }
}

struct SplashPlayerView: UIViewRepresentable {
    let onFinished: () -> Void

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .black

        guard let url = Bundle.main.url(forResource: "splash", withExtension: "mov") else {
            DispatchQueue.main.async { onFinished() }
            return view
        }

        let player = AVPlayer(url: url)
        let playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resizeAspect
        playerLayer.backgroundColor = UIColor.black.cgColor
        view.layer.addSublayer(playerLayer)
        context.coordinator.playerLayer = playerLayer

        // Start fade 1 second before video ends
        _ = Task {
            if let duration = try? await player.currentItem?.asset.load(.duration) {
                let fadeTime = CMTimeSubtract(duration, CMTimeMakeWithSeconds(1.0, preferredTimescale: 600))
                if fadeTime.seconds > 0 {
                    _ = await MainActor.run {
                        player.addBoundaryTimeObserver(forTimes: [NSValue(time: fadeTime)], queue: .main) { [onFinished] in
                            onFinished()
                        }
                    }
                }
            }
        }

        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem,
            queue: .main
        ) { _ in
            onFinished()
        }

        player.seek(to: CMTimeMakeWithSeconds(0.25, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero)
        player.play()
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.playerLayer?.frame = uiView.bounds
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator {
        var playerLayer: AVPlayerLayer?
    }
}
