//
//  LibraryViewController.swift
//  SampleApp
//
//  Created by Hemanth M B on 21/03/26.
//

import UIKit

class LibraryViewController: BottomTabBarItemViewController {
    
    override var tabBarItemView: BottomTabBarItem {
        UIBottomTabBarItem(data: BottomTabBarItemData(title: "Library", icon: UIImage(named: "library"), selectedIcon: UIImage(named: "library_filled")))
        
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        self.view.backgroundColor = .white
    }
    
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
