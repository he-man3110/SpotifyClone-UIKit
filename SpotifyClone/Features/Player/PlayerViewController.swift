//
//  PlayerViewController.swift
//  SpotifyClone
//
//  Created by Hemanth M B on 26/04/26.
//

import UIKit
import Combine

class PlayerViewController: UIViewController {
    
    
    var bottomTabBarHeight: CGFloat
    private let vm = PlayerViewModel()
    var hasActiveTrack: AnyPublisher<Bool, Never> {
        vm.hasActiveTrack
    }
    
    private lazy var mainPlayerView = {
        UIView() // TODO: Implement UI
    }()
    private lazy var miniPlayerView : UISMiniPlayerView = {
       UISMiniPlayerView(viewModel: vm)
    }()
    private var miniPlayerMaxY: CGFloat = 0.0
    
    private var panGesture: UIPanGestureRecognizer!

    var isFullScreen: Bool = false
    let miniPlayerHeight: CGFloat = 60
    
    var onProgressChanged: ((CGFloat) -> Void)?
    
    init(bottomTabBarHeight: CGFloat) {
        self.bottomTabBarHeight = bottomTabBarHeight
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupView()
        
        panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan))
        self.view.addGestureRecognizer(panGesture)
    }
    
    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        let bottomInset = view.safeAreaInsets.bottom
        let totalHeight = view.window?.frame.height ?? 0.0
        let heightFromBottom = bottomInset + bottomTabBarHeight + miniPlayerHeight
        
        self.miniPlayerMaxY = totalHeight - heightFromBottom
    }

    // MARK: - Setup

    private func setupView() {
        view.backgroundColor = .clear
        view.clipsToBounds = true
        view.layer.cornerRadius = 16
        
        setUpMainPlayer()
        setupMiniPlayer()
    }
    
    private func setUpMainPlayer() {
        mainPlayerView.translatesAutoresizingMaskIntoConstraints = false
        mainPlayerView.clipsToBounds = true
        mainPlayerView.backgroundColor = .systemGreen
        mainPlayerView.alpha = 0
        
        self.view.addSubview(mainPlayerView)
        
        NSLayoutConstraint.activate([
            mainPlayerView.topAnchor.constraint(equalTo: self.view.topAnchor),
            mainPlayerView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            mainPlayerView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            mainPlayerView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor)
        ])
    }

    private func setupMiniPlayer() {
        miniPlayerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(miniPlayerView)
        
        NSLayoutConstraint.activate([
            miniPlayerView.topAnchor.constraint(equalTo: view.topAnchor),
            miniPlayerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            miniPlayerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            miniPlayerView.heightAnchor.constraint(equalToConstant: miniPlayerHeight)
        ])
        
        setupContent()
    }

    private func setupContent() {
    }
    
    private func updateUI(progress: CGFloat) {
        self.onProgressChanged?(progress)
        
        let mainPlayerAlpha = progress.interpolated(
            inputRange: (0, 0.1),
            outputRange: (0, 1)
        )
        
        self.mainPlayerView.alpha = mainPlayerAlpha
        self.miniPlayerView.alpha = 1 - mainPlayerAlpha
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: self.miniPlayerView)
        
        let currentY = view.frame.origin.y
        let progress = 1 - (currentY / miniPlayerMaxY)
        
        if gesture.state == .changed {
            let currY = view.frame.origin.y
            let target = currY + translation.y
            if target >= 0 && target <= miniPlayerMaxY {
                view.frame.origin.y = target
            }
            
            self.updateUI(progress: progress)
        }
        
        if gesture.state == .ended {
            let velocity = gesture.velocity(in: self.miniPlayerView)
            if abs(velocity.y) > 400 {
                if velocity.y > 0 {
                    // minimize
                    togglePlayer(fullSize: false)
                } else {
                    // expand
                    togglePlayer(fullSize: true)
                }
            } else {
                var shouldExpand: Bool = false

                if isFullScreen {
                    // downward
                    if progress > 0.9 {
                        shouldExpand = true
                    }
                } else {
                    // upward
                    if progress > 0.1 {
                        shouldExpand = true
                    }
                }
                togglePlayer(fullSize: shouldExpand)
            }
        }
        
    
        gesture.setTranslation(.zero, in: self.miniPlayerView)
    }
    
    private func togglePlayer(fullSize: Bool) {
        if fullSize {
            UIView.animate(
                    withDuration: 0.35,
                    delay: 0,
            ) {
                self.view.frame.origin.y = 0
                self.updateUI(progress: 1)
            }
            isFullScreen = true
        } else {
            UIView.animate(
                    withDuration: 0.35,
                    delay: 0,
            ) {
                self.view.frame.origin.y = self.miniPlayerMaxY
                self.updateUI(progress: 0)
            }
            isFullScreen = false
        }
    }
    
}



