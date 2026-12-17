//
//  ModMailConversationRepositoryProtocol.swift
//  Infinity for Reddit
//
//  Created by joeylr2042 on 2026-04-15.
//

import Alamofire

public protocol ModMailConversationRepositoryProtocol {
    func fetchModMailConversationAndAuthor(conversationId: String) async throws -> (conversation: ModMailConversation, author: ModMailAuthor?)
    
    func sendMessage(message: String, conversationId: String, isAuthorHidden: Bool, isInternal: Bool) async throws
}
