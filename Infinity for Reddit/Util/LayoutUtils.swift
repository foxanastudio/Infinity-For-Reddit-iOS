//
//  LayoutUtils.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-22.
//

import UIKit
import SwiftUI

func isIpad() -> Bool {
    return UIDevice.current.userInterfaceIdiom == .pad
}

func shouldShowAdaptiveLayout() -> Bool {
    return UIDevice.current.userInterfaceIdiom == .pad || InterfaceUserDefaultsUtils.useAdaptiveDetailLayoutIphoneDuo
}

enum LayoutConstants {
    static let minimumWidthForSplitView: CGFloat = 760
}

@available(anyAppleOS 27.1, *)
// return duoLeftPaneWidth, duoRightPaneWidth, duoHingeWidth
func getDuoDivision(_ proxy: GeometryProxy) -> (CGFloat?, CGFloat?, CGFloat?) {
    let division = proxy.reservedRegions(kind: .division).first {
        $0.frame.height > $0.frame.width
    }
    if let division {
        let leftPaneWidth = division.frame.minX
        let rightPaneWidth = proxy.size.width - division.frame.maxX
        let hingeWidth = division.frame.width
        
        if leftPaneWidth < 200 || rightPaneWidth < 200 {
            return (nil, nil, nil)
        } else {
            return (leftPaneWidth, rightPaneWidth, hingeWidth)
        }
    } else {
        return (nil, nil, nil)
    }
}
