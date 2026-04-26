//
//  UISMenuView.swift
//  SampleApp
//
//  Created by Hemanth M B on 12/04/26.
//
import UIKit
import SDWebImage

class UISMenuView: UIView {

    // MARK: - UI
    private let stackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.distribution = .fill
        sv.spacing = 4
        sv.alignment = .leading
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private var profileContainer: UIControl!

    private let profileImage: UIImageView = {
        let iv = UIImageView()
        iv.layer.cornerRadius = 30
        iv.layer.masksToBounds = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let divider: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(hex: "#363636")
        return view
    }()

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    // MARK: - Setup
    private func setupView() {
        backgroundColor = UIColor(hex: "#121212")
        
        addSubview(stackView)
        
        setupProfile()
        setupDivider()
        setupMenuItems()
    }

    private func setupProfile() {
        profileContainer = UIControl()
        profileContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(profileContainer)

        NSLayoutConstraint.activate([
            profileContainer.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            profileContainer.leadingAnchor.constraint(equalTo: leadingAnchor),
            profileContainer.heightAnchor.constraint(lessThanOrEqualToConstant: 92)
        ])

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "H Ξ M Λ N⚡"
        titleLabel.textColor = .white
        titleLabel.font = UIFont(name: "SpotifyMixUITitleVar-Bold", size: 18)
        titleLabel.setContentHuggingPriority(.required, for: .vertical)

        let subtitleLabel = UILabel()
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "View profile"
        subtitleLabel.font = UIFont(name: "SpotifyMixUITitleVar-Light", size: 12)
        subtitleLabel.textColor = .white
        subtitleLabel.setContentHuggingPriority(.required, for: .vertical)

        let profileDetailsContainer = UIStackView()
        profileDetailsContainer.translatesAutoresizingMaskIntoConstraints = false
        profileDetailsContainer.axis = .vertical
        profileDetailsContainer.distribution = .fillProportionally
        profileDetailsContainer.spacing = 0
        profileDetailsContainer.alignment = .leading
        profileDetailsContainer.addArrangedSubview(titleLabel)
        profileDetailsContainer.addArrangedSubview(subtitleLabel)

        profileImage.sd_setImage(
            with: URL(string: "https://i.scdn.co/image/ab6775700000b8a886e48ff7ac7fae9e4f7de2fc"),
            placeholderImage: UIImage(named: "placeholder")
        )

        profileContainer.addSubview(profileImage)
        profileContainer.addSubview(profileDetailsContainer)

        NSLayoutConstraint.activate([
            profileImage.centerYAnchor.constraint(equalTo: profileContainer.centerYAnchor),
            profileImage.leadingAnchor.constraint(equalTo: profileContainer.leadingAnchor, constant: 16),
            profileImage.topAnchor.constraint(greaterThanOrEqualTo: profileContainer.topAnchor, constant: 16),
            profileImage.bottomAnchor.constraint(lessThanOrEqualTo: profileContainer.bottomAnchor, constant: -16),
            profileImage.widthAnchor.constraint(equalToConstant: 60),
            profileImage.heightAnchor.constraint(equalToConstant: 60),

            profileDetailsContainer.leadingAnchor.constraint(equalTo: profileImage.trailingAnchor, constant: 12),
            profileDetailsContainer.trailingAnchor.constraint(equalTo: profileContainer.trailingAnchor, constant: -16),
            profileDetailsContainer.topAnchor.constraint(equalTo: profileContainer.topAnchor, constant: 16),
            profileDetailsContainer.bottomAnchor.constraint(equalTo: profileContainer.bottomAnchor, constant: -20),
        ])
    }
    
    private func setupDivider() {
        self.addSubview(divider)
        
        NSLayoutConstraint.activate([
            divider.heightAnchor.constraint(equalToConstant: 1),
            
            divider.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            divider.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            divider.topAnchor.constraint(equalTo: profileContainer.bottomAnchor),
        ])
        
    }

    private func setupMenuItems() {
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: divider.bottomAnchor, constant: 8),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: safeAreaLayoutGuide.bottomAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4)
        ])
        
        
        let menuItems: [(String, String)] = [
            ("Add account", "add"),
            ("Your Premium", "spotify"),
            ("Your Sound Capsule", "graph"),
            ("Recents", "recents"),
            ("Your Updates", "speaker"),
            ("Settings and privacy", "settings"),
        ]

        for (title, imageName) in menuItems {
            let item = UISMenuItemView(title: title, image: UIImage(named: imageName)) {
                print("\(title) pressed")
            }
            stackView.addArrangedSubview(item)
            NSLayoutConstraint.activate([
                item.leadingAnchor.constraint(equalTo: stackView.leadingAnchor),
                item.trailingAnchor.constraint(equalTo: stackView.trailingAnchor),
            ])
        }
    }
}

#Preview {
    let view = UISMenuView()
    view.frame = CGRect(x: 0, y: 0, width: 300, height: 800)
    return view
}
