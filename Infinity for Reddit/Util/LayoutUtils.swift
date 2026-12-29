//
//  LayoutUtils.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-22.
//

import UIKit

func shouldShowAdaptiveLayout() -> Bool {
    return UIDevice.current.userInterfaceIdiom == .pad || InterfaceUserDefaultsUtils.useAdaptiveDetailLayoutIphoneDuo
}

enum LayoutConstants {
    static let minimumWidthForSplitView: CGFloat = 760
}
