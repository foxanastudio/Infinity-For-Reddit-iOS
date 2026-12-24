//
//  AboutSettingsViewNavigation.swift
//  Infinity for Reddit
//
//  Created by joeylr2042 on 2025-12-11
//

enum AboutSettingsViewNavigation: Hashable {
    case acknowledgement
    case credits
    
    var navigationBarTitle: String {
        return switch self {
        case .acknowledgement:
            "Acknowledgements"
        case .credits:
            "Credits"
        }
    }
}
