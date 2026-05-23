//
//  UISMiniPlayerView.swift
//  SpotifyClone
//
//  Created by Hemanth M B on 26/04/26.
//

import UIKit
import Combine
import SDWebImage
import ColorKit

class UISMiniPlayerView: UIView {

    // MARK: - Subviews

    private let albumImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 4
        iv.backgroundColor = .systemGray5
        return iv
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = ""
        label.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        label.textColor = .white
        label.numberOfLines = 1
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = ""
        label.font = UIFont.systemFont(ofSize: 10, weight: .regular)
        label.textColor = UIColor.lightGray
        label.numberOfLines = 1
        return label
    }()

    private let labelsStackView: UIStackView = {
        let sv = UIStackView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.axis = .vertical
        sv.spacing = 8
        sv.alignment = .leading
        sv.distribution = .fill
        return sv
    }()

    private let deviceButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.translatesAutoresizingMaskIntoConstraints = false
        let image = UIImage(named: "devices")
        btn.setImage(image, for: .normal)
        btn.tintColor = .white
        btn.contentVerticalAlignment = .fill
        btn.contentHorizontalAlignment = .fill
        btn.imageView?.contentMode = .scaleAspectFit
        return btn
    }()
    
    private var deviceInfo: UIStackView? = nil
    private let activeDeviceLabel = UILabel()
    
    private let progressLine: UISProgressBar = {
        let pb = UISProgressBar(progress: 0)
        pb.translatesAutoresizingMaskIntoConstraints = false
        return pb
    }()

    private let playButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.translatesAutoresizingMaskIntoConstraints = false
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
        btn.setImage(UIImage(systemName: "play.fill", withConfiguration: config), for: .normal)
        btn.tintColor = .white
        return btn
    }()
    
    private let imageSize = CGFloat(42)
    private let paddingVertical = CGFloat(10)
    private let gap = CGFloat(12)
    
    private var deviceInfoActive: Bool {
        deviceInfo != nil
    }
    
    // MARK: - VM

    private var viewModel: PlayerViewModel?
    private var cancellables = Set<AnyCancellable>()
    

    // MARK: - Init
    
    init(viewModel: PlayerViewModel) {
        self.viewModel = viewModel
        super.init(frame: .zero)
        setupView()
        setupBindings()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func setupView() {
        backgroundColor = UIColor(hex: "#121212")
        layer.cornerRadius = 12
        clipsToBounds = true

        labelsStackView.addArrangedSubview(titleLabel)
        labelsStackView.addArrangedSubview(subtitleLabel)

        addSubview(albumImageView)
        addSubview(labelsStackView)
        addSubview(deviceButton)
        addSubview(playButton)
        addSubview(progressLine)
        
        // Force imageView content mode after the button is in the hierarchy
        deviceButton.imageView?.contentMode = .scaleAspectFit


        NSLayoutConstraint.activate([
            // Album image
            albumImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: paddingVertical),
            albumImageView.topAnchor.constraint(equalTo: topAnchor, constant: paddingVertical),
            albumImageView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -paddingVertical),
            albumImageView.widthAnchor.constraint(equalToConstant: imageSize),
            albumImageView.heightAnchor.constraint(equalToConstant: imageSize),

            // Labels stack
            labelsStackView.leadingAnchor.constraint(equalTo: albumImageView.trailingAnchor, constant: gap),
            labelsStackView.centerYAnchor.constraint(equalTo: centerYAnchor),
            labelsStackView.trailingAnchor.constraint(lessThanOrEqualTo: deviceButton.leadingAnchor, constant: -gap),

            // Play/Pause button
            deviceButton.trailingAnchor.constraint(equalTo: playButton.leadingAnchor, constant: -24),
            deviceButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            deviceButton.widthAnchor.constraint(equalToConstant: 24),
            deviceButton.heightAnchor.constraint(equalToConstant: 24),

            // Next button
            playButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            playButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            playButton.widthAnchor.constraint(equalToConstant: 24),
            playButton.heightAnchor.constraint(equalToConstant: 24),
            
            progressLine.bottomAnchor.constraint(equalTo: bottomAnchor),
            progressLine.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            progressLine.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            progressLine.heightAnchor.constraint(equalToConstant: 2)
        ])

        deviceButton.addTarget(self, action: #selector(didTapPlayPause), for: .touchUpInside)
        playButton.addTarget(self, action: #selector(didTapNext), for: .touchUpInside)
    }
    
    
    func setupBindings() {
        if let viewModel {
            Publishers.CombineLatest(viewModel.$currentTrack, viewModel.$activeDevice)
                .sink { [weak self] track, device in
                    self?.updateTrackInfo(track, device: device)

                    if let device {
                        self?.updateDeviceInfo(device)
                    }
                }
                .store(in: &cancellables)
            
            Publishers.CombineLatest(viewModel.$currentMS, viewModel.$totalMS)
                .sink { [weak self] currentMs, totalMs in
                    let progress: CGFloat = CGFloat(currentMs) / CGFloat(totalMs)
                    self?.progressLine.onProgressUpdate(progress: progress)
                }.store(in: &cancellables)
        }

        
        self.viewModel?.$isPlaying.sink { [weak self] isPlaying in
            let imageName = isPlaying ? "pause.fill" : "play.fill"
            self?.playButton.setImage(UIImage(systemName: imageName), for: .normal)
        }.store(in: &cancellables)
    }
    
    
    private func updateTrackInfo(_ track: Track?, device: Device? = nil) {
        if let track {
            
            let trackLabel = NSMutableAttributedString(
                string: "\(track.name)",
                attributes: [
                    .foregroundColor: UIColor.white,
                    .font: UIFont.systemFont(ofSize: 12)
                ]
            )
            
            let trackAuthors = track.artists.map { $0.name }.joined(separator: ", ")
            let authorText = NSAttributedString(string: trackAuthors, attributes: [
                .foregroundColor: UIColor.lightGray,
                .font: UIFont.systemFont(ofSize: 12)
            ])
            
            
            if device != nil {
                // If device is present, append the authors to the title.
                trackLabel.append(NSAttributedString(string: " • ", attributes: [
                    .foregroundColor: UIColor.white,
                    .font: UIFont.systemFont(ofSize: 12)
                ]))
                
                trackLabel.append(authorText)
                
            } else {
                subtitleLabel.attributedText = authorText
            }
            
            titleLabel.attributedText = trackLabel
            
            let url = URL(string: track.album.images.first?.url ?? "")!
            albumImageView.sd_setImage(with: url) { [weak self] image, error, _, _ in
                guard let image, error == nil else { return }
                self?.extractColors(from: image)
            }
        }
    }
    
    private func updateDeviceInfo(_ device: Device) {
        
        let image = UIImage(named: "device_active")?.withRenderingMode(.alwaysTemplate)
        deviceButton.setImage(image, for: .normal)
        deviceButton.imageView?.tintColor = UIColor(hex: "#1ED760")
        activeDeviceLabel.text = device.name
        
        if !deviceInfoActive {
            let playingIcon = UIImageView(image: UIImage(named: "playing"))
            playingIcon.heightAnchor.constraint(equalToConstant: 12).isActive = true
            playingIcon.widthAnchor.constraint(equalToConstant: 12).isActive = true
            
            
            activeDeviceLabel.font = UIFont.systemFont(ofSize: 10)
            activeDeviceLabel.textColor = UIColor(hex: "#1ED760")
            
            self.deviceInfo = UIStackView(arrangedSubviews: [
                playingIcon,
                activeDeviceLabel,
            ])
            
            self.deviceInfo?.axis = .horizontal
            self.deviceInfo?.spacing = 4
            
            // Remove the author text from bottom
            subtitleLabel.removeFromSuperview()
            labelsStackView.removeArrangedSubview(subtitleLabel)
            
            if let deviceInfo {
                // Add the device label instead
                labelsStackView.addArrangedSubview(deviceInfo)
            }
        }
    }
    
    private func extractColors(from image: UIImage) {
        do {
            let colors = try image.dominantColors()
            let backgroundColor = UIColorUtils.generateBackgroundColor(from: colors)
            
            UIView.animate(withDuration: 0.4) {
                self.backgroundColor = backgroundColor
            }
        } catch {
            print("❌ Color extraction failed:", error)
        }
    }

    // MARK: - Intrinsic Size

    override func layoutSubviews() {
        super.layoutSubviews()
        deviceButton.imageView?.contentMode = .scaleAspectFit
    }

    override var intrinsicContentSize: CGSize {
        return CGSize(width: UIView.noIntrinsicMetric, height: imageSize + paddingVertical * 2)
    }
    
    
    override func willMove(toWindow newWindow: UIWindow?) {
        super.willMove(toWindow: newWindow)
        if newWindow == nil {
            // View is being removed from the screen
            viewModel?.cancelMonitoringCurrentlyPlayingTrack()
        } else {
            // View is appearing
            viewModel?.monitorCurrentlyPlayingTrack()
        }
    }

    // MARK: - Actions

    @objc private func didTapPlayPause() {
        // Toggle play/pause
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
        let isPlaying = deviceButton.image(for: .normal) == UIImage(systemName: "pause.fill", withConfiguration: config)
        let imageName = isPlaying ? "play.fill" : "pause.fill"
        playButton.setImage(UIImage(systemName: imageName, withConfiguration: config), for: .normal)
    }

    @objc private func didTapNext() {
        // Handle next track
    }
}
