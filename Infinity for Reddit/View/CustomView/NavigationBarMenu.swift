//
//  NavigationBarMenu.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2025-06-01.
//

import SwiftUI

struct NavigationBarMenu: View {
    @EnvironmentObject var navigationBarMenuManager: NavigationBarMenuManager
    
    var body: some View {
        if navigationBarMenuManager.items.isEmpty {
            EmptyView()
        } else {
            Menu {
                ForEach(Array(navigationBarMenuManager.itemDict), id: \.key) { key, value in
                    if let sectionName = navigationBarMenuManager.sectionNameDict[key] {
                        Section(sectionName) {
                            ForEach(value) { item in
                                Button(item.title, action: item.action)
                            }
                        }
                    } else {
                        ForEach(value) { item in
                            Button(item.title, action: item.action)
                        }
                    }
                }
            } label: {
                if #available(iOS 26, *) {
                    SwiftUI.Image(systemName: "ellipsis")
                        .imageScale(.large)
                } else {
                    SwiftUI.Image(systemName: "ellipsis.circle")
                        .imageScale(.large)
                }
            }
        }
    }
}
