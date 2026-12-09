//
//  ModMailSort.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-08.
//

enum ModMailSort: String, CaseIterable {
    case unread
    case recent
    case mod
    case user
    
    var title: String {
        switch self {
        case .unread:
            return "Unread"
        case .recent:
            return "Recent"
        case .mod:
            return "Mod"
        case .user:
            return "User"
        }
    }
}
