//
//  ModMailListingViewModel.swift
//  Infinity for Reddit
//
//  Created by joeylr2042 on 2026-04-09.
//

import Foundation
import IdentifiedCollections

@MainActor
public class ModMailListingViewModel: ObservableObject {
    @Published var modMailState: ModMailState = .all
    @Published var conversations: IdentifiedArrayOf<ModMailConversation> = []
    @Published var loadModMailFlag: Bool = false
    @Published var isInitialLoad: Bool = true
    @Published var isInitialLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var error: Error?
    @Published var hasMarkedAllAsRead: Bool = false
    
    var modMailSort: ModMailSort = .recent
    
    //private var messages: [String: ModMailMessage] = [:]
    private var conversationIds: Set<String> = []
    private var after: String? = nil
    //private var loadGeneration: Int = 0
    private var refreshModMailListingContinuation: CheckedContinuation<Void, Never>?
    
    public let modMailListingRepository: ModMailListingRepositoryProtocol
    
    var hasMorePages: Bool {
        isInitialLoad || !(after == nil || after?.isEmpty == true)
    }
    
    var isPullToRefreshing: Bool {
        refreshModMailListingContinuation != nil
    }
    
    init(modMailListingRepository: ModMailListingRepositoryProtocol) {
        self.modMailListingRepository = modMailListingRepository
    }
    
    public func initialLoadModMailListing() async {
        guard isInitialLoad else {
            return
        }
        
        await loadModMailListing(isRefreshWithContinuation: refreshModMailListingContinuation != nil)
    }
    
    public func loadModMailListing(isRefreshWithContinuation: Bool = false) async {
        guard !isInitialLoading, !isLoadingMore, isRefreshWithContinuation || hasMorePages else {
            return
        }
        
        let isInitialLoadCopy = isInitialLoad
        //let generation = loadGeneration
        
        if conversations.isEmpty || isRefreshWithContinuation {
            isInitialLoading = true
        } else {
            isLoadingMore = true
        }
        
        if isInitialLoad {
            isInitialLoad = false
        }
        
        self.error = nil
        
        do {
            try Task.checkCancellation()
            
            let modMailListing = try await modMailListingRepository.fetchModMailListing(
                queries: [
                    "after": isRefreshWithContinuation ? "" : (after ?? ""),
                    "state": modMailState.rawValue,
                    "sort": modMailSort.rawValue
                ],
                interceptor: nil
            )
            
            try Task.checkCancellation()
            
//            guard generation == loadGeneration else {
//                return
//            }
            
            let existingConversationIds = isRefreshWithContinuation ? Set<String>() : conversationIds
            let newConversations = modMailListing.conversations.filter {
                !existingConversationIds.contains($0.id)
            }
            
            if isRefreshWithContinuation {
                //self.messages.removeAll()
                self.conversationIds.removeAll()
                self.conversations.removeAll()
            }
            
            if (newConversations.isEmpty) {
                self.after = nil
            } else {
                //self.messages.merge(modMailListing.messages) { _, new in new }
                self.conversationIds.formUnion(newConversations.map(\.id))
                
                postProcessConversations(newConversations)
                
                self.conversations.append(contentsOf: newConversations)
                self.after = modMailListing.after
            }
            
            if isRefreshWithContinuation {
                finishPullToRefresh()
            }
            
            self.isInitialLoading = false
            self.isLoadingMore = false
        } catch {
//            guard generation == loadGeneration else {
//                return
//            }
            
            if !(error is CancellationError) {
                self.error = error
                printInDebugOnly("Error fetching mod mail listing: \(error)")
            }
            
            if isRefreshWithContinuation {
                finishPullToRefresh()
            } else {
                self.isInitialLoad = isInitialLoadCopy
            }
            self.isInitialLoading = false
            self.isLoadingMore = false
        }
    }
    
    private func postProcessConversations(_ conversations: [ModMailConversation]) {
        conversations.forEach { conversation in
            conversation.latestMessagePreview = conversation.getLatestMessagePreview(isReversed: true)
        }
    }
    
    func refreshModMailListingWithContinuation() async {
        await withCheckedContinuation { continuation in
            refreshModMailListingContinuation = continuation
            refreshModMailListing()
        }
    }
    
    func refreshModMailListing() {
        //loadGeneration += 1
        isInitialLoad = true
        isInitialLoading = false
        isLoadingMore = false
        hasMarkedAllAsRead = false
        
        if refreshModMailListingContinuation == nil {
            after = nil
            //messages.removeAll()
            conversationIds.removeAll()
            conversations.removeAll()
        }
        
        loadModMailFlag.toggle()
    }
    
    func changeModMailState(_ modMailState: ModMailState) {
        if modMailState != self.modMailState {
            self.modMailState = modMailState
            refreshModMailListing()
        }
    }
    
    func changeModMailSort(_ modMailSort: ModMailSort) {
        if modMailSort != self.modMailSort {
            self.modMailSort = modMailSort
            refreshModMailListing()
        }
    }
    
    func finishPullToRefresh() {
        refreshModMailListingContinuation?.resume()
        refreshModMailListingContinuation = nil
    }
    
    func markAllAsRead() async throws {
        var subredditNames: [String] = []
        for conversation in conversations {
            guard let subredditName = conversation.owner.displayName?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !subredditName.isEmpty,
                  !subredditNames.contains(subredditName) else {
                continue
            }
            subredditNames.append(subredditName)
        }
        
        try await modMailListingRepository.markAllModMailAsRead(
            subredditNames: subredditNames,
            state: modMailState.rawValue
        )
        
        hasMarkedAllAsRead = true
    }
    
    func toggleArchiveConversation(_ conversation: ModMailConversation) {
        Task {
            do {
                try await modMailListingRepository.toggleArchiveConversation(conversation)
                
                conversation.isArchived.toggle()
                conversations[id: conversation.id] = conversation
//                if modMailState.contains(conversation) {
//                    conversations[id: conversation.id] = conversation
//                } else {
//                    conversationIds.remove(conversation.id)
//                    conversations.remove(id: conversation.id)
//                }
            } catch {
                self.error = error
            }
        }
    }
    
    func toggleHighlightConversation(_ conversation: ModMailConversation) {
        Task {
            do {
                try await modMailListingRepository.toggleHighlightConversation(conversation)
                
                conversation.isHighlighted.toggle()
                conversations[id: conversation.id] = conversation
//                if modMailState == .highlighted && !conversation.isHighlighted {
//                    conversationIds.remove(conversation.id)
//                    conversations.remove(id: conversation.id)
//                } else {
//                    conversations[id: conversation.id] = conversation
//                }
            } catch {
                self.error = error
            }
        }
    }
    
    func toggleReadConversation(_ conversation: ModMailConversation) {
        Task {
            do {
                try await modMailListingRepository.toggleReadConversation(conversation)
                
                conversation.isRead.toggle()
                conversations[id: conversation.id] = conversation
            } catch {
                self.error = error
            }
        }
    }
    
//    func getLatestMessagePreview(for conversation: ModMailConversation) -> String {
//        ModMailListing.getLatestMessagePreview(for: conversation, messages: messages)
//    }
    
    func updateConversation(_ updatedConversation: ModMailConversation) {
        //conversation.refreshConversationMetadata()
        
        //let updatedConversation = conversation.conversation
//        let conversationId = updatedConversation.id ?? ""
//
//        guard !updatedConversation.id.isEmpty else {
//            return
//        }
        
        //let existingIndex = conversations.firstIndex(where: { $0.id == updatedConversation.id})
        
//        guard existingIndex != nil || modMailState.contains(updatedConversation) else {
//            return
//        }
        
        //messages.merge(conversation.messages) { _, new in new }
        
        if let existingIndex = conversations.firstIndex(where: { $0.id == updatedConversation.id}) {
            updatedConversation.latestMessagePreview = updatedConversation.getLatestMessagePreview(isReversed: true)
            conversations.remove(at: existingIndex)
            conversations.insert(updatedConversation, at: existingIndex)
        }
        
        //updatedConversation.lastUnread = nil
        //updatedConversation.latestMessagePreview = getLatestMessagePreview(for: updatedConversation)
        //conversationIds.insert(updatedConversation.id)
//        if let existingIndex {
//            conversations.insert(updatedConversation, at: existingIndex)
//        } else {
//            conversations.insert(updatedConversation, at: 0)
//        }
    }
}
