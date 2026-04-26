//
//  UISBrowseCategoryCell.swift
//  SpotifyClone
//
//  Created by Hemanth M B on 25/04/26.
//
import UIKit
import SDWebImage

final class UISBrowseCategoryCell: UICollectionViewCell {
    
    private let titleLabel = UILabel()
    private let imageView = UIImageView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        contentView.layer.cornerRadius = 6
        contentView.clipsToBounds = true
        
        titleLabel.textColor = .white
        titleLabel.font = UIFont(name: "SpotifyMixUITitleVar-Bold", size: 14)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        imageView.transform = CGAffineTransform.init(rotationAngle: .pi / 8)
//        imageView.transform = imageView.transform.translatedBy(x: 0, y: 10)
        imageView.layer.cornerRadius = 6
        imageView.clipsToBounds = true
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 20),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: 2),
            
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80),
            
        ])
        
        
        
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    func configure(title t: String, imageUrl url: String, color: UIColor, imageSize: CGFloat?) {
        contentView.backgroundColor = color
        titleLabel.text = t
        imageView.sd_setImage(with: URL(string: url))
        
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: imageSize ?? 80),
            imageView.heightAnchor.constraint(equalToConstant: imageSize ?? 80),
        ])
    }
    
    
}

