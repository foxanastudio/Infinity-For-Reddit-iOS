//
//  InterfaceSettingsViewNavigation.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2025-09-11.
//

enum InterfaceSettingsViewNavigation: Hashable {
    case font
    case timeFormat
    case post
    case postDetails
    case comment
    
    var navigationBarTitle: String {
        return switch self {
        case .font:
            "Font"
        case .timeFormat:
            "Time Format"
        case .post:
            "Post"
        case .postDetails:
            "Post Details"
        case .comment:
            "Comment"
        }
    }
}
