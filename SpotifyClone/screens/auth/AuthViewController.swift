//
//  AuthViewController.swift
//  SampleApp
//
//  Created by Hemanth M B on 19/04/26.
//

import UIKit
import Combine

class AuthViewController: UIViewController {

    
    let webView: UISAuthWebView = UISAuthWebView()
    
    private let vm = AuthViewModel()
    private var authUrl: AuthURLResult?
    
    private var cancellables = Set<AnyCancellable>()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setUpWebView()
        
        webView.onRequestURl = { [weak self] url in
            let urlComponents = URLComponents(url: url, resolvingAgainstBaseURL: false)
            
            let doesContaineCode = urlComponents?.queryItems?.contains(where: { $0.name == "code" }) ?? false
            
            print("Does contain code : \(doesContaineCode)")
            print("URL : \(url.absoluteString)")

            if (doesContaineCode) {
                guard let code = urlComponents?.queryItems?.first(where: { $0.name == "code" })?.value else {
                    print("URL Did not contain code, heading back to auth page")
                    self?.showAuthenticatePage()
                    return false
                }

                print("Got Auth Code : \(code)")
                self?.onAuthenticationComplete(code: code)
                return false
            }
            
            return true
        }

        
        do {
            authUrl = try vm.getAuthURL()
            if let url = authUrl?.url {
                print("Trying to load : \(url.absoluteString)")
                webView.load(url: url)
            }
        } catch {
            print("❌ AuthViewController: Failed to generate auth URL — \(error)")
        }
        
        showAuthenticatePage()
        observeAuthState()
    }
    
    
    private func setUpWebView() {
        self.webView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(webView)
        self.view.backgroundColor = UIColor(hex: "#121212")

        
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }
    
    private func showAuthenticatePage() {
        do {
            authUrl = try vm.getAuthURL()
            if let url = authUrl?.url {
                print("Trying to load : \(url.absoluteString)")
                self.startLoading(url: url)
            }
        } catch {
            print("❌ AuthViewController: Failed to generate auth URL — \(error)")
        }
    }
    
    private func observeAuthState() {
        AuthStore.shared.$authState
            .receive(on: DispatchQueue.main)
            .sink { value in
                switch value {
                case .authenticated:
                    print("AuthPage: User Authenticated")
                    self.webView.spinner.stopAnimating()
                    self.navigateToHome()
                    break
                case .loading:
                    print("AuthPage: Authenticating...")
                    self.webView.spinner.startAnimating()
                    break
                case .error(let errorString):
                    print("AuthPage: Error: \(errorString)")
                    break
                default:
                    self.webView.spinner.stopAnimating()
                    break
                }
            }.store(in: &cancellables)
    }
    
    private func onAuthenticationComplete(code: String) {
        guard let codeVerifier = authUrl?.codeVerifier else {
            self.showAuthenticatePage()
            return
        }
        print("Performing login....")
        vm.login(using: code, codeVerifier: codeVerifier)
    }
    
    private func navigateToHome() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            
            let tabBarVC = TabBarViewController()
            tabBarVC.modalTransitionStyle = .partialCurl
            tabBarVC.modalPresentationStyle = .popover
            
            self.view.window?.rootViewController = tabBarVC
            self.view.window?.makeKeyAndVisible()
        }
    }
    
    
    func startLoading(url: URL?) {
        guard let url = url else { return }
        webView.load(url: url)
    }
    


}
