//
//  TabBarViewController.swift
//  SampleApp
//
//  Created by Hemanth M B on 20/03/26.
//

import UIKit

class TabBarViewController: BottomTabBarViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        let homeVC = HomeViewController()
        let libraryVC = LibraryViewController()
        let searchVC = SearchViewController()
        
        self.addTab(viewController: homeVC)
        self.addTab(viewController: searchVC)
        self.addTab(viewController: libraryVC)
    }

}
