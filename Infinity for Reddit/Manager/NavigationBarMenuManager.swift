//
//  NavigationBarMenuManager.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2025-06-01.
//

import Foundation

public class NavigationBarMenuManager: ObservableObject {
    @Published var itemDict: [UUID : [NavigationBarMenuItem]] = [:]
    @Published var sectionNameDict: [UUID : String] = [:]
    
    var items: [NavigationBarMenuItem] {
        itemDict.flatMap { $1 }
    }
    
    func push(_ items: [NavigationBarMenuItem], sectionName: String? = nil) -> UUID {
        let key = UUID()
        itemDict[key] = items
        if let sectionName {
            sectionNameDict[key] = sectionName
        }
        return key
    }
    
    func pop(key: UUID) {
        itemDict.removeValue(forKey: key)
        sectionNameDict.removeValue(forKey: key)
    }
}
