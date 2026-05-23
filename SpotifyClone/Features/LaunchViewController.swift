//
//  LaunchViewController.swift
//  SampleApp
//
//  Created by Hemanth M B on 20/03/26.
//

import UIKit
import Combine

class LaunchViewController: UIViewController {
    
    private var cancellables = Set<AnyCancellable>()
    private let vm = AuthViewModel()
    

    override func viewDidLoad() {
        super.viewDidLoad()
        vm.initialize()
        
        // Do any additional setup after loading the view.
        view.backgroundColor = UIColor(hex: "#121212")
        view.alpha = 0
        
        let image = UIImage(named: "spotify-logo")?.withRenderingMode(.alwaysTemplate)
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = UIColor(hex: "#1ED760")
        imageView.frame = CGRect(x: 0, y: 0, width: 150, height: 150)
        imageView.center = view.center
        view.addSubview(imageView)
        
        
        UIView.animate(withDuration: 0.6, delay: 0) {
            self.view.alpha = 1.0
        }
        
        observeStore()
    }
    
    
    private func observeStore() {
        AuthStore.shared.$authState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] authState in
                
                print("Got Auth State : \(authState)")
                switch (authState) {
                    case .authenticated:
                        self?.onAuthenticationSuccess()
                    case .loading:
                        self?.showLoadingSpinner()
                    case .error:
                        self?.showAuthScreen()
                    case .unknown:
                        self?.showAuthScreen()
                }
            }.store(in: &cancellables)
    }
    
    private func showAuthScreen() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            
            print("Displaying Authentication Screen")
            
            let authViewController = AuthViewController()
            authViewController.modalTransitionStyle = .partialCurl
            authViewController.modalPresentationStyle = .popover
            
            self.view.window?.rootViewController = authViewController
            self.view.window?.makeKeyAndVisible()
        }
    }
    
    private func showLoadingSpinner() {
        print("Displaying Loading Spinner")
    }
    
    private func onAuthenticationSuccess() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            
            print("Displaying Tab Bar Screen")
            
            let tabBarVC = TabBarViewController()
            tabBarVC.modalTransitionStyle = .partialCurl
            tabBarVC.modalPresentationStyle = .popover
            
            self.view.window?.rootViewController = tabBarVC
            self.view.window?.makeKeyAndVisible()
        }
    }
    
}


extension UIViewController {
    func pinToSafeArea(view toPin: UIView) {
        toPin.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            toPin.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            toPin.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            toPin.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            toPin.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        ])
    }
}
