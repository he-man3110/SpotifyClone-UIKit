//
//  UISMenuItemView.swift
//  SampleApp
//
//  Created by Hemanth M B on 19/04/26.
//

import UIKit

class UISMenuItemView: UIControl {

    // MARK: - UI
    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.tintColor = .white
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont(name: "SpotifyMixUITitleVar-Medium", size: 16)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let container: UIStackView = {
        let sv = UIStackView()
        sv.axis = .horizontal
        sv.alignment = .center
        sv.distribution = .fill
        sv.spacing = 16
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.isUserInteractionEnabled = false
        return sv
    }()

    // MARK: - Action
    var onTap: (() -> Void)?

    // MARK: - Init
    init(title: String, image: UIImage?, onTap: (() -> Void)? = nil) {
        self.onTap = onTap
        super.init(frame: .zero)
        titleLabel.text = title
        iconImageView.image = image?.withRenderingMode(.alwaysTemplate)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    // MARK: - Setup
    private func setupView() {
        translatesAutoresizingMaskIntoConstraints = false
        isUserInteractionEnabled = true
        
        layer.cornerRadius = 8

        container.addArrangedSubview(iconImageView)
        container.addArrangedSubview(titleLabel)
        addSubview(container)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 52),

            container.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            container.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),
            container.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            container.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),

            iconImageView.widthAnchor.constraint(equalToConstant: 28),
            iconImageView.heightAnchor.constraint(equalToConstant: 28),
        ])

        addTarget(self, action: #selector(handleTap), for: .touchUpInside)
        addTarget(self, action: #selector(handleTouch), for: [.touchDown])
    }

    // MARK: - Action
    @objc private func handleTap() {
        onTap?()
    }
    
    @objc private func handleTouch() {
        UIView.animate(withDuration: 0.3) {
            self.backgroundColor = .black
        } completion: { didComplete in
            self.backgroundColor = UIColor(hex: "#121212")
        }
    }
}

#Preview {
    let item = UISMenuItemView(title: "Settings and privacy", image: UIImage(named: "settings")) {
        print("tapped")
    }
    item.backgroundColor = UIColor(hex: "#121212")
    return item
}
