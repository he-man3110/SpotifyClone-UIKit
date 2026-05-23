//
//  UISProgressBar.swift
//  SpotifyClone
//
//  Created by Hemanth M B on 23/05/26.
//
import UIKit

class UISProgressBar: UIView {
    
    private let progressView: UIView = UIView()
    private var progress: CGFloat
    private var progressWidthConstraint: NSLayoutConstraint?
    
    
    init (progress: CGFloat) {
        self.progress = progress
        super.init(frame: .zero)
        self.setupView()
        
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        guard bounds.width > 0, progress.isFinite else { return }
        
        
        // bounds.width is available here
        UIView.animate(withDuration: 0.3) {
            self.progressWidthConstraint?.constant = self.bounds.width * self.progress
            self.layoutIfNeeded()
        }
    }
    
    
    private func setupView() {
        progressView.backgroundColor = .white
        progressView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(progressView)
        
        backgroundColor = UIColor(hex: "#646464", alpha: 0.92)
        
        let widthConstraint = progressView.widthAnchor.constraint(equalToConstant: 0)
        self.progressWidthConstraint = widthConstraint  //
        

        NSLayoutConstraint.activate([
            progressView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            progressView.topAnchor.constraint(equalTo: self.topAnchor),
            progressView.bottomAnchor.constraint(equalTo: self.bottomAnchor),
            widthConstraint,
        ])
    }
    
    
    func onProgressUpdate(progress: CGFloat) {
        self.progress = max(0, min(1, progress))
        setNeedsLayout()  // triggers layoutSubviews
        layoutIfNeeded()
    }
}
