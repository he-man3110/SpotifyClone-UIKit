//
//  CustomTabBarItemViewController.swift
//  SampleApp
//
//  Created by Hemanth M B on 28/03/26.
//

import UIKit

protocol TabBarItemViewController: UIViewController {
    var tabBarItemView: BottomTabBarItem { get }
    
    var toggleSideBar: (() -> Void)? { get set }
    
}

// Subclass this instead of UIViewController for any screen
// that lives ,inside CustomTabBarViewController.
// Override tabItemData to provide your tab's icon & title.
class BottomTabBarItemViewController: UIViewController, TabBarItemViewController {
    
    var tabBarItemView: BottomTabBarItem {
        UIBottomTabBarItem()
    }
    
    var toggleSideBar: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
    }
}

