//
//  ModMailListingView.swift
//  Infinity for Reddit
//
//  Created by joeylr2042 on 2026-04-09.
//

import SwiftUI

struct ModMailListingView: View {
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var navigationBarMenuManager: NavigationBarMenuManager
    @EnvironmentObject private var modMailShareableViewModel: ModMailShareableViewModel
    @EnvironmentObject private var customThemeViewModel: CustomThemeViewModel
    
    @StateObject var modMailListingViewModel: ModMailListingViewModel
    @State private var navigationBarMenuKey: UUID?
    @State private var showModMailStateSheet: Bool = false
    @State private var showModMailSortSheet: Bool = false
    @State private var showConversationOptionsSheet: Bool = false
    @State private var conversationForOptionsSheet: ModMailConversation?
    
    init() {
        _modMailListingViewModel = StateObject(
            wrappedValue: ModMailListingViewModel(
                modMailListingRepository: ModMailListingRepository()
            )
        )
    }
    
    var body: some View {
        RootView {
            if modMailListingViewModel.conversations.isEmpty {
                ZStack {
                    if modMailListingViewModel.isInitialLoading {
                        ProgressIndicator()
                    } else if modMailListingViewModel.isInitialLoad, let error = modMailListingViewModel.error {
                        Text("Unable to load mod mail. Tap to retry. Error: \(error.localizedDescription)")
                            .primaryText()
                            .padding(16)
                            .onTapGesture {
                                modMailListingViewModel.refreshModMailListing()
                            }
                    } else {
                        Text("No conversation")
                            .primaryText()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(modMailListingViewModel.conversations, id: \.id) { conversation in
                        ModMailConversationItemView(
                            conversation: conversation,
                            latestMessagePreview: conversation.latestMessagePreview,
                            isHighlighted: conversation.isHighlighted,
                            hasMarkedAllAsRead: modMailListingViewModel.hasMarkedAllAsRead,
                            onTap: {
                                navigationManager.append(
                                    AppNavigation.modMailConversation(conversation: conversation)
                                )
                            },
                            onLongPress: {
                                conversationForOptionsSheet = conversation
                                showConversationOptionsSheet = true
                            }
                        )
                        .limitedWidth()
                        .listPlainItemNoInsets()
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button {
                                modMailListingViewModel.toggleArchiveConversation(conversation)
                            } label: {
                                Label(conversation.isArchived ? "Unarchive" : "Archive", systemImage: conversation.isArchived ? "arrow.up.bin" : "archivebox")
                            }
                            .tint(Color(hex: customThemeViewModel.currentCustomTheme.archivedTint))
                            
                            Button {
                                modMailListingViewModel.toggleHighlightConversation(conversation)
                            } label: {
                                Label(conversation.isHighlighted ? "Unhighlight" : "Highlight", systemImage: conversation.isHighlighted ? "star.slash" : "star")
                            }
                            .tint(.yellow)
                            
                            Button {
                                modMailListingViewModel.toggleReadConversation(conversation)
                            } label: {
                                Label(conversation.isRead ? "Unread" : "Read", systemImage: conversation.isRead ? "eye.slash" : "eye")
                            }
                            .tint(.blue)
                        }
                    }
                    if modMailListingViewModel.hasMorePages {
                        HStack {
                            ProgressIndicator()
                                .task {
                                    guard !modMailListingViewModel.isPullToRefreshing else {
                                        return
                                    }
                                    await modMailListingViewModel.loadModMailListing()
                                }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(16)
                        .listPlainItemNoInsets()
                    }
                }
                .scrollBounceBehavior(.always)
                .themedList()
                .showErrorUsingSnackbar(modMailListingViewModel.$error)
                .refreshable {
                    await modMailListingViewModel.refreshModMailListingWithContinuation()
                }
            }
        }
        .task(id: modMailListingViewModel.loadModMailFlag) {
            await modMailListingViewModel.initialLoadModMailListing()
        }
        .addTitleToInlineNavigationBar(
            "\(modMailListingViewModel.modMailState.title) - \(modMailListingViewModel.modMailSort.title)",
        )
        .toolbar {
            NavigationBarMenu()
        }
        .onAppear {
            setUpMenu()
            updateSharedConversationIfNeeded()
        }
        .onDisappear {
            guard let navigationBarMenuKey else {
                return
            }
            navigationBarMenuManager.pop(key: navigationBarMenuKey)
        }
        .wrapContentSheet(isPresented: $showModMailStateSheet) {
            ModMailStateSheet(currentModMailState: modMailListingViewModel.modMailState) { modMailState in
                modMailListingViewModel.changeModMailState(modMailState)
            }
        }
        .wrapContentSheet(isPresented: $showModMailSortSheet) {
            ModMailSortSheet(currentModMailSort: modMailListingViewModel.modMailSort) { modMailSort in
                modMailListingViewModel.changeModMailSort(modMailSort)
            }
        }
        .wrapContentSheet(isPresented: $showConversationOptionsSheet) {
            if let conversationForOptionsSheet {
                ModMailConversationOptionsSheet(
                    conversation: conversationForOptionsSheet,
                    onToggleArchive: {
                        modMailListingViewModel.toggleArchiveConversation(conversationForOptionsSheet)
                    },
                    onToggleHighlight: {
                        modMailListingViewModel.toggleHighlightConversation(conversationForOptionsSheet)
                    },
                    onToggleRead: {
                        modMailListingViewModel.toggleReadConversation(conversationForOptionsSheet)
                    }
                )
            }
        }
    }
    
    private func setUpMenu() {
        if let key = navigationBarMenuKey {
            navigationBarMenuManager.pop(key: key)
        }
        
        navigationBarMenuKey = navigationBarMenuManager.push([
            NavigationBarMenuItem(title: "Create Mod Mail") {
                navigationManager.append(AppNavigation.createModMailConversation)
            },
            NavigationBarMenuItem(title: "Filter Mod Mail") {
                showModMailStateSheet = true
            },
            NavigationBarMenuItem(title: "Sort") {
                showModMailSortSheet = true
            },
            NavigationBarMenuItem(title: "Mark All as Read") {
                Task {
                    do {
                        try await modMailListingViewModel.markAllAsRead()
                    } catch {
                        await MainActor.run {
                            modMailListingViewModel.error = error
                        }
                    }
                }
            },
            NavigationBarMenuItem(title: "Refresh") {
                modMailListingViewModel.refreshModMailListing()
            }
        ])
    }
    
    private func updateSharedConversationIfNeeded() {
        guard let conversation = modMailShareableViewModel.consumeUpdatedConversation() else {
            return
        }
        
        modMailListingViewModel.updateConversation(conversation)
    }
}

struct ModMailConversationItemView: View {
    @EnvironmentObject private var customThemeViewModel: CustomThemeViewModel
    
    let conversation: ModMailConversation
    let latestMessagePreview: String
    let isHighlighted: Bool
    let hasMarkedAllAsRead: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            TouchRipple(action: onTap, onLongPress: onLongPress) {
                VStack(spacing: 4) {
                    HStack(alignment: .top, spacing: 8) {
                        ModMailParticipantsView(
                            participantDisplayNames: conversation.participantDisplayNames,
                            messageCount: conversation.numMessages
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Spacer()
                            .frame(width: 16)
                        
                        HStack(spacing: 8) {
                            if isHighlighted {
                                SwiftUI.Image(systemName: "star.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: customThemeViewModel.currentCustomTheme.colorPrimaryLightTheme))
                            }
                            
                            TimeText(timeUTCInSeconds: conversation.lastUpdatedUtc, forceShowElapsedTime: true)
                                .primaryText()
                            
                            if !conversation.isRead && !hasMarkedAllAsRead {
                                Circle()
                                    .frame(width: 10, height: 10)
                                    .foregroundStyle(Color(hex: customThemeViewModel.currentCustomTheme.colorAccent))
                            }
                        }
                        .fixedSize(horizontal: true, vertical: false)
                    }
                    
                    RowText("r/\(conversation.owner.displayName ?? "-")")
                        .primaryText()
                    
                    RowText(conversation.subject)
                        .primaryText()
                    
                    RowText(latestMessagePreview.isEmpty ? "-" : latestMessagePreview)
                        .lineLimit(1)
                        .secondaryText()
                }
                .contentShape(Rectangle())
                .padding(16)
            }
            
            CustomDivider()
        }
    }
}
