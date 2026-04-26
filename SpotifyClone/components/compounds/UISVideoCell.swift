//
//  UISVideoPlayerView.swift
//  SpotifyClone
//
//  Created by Hemanth M B on 25/04/26.
//
import UIKit
import AVKit

final class UISVideoCell: UICollectionViewCell {
    
    private let videoView = UISVideoView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupView() {
        self.layer.cornerRadius = 8
        self.clipsToBounds = true
        
        videoView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(videoView)
        
        NSLayoutConstraint.activate([
            videoView.topAnchor.constraint(equalTo: contentView.topAnchor),
            videoView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            videoView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            videoView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
        ])

    
//        self.layer.borderWidth = 1
//        self.layer.borderColor = UIColor.red.cgColor
    }

    
    func configure(url videoUrl: String) {
        videoView.configure(url: videoUrl)
    }

}
