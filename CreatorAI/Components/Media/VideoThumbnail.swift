import SwiftUI
import AVKit

struct VideoThumbnail: View {
    let item: MediaItem
    
    var body: some View {
        VideoPlayerContainer(url: item.mediaURL)
            .frame(width: 160, height: 236)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.25))
            )
    }
}

// MARK: - UIViewRepresentable wrapper for AVPlayerLayer
struct VideoPlayerContainer: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> VideoPlayerUIView {
        let view = VideoPlayerUIView()
        view.configure(url: url)
        return view
    }
    
    func updateUIView(_ uiView: VideoPlayerUIView, context: Context) {
        // Nothing to update
    }
}

// MARK: - UIView subclass holding strong references to player & looper
class VideoPlayerUIView: UIView {
    private var player: AVQueuePlayer?
    private var looper: AVPlayerLooper?
    private var playerLayer: AVPlayerLayer?
    
    func configure(url: URL) {
        guard player == nil else { return } // prevent double init
        
        let playerItem = AVPlayerItem(url: url)
        playerItem.preferredForwardBufferDuration = 0
        let queuePlayer = AVQueuePlayer()
        self.looper = AVPlayerLooper(player: queuePlayer, templateItem: playerItem)
        queuePlayer.isMuted = true
        queuePlayer.play()
        
        let layer = AVPlayerLayer(player: queuePlayer)
        layer.videoGravity = .resizeAspectFill
        layer.frame = bounds
        self.layer.addSublayer(layer)
        
        self.player = queuePlayer
        self.playerLayer = layer
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer?.frame = bounds
    }
    
    deinit {
        player?.pause()
        player = nil
        looper = nil
    }
}
