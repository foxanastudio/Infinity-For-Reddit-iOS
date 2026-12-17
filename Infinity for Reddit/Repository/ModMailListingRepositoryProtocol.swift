//
//  ModMailListingRepositoryProtocol.swift
//  Infinity for Reddit
//
//  Created by joeylr2042 on 2026-04-08.
//

import Alamofire

public protocol ModMailListingRepositoryProtocol {
    func fetchModMailListing(queries: [String : String], interceptor: RequestInterceptor?) async throws -> ModMailListing
    func markAllModMailAsRead(subredditNames: [String], state: String) async throws
    func toggleArchiveConversation(_ conversation: ModMailConversation) async throws
    func toggleHighlightConversation(_ conversation: ModMailConversation) async throws
    func toggleReadConversation(_ conversation: ModMailConversation) async throws
}
