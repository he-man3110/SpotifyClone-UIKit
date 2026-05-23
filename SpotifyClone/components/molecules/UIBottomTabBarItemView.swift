//
//  UICustomTabBarItem.swift
//  SampleApp
//
//  Created by Hemanth M B on 22/03/26.
//

import UIKit

struct BottomTabBarItemData {
    let title: String
    let icon: UIImage?
    let selectedIcon: UIImage?
    
    init(title: String, icon: UIImage?, selectedIcon: UIImage?) {
        self.title = title
        self.icon = icon?.withRenderingMode(.alwaysTemplate)
        self.selectedIcon = selectedIcon?.withRenderingMode(.alwaysTemplate)
    }
}

protocol BottomTabBarItem: UIControl {
    var tag: Int { get set }
    var data: BottomTabBarItemData? { get set }
    var onTap: (() -> Void)? { get set }
}

class UIBottomTabBarItem: UIControl, BottomTabBarItem {
    
    // Callback fired when this item is tapped
    var onTap: (() -> Void)?
    
    var data: BottomTabBarItemData? {
        didSet {
            self.updateUI()
        }
    }
    
    private var title: UILabel!
    private var icon: UIImageView!
    private var stackView: UIStackView!
    
    init(data: BottomTabBarItemData? = nil) {
        super.init(frame: .zero)
        self.data = data
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    override var isSelected: Bool {
        didSet {
            updateUI()
        }
    }
    
    override var isHighlighted: Bool {
        didSet {
            animateIcon(isPressed: isHighlighted)
        }
    }
    
    private func setupUI() {
        // Icon
        self.icon = UIImageView(image: data?.icon)
        self.icon.contentMode = .scaleAspectFit
        self.icon.tintColor = UIColor(hex: "#B3B3B3")
        self.icon.translatesAutoresizingMaskIntoConstraints = false
        self.icon.isUserInteractionEnabled = false
        
        // Title
        self.title = UILabel()
        self.title.text = data?.title
        self.title.numberOfLines = 1
        self.title.font = .systemFont(ofSize: 12, weight: .regular)
        self.title.textColor = UIColor(hex: "#B3B3B3")
        self.title.textAlignment = .center
        self.title.translatesAutoresizingMaskIntoConstraints = false
        self.title.isUserInteractionEnabled = false
        
        // Stack icon + title vertically
        self.stackView = UIStackView(arrangedSubviews: [self.icon, self.title])
        self.stackView.axis = .vertical
        self.stackView.alignment = .center
        self.stackView.spacing = 4
        self.stackView.translatesAutoresizingMaskIntoConstraints = false
        self.stackView.isUserInteractionEnabled = false
     
        self.isUserInteractionEnabled = true
        
        self.addSubview(self.stackView)
        
        NSLayoutConstraint.activate([
            // Stack fills the item view
            self.stackView.topAnchor.constraint(equalTo: self.topAnchor, constant: 16),
            self.stackView.bottomAnchor.constraint(equalTo: self.bottomAnchor),
            
            self.stackView.centerXAnchor.constraint(equalTo: self.centerXAnchor),
//            self.stackView.centerYAnchor.constraint(equalTo: self.centerYAnchor),

            // Fixed icon size
            self.icon.widthAnchor.constraint(equalToConstant: 28),
            self.icon.heightAnchor.constraint(equalToConstant: 28),
        ])
        
        self.addTarget(self, action: #selector(handleTap), for: .touchUpInside)
    }
    
    private func updateUI() {
        self.title.text = data?.title
        self.icon.image = self.isSelected ? data?.selectedIcon : data?.icon
        self.icon.tintColor = self.isSelected ? .white : UIColor(hex: "#B3B3B3")
        self.title.textColor = self.isSelected ? .white : UIColor(hex: "#B3B3B3")
    }
    
    @objc private func handleTap() {
        onTap?()
    }
    
    private func animateIcon(isPressed: Bool) {
        let scale: CGFloat = isPressed ? 0.92 : 1.0
        
        UIView.animate(
                withDuration: 0.15,
                delay: 0,
                options: [.curveEaseOut, .allowUserInteraction],
                animations: {
                    self.transform = CGAffineTransform(scaleX: scale, y: scale)
                },
                completion: nil
            )
    }
    
    
}

