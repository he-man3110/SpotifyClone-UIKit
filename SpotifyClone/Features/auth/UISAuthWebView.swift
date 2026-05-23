//
//  UISAuthWebView.swift
//  SampleApp
//
//  Created by Hemanth M B on 19/04/26.
//

import UIKit
import WebKit


class UISAuthWebView: UIView {
    
    var onRequestURl: ((URL) -> Bool)?
    
    private let webView = WKWebView()
    let spinner = UIActivityIndicatorView(style: .large)
    
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    init(url: URL) {
        super.init(frame: .zero)
        setup()
        load(url: url)
    }
    
    
    func load(url: URL) {
        self.spinner.startAnimating()
        webView.load(URLRequest(url: url))
    }
    
    func load(urlString: String) {
        guard let url = URL(string: urlString) else { return }
        self.spinner.startAnimating()
        load(url: url)
    }
    
    func goBack() { webView.goBack() }
    func goForward() { webView.goForward() }
    func reload() { webView.reload() }
    
    
    private func setup() {
        backgroundColor = UIColor(hex: "#121212")
        
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.backgroundColor = UIColor(hex: "#121212")
        webView.scrollView.backgroundColor = UIColor(hex: "#121212")
        webView.isOpaque = false
        webView.scrollView.showsVerticalScrollIndicator = false
        
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.hidesWhenStopped = true
        spinner.color = .systemGreen
        
        
        addSubview(webView)
        addSubview(spinner)
        
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: topAnchor),
            webView.bottomAnchor.constraint(equalTo: bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            spinner.centerYAnchor.constraint(equalTo: self.centerYAnchor),
            spinner.centerXAnchor.constraint(equalTo: self.centerXAnchor),
        ])
        
    }
}



extension UISAuthWebView: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            self.spinner.startAnimating()
            return
        }
                
        if let onRequestURl {
            print("Asking delegate to decide whether to load.")
            let shouldAllow = onRequestURl(url)
            decisionHandler(shouldAllow ? .allow : .cancel)
        } else {
            print("Skipping delegate to decide whether to load.")
            decisionHandler(.allow)
        }
    }
    
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        self.spinner.stopAnimating()
    }
    
}
