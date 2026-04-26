//
//  CustomTabBarViewController.swift
//  SampleApp
//
//  Created by Hemanth M B on 21/03/26.
//

import UIKit


class BottomTabBarViewController: UIViewController {
    
    private(set) var viewControllers: [TabBarItemViewController] = [] {
        didSet {
            self.renderTabBarItems()
        }
    }
    
    // When activeTabIndex changes, update tab item highlight & swap screen
    var activeTabIndex: Int? {
        didSet {
            self.notifyActiveTabVC()
            if let index = activeTabIndex {
                self.showScreen(at: index)
            }
        }
    }
    
    private var mainView: UIView!
    private var menuView: UIView!
    private var tabBarView: UISBottomTabBarView!
    
    private var panGesture: UIPanGestureRecognizer!
    
    private let menuWidthFraction = 0.92
    private var menuWidth: CGFloat {
        return self.view.frame.width * menuWidthFraction
    }
    private var isMenuOpen: Bool = false
    private var currentMenuOffset: CGFloat = 0 {
        didSet {
            isMenuOpen = currentMenuOffset == menuWidth
        }
    }
    

    override func viewDidLoad() {
        super.viewDidLoad()
        

        // Set up the Main container view.
        self.mainView = UIView()
        self.mainView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(self.mainView)
        
        NSLayoutConstraint.activate([
            self.mainView.topAnchor.constraint(equalTo: self.view.topAnchor),
            self.mainView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            self.mainView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            self.mainView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
        ])
        
        
        // Menu Bar Container UI
        self.menuView = UISMenuView()
        self.view.addSubview(self.menuView)
        
        self.menuView.isUserInteractionEnabled = true
        self.menuView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            self.menuView.topAnchor.constraint(equalTo: self.mainView.topAnchor),
            self.menuView.bottomAnchor.constraint(equalTo: self.mainView.bottomAnchor),
            self.menuView.trailingAnchor.constraint(equalTo: self.mainView.leadingAnchor),
            self.menuView.widthAnchor.constraint(equalTo: self.mainView.widthAnchor, multiplier: menuWidthFraction),
        ])
        
        self.panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePanGesture))
        self.mainView.addGestureRecognizer(panGesture)
        self.panGesture.delegate = self
        
        
        // TODO:  Side Bar Menu UI

        
        
        
        // Bottom Tab Bar UI
        self.tabBarView = UISBottomTabBarView()
        self.tabBarView.translatesAutoresizingMaskIntoConstraints = false
        self.mainView.addSubview(self.tabBarView)
        
        NSLayoutConstraint.activate([
            self.tabBarView.leadingAnchor.constraint(equalTo: self.mainView.leadingAnchor),
            self.tabBarView.trailingAnchor.constraint(equalTo: self.mainView.trailingAnchor),
            self.tabBarView.bottomAnchor.constraint(equalTo: self.mainView.bottomAnchor),
            self.tabBarView.topAnchor.constraint(equalTo: self.mainView.safeAreaLayoutGuide.bottomAnchor, constant: -54)
        ])

        self.view.isUserInteractionEnabled = true
    }
    
    
    
    func addTab(viewController v: BottomTabBarItemViewController, at position: Int? = nil) {
        if let p = position {
            self.viewControllers.insert(v, at: p)
        } else {
            self.viewControllers.append(v)
        }
    }
    
    func removeTab(at position: Int) {
        self.viewControllers.remove(at: position)
    }
    
    // Builds a UICustomTabBarItem for each view controller
    private func renderTabBarItems() {
        
        self.tabBarView.stackView?.arrangedSubviews.forEach { $0.removeFromSuperview() }
//        tabItemViews.removeAll()
        
        for (index, vc) in viewControllers.enumerated() {
            let tabItem = vc.tabBarItemView
            
            tabItem.tag = index
            tabItem.onTap = { [weak self] in
                self?.activeTabIndex = index
            }
            
            tabItem.translatesAutoresizingMaskIntoConstraints = false
            self.tabBarView.addArrangedTabItem(tabItem)
            

            NSLayoutConstraint.activate([
                tabItem.heightAnchor.constraint(equalTo: tabBarView.heightAnchor),
            ])
        }
        
        // Select first tab by default
        if activeTabIndex == nil && !viewControllers.isEmpty {
            activeTabIndex = 0
        } else {
            notifyActiveTabVC()
        }
    }
    
    // Highlights the selected tab item, unhighlights others
    private func notifyActiveTabVC() {
        let tabItemViews = self.tabBarView.stackView.arrangedSubviews
        for (index, itemView) in tabItemViews.enumerated() {
            (itemView as? BottomTabBarItem)?.isSelected = (index == activeTabIndex)
        }
    }
    
    // Swaps the visible child view controller
    private func showScreen(at index: Int) {
        guard index < viewControllers.count else { return }
        
        print("Showing screen at index: \(index)")
        
        // Remove current child VC
        children.forEach {
            $0.willMove(toParent: nil)
            $0.view.removeFromSuperview()
            $0.removeFromParent()
        }
        
        // Add new child VC
        let viewControllerToDisplay = viewControllers[index]
        
        // Set handler to toggle the menu bar.
        viewControllerToDisplay.toggleSideBar = { [weak self] in
            self?.animateMenu(open: !(self?.isMenuOpen ?? true))
        }
        
        addChild(viewControllerToDisplay)
        viewControllerToDisplay.view.translatesAutoresizingMaskIntoConstraints = false

        // Insert screen content below the tab bar
        if let bottomTabBarStackView = tabBarView {
            self.mainView.insertSubview(viewControllerToDisplay.view, belowSubview: bottomTabBarStackView)
        } else {
            // Safety fallback - will never run.
            view.addSubview(viewControllerToDisplay.view)
        }
        
        NSLayoutConstraint.activate([
            viewControllerToDisplay.view.topAnchor.constraint(equalTo: mainView.topAnchor),
            viewControllerToDisplay.view.leadingAnchor.constraint(equalTo: mainView.leadingAnchor),
            viewControllerToDisplay.view.trailingAnchor.constraint(equalTo: mainView.trailingAnchor),
            viewControllerToDisplay.view.bottomAnchor.constraint(equalTo: mainView.bottomAnchor),
        ])
        
        viewControllerToDisplay.didMove(toParent: self)
    }
    
    @objc private func handlePanGesture(_ gesture: UIPanGestureRecognizer) {
        
        let translation = gesture.translation(in: self.menuView)
        
        switch gesture.state {
        case .began:
            currentMenuOffset = self.mainView.transform.tx
        case .changed:
            
            // Filter out diagonal or vertical pans.
            let velocity = gesture.velocity(in: self.view)
            if abs(velocity.x) < abs(velocity.y) {
                return
            }
            
            currentMenuOffset += translation.x
            let clamped = max(0, min(menuWidth, currentMenuOffset))
            
            self.mainView.transform = CGAffineTransform(translationX: clamped, y: 0)
            self.menuView.transform = CGAffineTransform(translationX: clamped, y: 0)
            
            
            self.mainView.layoutIfNeeded()
            self.menuView.layoutIfNeeded()
        case .ended, .cancelled:
            handlePanEnd(gesture)
        default:
            break
        }
        
        gesture.setTranslation(.zero, in: self.view)
    }
    
    private func handlePanEnd(_ gesture: UIPanGestureRecognizer) {
        let velocity = gesture.velocity(in: self.view)
        let shouldOpen: Bool
        
        // 🔥 Velocity-based decision
        if abs(velocity.x) > 500 {
            shouldOpen = velocity.x > 0
        } else {
            // 📏 Position-based decision
            shouldOpen = currentMenuOffset > (menuWidth * 0.5)
        }
        
        animateMenu(open: shouldOpen)
    }
    
    private func animateMenu(open: Bool) {
        let target = open ? menuWidth : 0
        currentMenuOffset = target

        UIView.animate(
            withDuration: 0.25,
            delay: 0,
            usingSpringWithDamping: 0.8,
            initialSpringVelocity: 0.5,
            options: [.curveEaseOut],
        ) {
            self.mainView.transform = CGAffineTransform(translationX: target, y: 0)
            self.menuView.transform = CGAffineTransform(translationX: target, y: 0)
        }
    }
    
}


extension BottomTabBarViewController: UIGestureRecognizerDelegate {
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        let locationInMenu = touch.location(in: self.menuView)
        let locationInMain = touch.location(in: self.mainView)
        
//        print("view: \(locationInView.x), menu: \(locationInMenu.x), main: \(locationInMain.x)")
        
        let isFromEdge = locationInMain.x <= 36
        let isInsideMenu = self.menuView.bounds.contains(locationInMenu)
        
        return isFromEdge || isInsideMenu
    }
}
