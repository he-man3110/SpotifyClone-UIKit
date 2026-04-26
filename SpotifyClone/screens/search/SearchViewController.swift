//
//  PlaylistViewController.swift
//  SampleApp
//
//  Created by Hemanth M B on 21/03/26.
//

import UIKit

class SearchViewController: BottomTabBarItemViewController {
    
    override var tabBarItemView: BottomTabBarItem {
        UIBottomTabBarItem(data: BottomTabBarItemData(title: "Search", icon: UIImage(named: "search"), selectedIcon: UIImage(named: "search_filled")))
    }
    
    let cellReuseIdentifier = "cell"
    let cellHeaderIdentifier = "cell-header"
    let videocellReuseIdentifier = "video-cell"
    
    enum Section: Int, CaseIterable {
        case firstGrid
        case secondGrid
        case thirdGrid
        
        var title: String {
            switch self {
            case .firstGrid: return "Your Top Genres"
            case .secondGrid: return "Discover something new"
            case .thirdGrid: return "Browse all"
            }
        }
    }

    enum Item: Hashable {
        case gridItem(id: UUID, title: String, imageUrl: String, backgroundColor: UIColor)
        case gridVideo(id: UUID, videoUrl: String)
    }
    
    var data: [[Item]] = []
    
    private var collectionView: UICollectionView!
    private var searchHeaderView: UISSearchHeaderView!

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor(hex: "#121212")
    
        data = [
            self.firstSectionItems,
            self.secondSectionItems,
            self.thirdSectionItems,
        ]
        
        
        setUpCollectionView()
        setUpSearchHeaderView()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        let headerHeight = searchHeaderView.systemLayoutSizeFitting(CGSize(width: view.bounds.width, height: UIView.layoutFittingCompressedSize.height)).height
        
        collectionView.contentInset.top = headerHeight
        collectionView.contentInset.bottom = 150
        collectionView.verticalScrollIndicatorInsets.top = headerHeight
    }
    
    
    private func setUpCollectionView() {
        collectionView = UICollectionView(frame: view.bounds,
                                              collectionViewLayout: prepareLayout())
        collectionView.backgroundColor = UIColor(hex: "#121212")
        collectionView.showsVerticalScrollIndicator = true
        collectionView.indicatorStyle = .white
        collectionView.register(UISBrowseCategoryCell.self, forCellWithReuseIdentifier: cellReuseIdentifier)
        collectionView.register(UISVideoCell.self, forCellWithReuseIdentifier: videocellReuseIdentifier)
        
        collectionView.register(UISListHeaderCellView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: cellHeaderIdentifier)
        
        collectionView.dataSource = self
        collectionView.delegate = self
        
        view.addSubview(collectionView)
    }
    
    private func setUpSearchHeaderView() {
        let cover = UIView()
        cover.translatesAutoresizingMaskIntoConstraints = false
        cover.backgroundColor = UIColor(hex: "#121212")
        
        searchHeaderView = UISSearchHeaderView()
        searchHeaderView.translatesAutoresizingMaskIntoConstraints = false

        
        view.addSubview(searchHeaderView)
        view.addSubview(cover)
        
        NSLayoutConstraint.activate([
            searchHeaderView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchHeaderView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchHeaderView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            cover.topAnchor.constraint(equalTo: view.topAnchor),
            cover.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            cover.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            cover.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
        ])
    }
    
    private func prepareLayout() -> UICollectionViewLayout {
        let layout = UICollectionViewCompositionalLayout { sectionIndex, environment -> NSCollectionLayoutSection? in
            switch sectionIndex {
                case 0:
                return self.gridSection(columns: 2, itemHeight: 80, headerHeight: 40)
                case 1:
                    return self.gridSection(columns: 3, itemHeight: 180, headerHeight: 40)
                case 2:
                    return self.gridSection(columns: 2, itemHeight: 100, headerHeight: 40)
                default:
                    return nil
            }
        }
        
        return layout
    }
        
    private func gridSection(columns: Int, itemHeight: CGFloat, headerHeight: CGFloat? = nil) -> NSCollectionLayoutSection {
        
        var header: NSCollectionLayoutBoundarySupplementaryItem?
        if let height = headerHeight {
            let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0),
                                                    heightDimension: .estimated(height))
            header = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize,
                                                                     elementKind: UICollectionView.elementKindSectionHeader,
                                                                     alignment: .top)
            header?.edgeSpacing = NSCollectionLayoutEdgeSpacing(leading: nil, top: .fixed(16), trailing: nil, bottom: nil)
        }
        
        
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0 / CGFloat(columns)),
                                              heightDimension: .absolute(itemHeight))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        
        
        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0),
                                               heightDimension: .estimated(itemHeight))
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize,
                                                       repeatingSubitem: item,
                                                       count: columns)
        group.interItemSpacing = .fixed(16)

        
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 16
        section.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 16, bottom: 20, trailing: 16)
        
        
        if let header {
            section.boundarySupplementaryItems = [header]
        }
        
        return section
    }

    
    let firstSectionItems: [Item] = [
        .gridItem(id: UUID(), title: "Made For You", imageUrl: "https://t.scdn.co/images/ea364e99656e46a096ea1df50f581efe", backgroundColor: UIColor(hex: "#1e3264")),
        
        .gridItem(id: UUID(), title: "New Releases", imageUrl: "https://i.scdn.co/image/ab67fb8200005caf194fec0fdc197fb9e4fe8e64", backgroundColor: UIColor(hex: "#608108")),
        
        .gridItem(id: UUID(), title: "Summer", imageUrl: "https://i.scdn.co/image/ab67fb8200005caf097a46192e6bb67e52cdff60", backgroundColor: UIColor(hex: "#27856a")),
        .gridItem(id: UUID(), title: "Hindi", imageUrl: "https://i.scdn.co/image/ab67fb8200005caff5976b97bcf10d98acbae2cd", backgroundColor: UIColor(hex: "#dc148c")),
        
        .gridItem(id: UUID(), title: "Telugu", imageUrl: "https://i.scdn.co/image/ab67fb8200005caf80699a8b7d59a21b38f964bd", backgroundColor: UIColor(hex: "#ba5d07")),
        
        .gridItem(id: UUID(), title: "Podcast Charts", imageUrl: "https://t.scdn.co/images/7262179db37c498480ef06bfacb60310.jpeg", backgroundColor: UIColor(hex: "#0d73ec"))
    ]
    
    let secondSectionItems: [Item] = [
        .gridVideo(id: UUID(), videoUrl: "https://www.w3schools.com/tags/mov_bbb.mp4"),
        .gridVideo(id: UUID(), videoUrl: "https://www.w3schools.com/tags/mov_bbb.mp4"),
        .gridVideo(id: UUID(), videoUrl: "https://www.w3schools.com/tags/mov_bbb.mp4"),
    ]
    
    let thirdSectionItems: [Item] = [
        .gridItem(id: UUID(), title: "Rock", imageUrl: "https://i.scdn.co/image/ab67fb8200005cafda4c849095796a9e5d2c4ddb", backgroundColor: UIColor(hex: "#006450")),
        
        .gridItem(id: UUID(), title: "Sleep", imageUrl: "https://i.scdn.co/image/ab67fb8200005caf1cef0cee1e498abb8e74955f", backgroundColor: UIColor(hex: "#1e3264")),
        
        .gridItem(id: UUID(), title: "Workout", imageUrl: "https://i.scdn.co/image/ab67fb8200005caf6af6d83c78493644c9b0627b", backgroundColor: UIColor(hex: "#777777"))
    ]
    
}


extension SearchViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.data[section].count
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return self.data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let item = data[indexPath.section][indexPath.item]
        
        var imageSize: CGFloat = 0
        var cell: UICollectionViewCell!
        
        switch indexPath.section {
            case 0:
                imageSize = 70
                cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellReuseIdentifier, for: indexPath)
            case 1:
                imageSize = 70
                cell = collectionView.dequeueReusableCell(withReuseIdentifier: videocellReuseIdentifier, for: indexPath)
            case 2:
                imageSize = 70
                cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellReuseIdentifier, for: indexPath)
            default:
                imageSize = 100
                cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellReuseIdentifier, for: indexPath)
        }
        
        switch item {
            case .gridItem(_, let title, let imageUrl, let color):
            
            if let cell = cell as? UISBrowseCategoryCell {
                cell.configure(title: title, imageUrl: imageUrl, color: color, imageSize: imageSize)
            }
        case .gridVideo(_, let videoUrl):
            if let cell = cell as? UISVideoCell {
                cell.configure(url: videoUrl)
            }
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let cell = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: cellHeaderIdentifier, for: indexPath) as! UISListHeaderCellView
        
        var title: String
        
        switch indexPath.section {
            case 0: title = "Start browsing"
            case 1: title = "Discover something new"
            case 2: title = "Browse all"
            default: title = ""
        }
        
        cell.configure(label: title)
        
        return cell
    }
}

extension SearchViewController: UICollectionViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // content insets are added to normalize the scrollview offset.
        let offsetY = scrollView.contentOffset.y + scrollView.contentInset.top + view.safeAreaInsets.top
        let maxTranslation: CGFloat = searchHeaderView.titleContainer.frame.height + 16
        let translation = min(max(offsetY, 0), maxTranslation)

        searchHeaderView.transform = CGAffineTransform(translationX: 0, y: -translation)
    }
}


#if DEBUG

import SwiftUI

struct MixedListViewControllerPreview: UIViewControllerRepresentable {

    func makeUIViewController(context: Context) -> UIViewController {
        return SearchViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

#Preview {
    MixedListViewControllerPreview()

}

#endif
