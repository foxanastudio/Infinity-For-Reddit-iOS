//
//  AdaptiveNavigationSplitViewNavigationState.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-24.
//

import SwiftUI

class AdaptiveNavigationSplitViewNavigationState: ObservableObject {
    @Published var destination: [AnyHashable] = []
    @Published var navigationBarTitle: [String] = []
    
    func append(_ destination: AnyHashable, _ navigationBarTitle: String) {
        withAnimation {
            if destination is SettingsViewNavigation {
                self.destination.removeAll()
                self.navigationBarTitle.removeAll()
            }
            self.destination.append(destination)
            self.navigationBarTitle.append(navigationBarTitle)
        }
    }
    
    func goBack() {
        withAnimation {
            self.destination.popLast()
            self.navigationBarTitle.popLast()
        }
    }
}
