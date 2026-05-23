//
//  UISBottomTabBarView.swift
//  SampleApp
//
//  Created by Hemanth M B on 12/04/26.
//
import UIKit

class UISBottomTabBarView: UIView {
    
    var stackView: UIStackView!
    
    private var gradientLayer: CAGradientLayer!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        let spacer = UIView()
        spacer.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(spacer)
        
        NSLayoutConstraint.activate([
            spacer.topAnchor.constraint(equalTo: self.safeAreaLayoutGuide.bottomAnchor),
            spacer.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            spacer.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            spacer.bottomAnchor.constraint(equalTo: self.bottomAnchor),
        ])
        
        self.stackView = UIStackView()
        self.stackView.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(self.stackView)
        
        self.stackView.axis = .horizontal
        self.stackView.distribution = .fillEqually
        self.stackView.alignment = .center
        self.stackView.backgroundColor = .clear
        self.stackView.isUserInteractionEnabled = true
        
        NSLayoutConstraint.activate([
            self.stackView.topAnchor.constraint(equalTo: self.topAnchor),
            self.stackView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            self.stackView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            self.stackView.bottomAnchor.constraint(equalTo: spacer.topAnchor),
        ])
        
        self.backgroundColor = .clear
        
        self.gradientLayer = CAGradientLayer()
        gradientLayer.colors = [UIColor(hex: "#121212", alpha: 0.85).cgColor,
                                UIColor(hex: "#121212", alpha: 0.87).cgColor,
                                UIColor(hex: "#121212", alpha: 0.93).cgColor,
                                UIColor(hex: "#121212", alpha: 1).cgColor ]
        gradientLayer.locations = [0, 0.27, 0.57, 1]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        gradientLayer.cornerRadius = 2
        gradientLayer.masksToBounds = true
        self.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    override func layoutSubviews() {
        super.layoutSubviews()
            
        CATransaction.begin()
        CATransaction.setDisableActions(true)
            
        gradientLayer.frame = bounds
            
        CATransaction.commit()
    }
    
    
    func addArrangedTabItem(_ view: UIView) {
        self.stackView.addArrangedSubview(view)
    }
}
