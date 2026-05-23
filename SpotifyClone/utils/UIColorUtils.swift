//
//  UIColorUtils.swift
//  SpotifyClone
//
//  Created by Hemanth M B on 23/05/26.
//
import UIKit

class UIColorUtils {
    
    static func generateBackgroundColor(from colors: [UIColor]) -> UIColor {
        
        guard !colors.isEmpty else {
            return .black
        }

        let scoredColors: [(color: UIColor, score: CGFloat)] = colors.compactMap { color in
            
            let hsb = color.hsb

            // Reject colors that are too dark/light/desaturated
            guard hsb.b > 0.15 else { return nil }
            guard hsb.b < 0.95 else { return nil }
            guard hsb.s > 0.2 else { return nil }

            let score =
                (hsb.s * 0.7)
                +
                ((1 - hsb.b) * 0.3)

            return (color, score)
        }

        guard let best = scoredColors.max(by: { $0.score < $1.score }) else {
            return UIColor(white: 0.1, alpha: 1)
        }

        let hsb = best.color.hsb

        // Darken + slightly desaturate
        let finalBrightness = max(hsb.b * 0.45, 0.18)
        let finalSaturation = hsb.s * 0.85

        return UIColor(
            hue: hsb.h,
            saturation: finalSaturation,
            brightness: finalBrightness,
            alpha: 1
        )
    }
}
