//
//  UIView+extentions.swift
//  SampleApp
//
//  Created by Hemanth M B on 19/04/26.
//
import UIKit

extension UIView {
    
    func showBorder(color: UIColor?) {
        self.layer.borderWidth = 1.0
        self.layer.borderColor = color?.cgColor ?? UIColor.red.cgColor
    }

}
