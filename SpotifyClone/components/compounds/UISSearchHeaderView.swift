//
//  UISSearchHeaderView.swift
//  SpotifyClone
//
//  Created by Hemanth M B on 25/04/26.
//
import UIKit

final class UISSearchHeaderView: UIView {
    
    
    private(set) var titleContainer: UIView!
    private let topPadding: CGFloat = 8
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
//    override func layoutSubviews() {
//        super.layoutSubviews()
//        topFrameheight = titleContainer.frame.height + topPadding
//    }
    
    private func setupView() {
        
        let container = UIStackView()
        container.axis = .vertical
        container.distribution = .fill
        container.spacing = 16
        container.alignment = .fill
        container.backgroundColor = UIColor(hex: "#121212")
        container.translatesAutoresizingMaskIntoConstraints = false
        
        
        let contentContainer = UIView()
        titleContainer = contentContainer
//        titleContainer.layer.borderColor = UIColor.red.cgColor
//        titleContainer.layer.borderWidth = 1
        
        let profileImageSize = 36.0
        let profileImage = UISClickableButton()
        profileImage.translatesAutoresizingMaskIntoConstraints = false
        profileImage.layer.cornerRadius = profileImageSize / 2
        profileImage.backgroundColor = .green
        
    
        let headerLabel = UILabel()
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.text = "Search"
        headerLabel.font = UIFont(name: "SpotifyMixUITitleVar-Bold", size: 22)
        headerLabel.textColor = .white
        
        let cameraButton = UISClickableButton()
        cameraButton.translatesAutoresizingMaskIntoConstraints = false
        cameraButton.imageView.image = UIImage(named: "camera")?.withRenderingMode(.alwaysTemplate)
        cameraButton.imageView.tintColor = .white


        contentContainer.addSubview(profileImage)
        contentContainer.addSubview(headerLabel)
        contentContainer.addSubview(cameraButton)

        NSLayoutConstraint.activate([
            profileImage.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            profileImage.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            profileImage.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor),
            
            profileImage.widthAnchor.constraint(equalToConstant: profileImageSize),
            profileImage.heightAnchor.constraint(equalToConstant: profileImageSize),
            
            headerLabel.leadingAnchor.constraint(equalTo: profileImage.trailingAnchor, constant: 12),
            headerLabel.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            headerLabel.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor),
            
            cameraButton.heightAnchor.constraint(equalToConstant: 40),
            cameraButton.widthAnchor.constraint(equalToConstant: 40),
            
            cameraButton.leadingAnchor.constraint(equalTo: headerLabel.trailingAnchor, constant: 12),
            cameraButton.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            cameraButton.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor),
            cameraButton.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor),
        ])
        
        
        container.addArrangedSubview(contentContainer)
        
        
        let searchBar = UIControl()
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.layer.cornerRadius = 8
        searchBar.backgroundColor = .white
        
        let searchLabel = UILabel()
        searchLabel.translatesAutoresizingMaskIntoConstraints = false
        searchLabel.text = "What do you want to listen to?"
        searchLabel.font = UIFont(name: "SpotifyMixUITitleVar-Light", size: 14)
        searchLabel.textColor = .black
        
        let searchIcon = UIImage(named: "search")
        let searchImage = UIImageView(image: searchIcon)
        searchImage.translatesAutoresizingMaskIntoConstraints = false
        searchIcon?.withRenderingMode(.alwaysTemplate)
        searchImage.tintColor = .black
        
        searchBar.addSubview(searchImage)
        searchBar.addSubview(searchLabel)
        
        NSLayoutConstraint.activate([
            searchImage.heightAnchor.constraint(equalToConstant: 20),
            searchImage.widthAnchor.constraint(equalToConstant: 20),
            
            searchImage.leadingAnchor.constraint(equalTo: searchBar.leadingAnchor, constant: 16),
            searchImage.topAnchor.constraint(equalTo: searchBar.topAnchor, constant: 14),
            searchImage.bottomAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: -14),
            
            searchLabel.leadingAnchor.constraint(equalTo: searchImage.trailingAnchor, constant: 8),
            searchLabel.trailingAnchor.constraint(equalTo: searchBar.trailingAnchor, constant: -16),
            searchLabel.topAnchor.constraint(equalTo: searchBar.topAnchor),
            searchLabel.bottomAnchor.constraint(equalTo: searchBar.bottomAnchor),
        ])
        
        container.addArrangedSubview(searchBar)
        
        
        addSubview(container)
        backgroundColor = UIColor(hex: "#121212")
        
        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            container.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            container.topAnchor.constraint(equalTo: topAnchor, constant: topPadding),
            container.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),
        ])

    }
    
    
}


#Preview {
    let container = UIView()
    container.backgroundColor = .systemBackground

    container.layer.borderColor = UIColor.black.cgColor
    container.layer.borderWidth = 1

    let view = UISSearchHeaderView()
    view.translatesAutoresizingMaskIntoConstraints = false

    container.addSubview(view)

    NSLayoutConstraint.activate([
        
        view.topAnchor.constraint(equalTo: container.safeAreaLayoutGuide.topAnchor),
        view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
        view.trailingAnchor.constraint(equalTo: container.trailingAnchor)
    ])

    return container
}
