//
//  SettingsViewNavigation.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2025-04-04.
//

enum SettingsViewNavigation: Hashable {
    case notification
    case interface
    case theme
    case video
    case gesturesAndButtons
    case security
    case dataSavingMode
    case proxy
    case postHistory
    case contentSensitivityFilter
    case postFilter(postToBeAdded: Post? = nil, subredditToBeAdded: String? = nil, userToBeAdded: String? = nil)
    case commentFilter(commentToBeAdded: Comment? = nil)
    case sortType
    case miscellaneous
    case advanced
    case manageSubscription
    case about
    
    var navigationBarTitle: String {
        return switch self {
        case .notification:
            "Notification"
        case .interface:
            "Interface"
        case .theme:
            "Theme"
        case .video:
            "Video"
        case .gesturesAndButtons:
            "Gestures & Buttons"
        case .security:
            "Security"
        case .dataSavingMode:
            "Data Saving Mode"
        case .proxy:
            "Proxy"
        case .postHistory:
            "Post History"
        case .contentSensitivityFilter:
            "Content Sensitivity Filter"
        case .postFilter:
            "Post Filter"
        case .commentFilter:
            "Comment Filter"
        case .sortType:
            "Sort Type"
        case .miscellaneous:
            "Miscellaneous"
        case .advanced:
            "Advanced"
        case .manageSubscription:
            ""
        case .about:
            "About"
        }
    }
}
