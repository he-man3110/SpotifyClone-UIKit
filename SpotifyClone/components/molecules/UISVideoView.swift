//
//  UISVideoView.swift
//  SpotifyClone
//
//  Created by Hemanth M B on 25/04/26.
//

import UIKit
import AVKit

final class UISVideoView: UIView {
    
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?

    override class var layerClass: AnyClass {
        return AVPlayerLayer.self
    }

    private var avLayer: AVPlayerLayer {
        return layer as! AVPlayerLayer
    }

    
    func configure(url videoUrl: String) {
        guard let url = URL(string: videoUrl) else { return }
    
        player = AVPlayer(url: url)
        avLayer.player = player
        avLayer.videoGravity = .resizeAspectFill
        player?.volume = 0
        player?.play()
    }

    func play() {
        player?.play()
    }

    func pause() {
        player?.pause()
    }
    
}
