//
//  InboxListingAdaptiveView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-21.
//

import SwiftUI

struct InboxListingAdaptiveView: View {
    @State private var selectedInbox: Inbox?
    @State private var showAdaptiveLayout = shouldShowAdaptiveLayout()
    
    @Binding private var hasReadAllMessages: Bool
    
    let messageWhere: MessageWhere
    let isPresented: Bool
    
    init(
        messageWhere: MessageWhere,
        hasReadAllMessages: Binding<Bool>,
        isPresented: Bool
    ) {
        self.messageWhere = messageWhere
        self._hasReadAllMessages = hasReadAllMessages
        self.isPresented = isPresented
    }
    
    var body: some View {
        if showAdaptiveLayout && messageWhere == MessageWhere.messages {
            AdaptiveListDetailScaffold(
                selection: $selectedInbox,
                list: { inbox in
                    InboxListingView(
                        messageWhere: messageWhere,
                        hasReadAllMessages: $hasReadAllMessages,
                        isPresented: isPresented,
                        isInAdaptiveLayout: true
                    ) { inbox in
                        selectedInbox = inbox
                    }
                    .themedNavigationBar()
                    .addTitleToInlineNavigationBar("Popular")
                },
                detail: { inbox, isCompact, onBack in
                    InboxConversationView(inbox: inbox, isInAdaptiveLayout: true)
                },
                emptyDetailView: {
                    ContentUnavailableView(
                        "No Conversation Selected",
                        systemImage: "text.bubble",
                        description: Text("Select a conversation from the list to view its details.")
                    )
                }
            )
        } else {
            InboxListingView(
                messageWhere: messageWhere,
                hasReadAllMessages: $hasReadAllMessages,
                isPresented: isPresented,
                isInAdaptiveLayout: false
            )
        }
    }
}
