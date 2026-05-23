//
//  CGFloat+extensions.swift
//  SpotifyClone
//
//  Created by Hemanth M B on 02/05/26.
//

import UIKit
import Foundation

extension CGFloat {

    func interpolated(
        inputRange: (CGFloat, CGFloat),
        outputRange: (CGFloat, CGFloat)
    ) -> CGFloat {
        
        let (inMin, inMax) = inputRange
        let (outMin, outMax) = outputRange
        
        let normalized = (self - inMin) / (inMax - inMin)
        let clamped = Swift.min(Swift.max(normalized, 0), 1)
        
        return outMin + (outMax - outMin) * clamped
    }
}
