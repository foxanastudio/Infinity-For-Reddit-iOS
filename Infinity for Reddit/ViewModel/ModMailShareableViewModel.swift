//
//  ModMailShareableViewModel.swift
//  Infinity for Reddit
//
//  Created by joeylr2042 on 2026-07-06.
//

import Foundation

@MainActor
class ModMailShareableViewModel: ObservableObject {
    @Published var updatedConversation: ModMailConversation?
    
    func consumeUpdatedConversation() -> ModMailConversation? {
        let conversation = updatedConversation
        updatedConversation = nil
        return conversation
    }
}
