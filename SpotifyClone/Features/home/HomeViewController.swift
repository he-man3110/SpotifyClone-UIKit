//
//  HomeViewController.swift
//  SampleApp
//
//  Created by Hemanth M B on 21/03/26.
//

import UIKit

class HomeViewController: BottomTabBarItemViewController {
    
    
    override var tabBarItemView: BottomTabBarItem {
        UIBottomTabBarItem(data: BottomTabBarItemData(title: "Home", icon: UIImage(named: "home"), selectedIcon: UIImage(named: "home_filled")))
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor(hex: "#181818")
        
    }
    
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        self.title = "Home"
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc private func toggleSideMenu() {
        if let toggleSideBar = self.toggleSideBar {
            toggleSideBar()
        }
    }
    

}
