//
//  ModMailConversationView.swift
//  Infinity for Reddit
//
//  Created by joeylr2042 on 2026-04-14.
//

import SwiftUI
import MarkdownUI

struct ModMailConversationView: View {
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var navigationBarMenuManager: NavigationBarMenuManager
    @EnvironmentObject private var snackbarManager: SnackbarManager
    @EnvironmentObject private var customThemeViewModel: CustomThemeViewModel
    @EnvironmentObject private var modMailShareableViewModel: ModMailShareableViewModel
    
    @StateObject var modMailConversationViewModel: ModMailConversationViewModel
    
    //@State private var sendMessageTask: Task<Void, Never>?
    @State private var navigationBarMenuKey: UUID?
    @FocusState private var focusedField: FieldType?
    
    init(conversation: ModMailConversation) {
        _modMailConversationViewModel = StateObject(
            wrappedValue: ModMailConversationViewModel(
                conversation: conversation,
                modMailConversationRepository: ModMailConversationRepository()
            )
        )
    }
    
    var body: some View {
        RootView {
            if let conversation = modMailConversationViewModel.conversation {
                VStack(spacing: 0) {
                    if conversation.modMailItems.isEmpty {
                        Spacer()
                        
                        Text("No message")
                            .primaryText()
                        
                        Spacer()
                    } else {
                        if modMailConversationViewModel.isLoading {
                            HStack {
                                ProgressIndicator()
                            }
                            .frame(maxWidth: .infinity)
                            .padding(16)
                        }
                        
                        ScrollViewReader { proxy in
                            List {
                                ForEach(Array(conversation.modMailItems.enumerated()), id: \.element.id) { index, modMailItem in
                                    switch modMailItem {
                                    case let modMailMessage as ModMailMessage:
                                        let lastMessage = index == 0 ? nil : conversation.modMailItems[index - 1] as? ModMailMessage
                                        let isSentMessage = modMailMessage.author.name == AccountViewModel.shared.account.username
                                        ModMailMessageBubble(
                                            //isSentMessage: modMailMessage.isSentMessage,
                                            isSentMessage: isSentMessage,
//                                            shouldShowTail: index == 0
//                                            || conversation.modMailItems[index - 1].message.author.name != modMailMessage.message.author.name
//                                            || conversation.modMailItems[index - 1].isInternal != modMailMessage.isInternal,
                                            shouldShowTail: index == 0
                                            || lastMessage?.author.name != modMailMessage.author.name
                                            || lastMessage?.isInternal != modMailMessage.isInternal,
                                            modMailSenderLabel: modMailConversationViewModel.getModMailSenderLabelContent(
                                                modMailMessage: modMailMessage, isSentMessage: modMailMessage.author.name == AccountViewModel.shared.account.username
                                            ),
                                            isInternal: modMailMessage.isInternal
                                        ) {
                                            Markdown(modMailMessage.bodyMarkdown)
                                                .themedChatMessageMarkdown(
                                                    isSentMessage: isSentMessage
                                                )
                                                .markdownLinkHandler { url in
                                                    navigationManager.openLink(url)
                                                }
                                        }
                                        .listPlainItemNoInsets()
                                        .rotationEffect(.degrees(180))
                                        .id(modMailMessage.id)
                                    case let modMailAction as ModMailAction:
                                        VStack(spacing: 0) {
                                            HStack(spacing: 16) {
                                                Text(modMailAction.actionType.getDescription(author: modMailAction.author.name))
                                                    .primaryText()
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                
                                                TimeText(timeUTCInSeconds: modMailAction.dateUTC, forceShowElapsedTime: true)
                                                    .secondaryText()
                                                    .fixedSize(horizontal: true, vertical: false)
                                            }
                                            .padding(16)
                                            
                                            CustomDivider()
                                        }
                                        .frame(maxWidth: .infinity)
                                        .listPlainItemNoInsets()
                                        .rotationEffect(.degrees(180))
                                        .id(modMailAction.id)
                                    default:
                                        EmptyView()
                                    }
                                }
                            }
                            .rotationEffect(.degrees(180))
                            .themedList()
                            .scrollIndicators(.hidden)
                            .onTapGesture {
                                focusedField = nil
                            }
                            .onChange(of: modMailConversationViewModel.listScrollTarget) {
                                guard let target = modMailConversationViewModel.listScrollTarget else { return }
                                
                                proxy.scrollTo(target, anchor: .bottom)
                            }
                        }
                    }
                    
                    if conversation.isRepliable {
                        VStack(spacing: 12) {
                            ModMailReplyAsPicker(
                                selectedReplyAsOption: $modMailConversationViewModel.selectedReplyAsOption,
                                subredditName: conversation.owner.displayName,
                                isInternalConversation: modMailConversationViewModel.isInternalConversation
                            )
                            
                            HStack(spacing: 12) {
                                CustomTextField(
                                    "Type a message...",
                                    text: $modMailConversationViewModel.messageText,
                                    showBackground: false,
                                    fieldType: .message,
                                    focusedField: $focusedField
                                )
                                .submitLabel(.send)
                                .lineLimit(3)
                                .onSubmit {
                                    modMailConversationViewModel.sendMessage()
                                }
                                
                                ZStack {
                                    Button(action: {
                                        modMailConversationViewModel.sendMessage()
                                    }) {
                                        SwiftUI.Image(systemName: "paperplane.fill")
                                            .foregroundColor(Color(hex: modMailConversationViewModel.messageText.isEmpty ? customThemeViewModel.currentCustomTheme.secondaryTextColor : customThemeViewModel.currentCustomTheme.colorPrimaryLightTheme))
                                    }
                                    .disabled(modMailConversationViewModel.messageText.isEmpty || modMailConversationViewModel.sendMessageTask != nil)
                                    .opacity(modMailConversationViewModel.sendMessageTask == nil ? 1 : 0)
                                    
                                    ProgressIndicator()
                                        .opacity(modMailConversationViewModel.sendMessageTask == nil ? 0 : 1)
                                }
                            }
                            .padding(12)
                            .background(Color(hex: customThemeViewModel.currentCustomTheme.filledCardViewBackgroundColor))
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                            .clipped()
                        }
                        .padding(8)
                    }
                }
            } else {
                ZStack {
                    if modMailConversationViewModel.isLoading {
                        ProgressIndicator()
                    } else if let error = modMailConversationViewModel.error {
                        Text("Unable to load mod mail. Tap to retry. Error: \(error.localizedDescription)")
                            .primaryText()
                            .padding(16)
                            .onTapGesture {
                                modMailConversationViewModel.refreshModMailConversation()
                            }
                    } else {
                        Text("No message")
                            .primaryText()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task(id: modMailConversationViewModel.loadConversationFlag) {
            if let conversation = modMailConversationViewModel.conversation, conversation.isUpdated {
                return
            }
            
            await modMailConversationViewModel.loadModMailConversation()
            if let conversation = modMailConversationViewModel.conversation {
                modMailShareableViewModel.updatedConversation = conversation
            }
        }
        .themedNavigationBar()
        .addTitleToInlineNavigationBar(modMailConversationViewModel.navigationBarTitle)
        .showErrorUsingSnackbar(modMailConversationViewModel.$sendMessageError)
        .toolbar {
            NavigationBarMenu()
        }
        .onAppear {
            setUpMenu()
        }
        .onChange(of: modMailConversationViewModel.conversation) {
            setUpMenu()
        }
        .onDisappear {
            guard let navigationBarMenuKey else { return }
            navigationBarMenuManager.pop(key: navigationBarMenuKey)
        }
    }
    
    private func setUpMenu() {
        if let key = navigationBarMenuKey {
            navigationBarMenuManager.pop(key: key)
        }
        
        var menuItems: [NavigationBarMenuItem] = []
        let participantUsername = modMailConversationViewModel.participantUsername
        if !participantUsername.isEmpty {
            menuItems.append(NavigationBarMenuItem(title: "View Profile") {
                navigationManager.append(AppNavigation.userDetails(username: participantUsername))
            })
        } else if let subredditName = modMailConversationViewModel.conversation?.participantSubredditName {
            menuItems.append(NavigationBarMenuItem(title: "View Subreddit") {
                navigationManager.append(AppNavigation.subredditDetails(subredditName: subredditName))
            })
        }
        menuItems.append(NavigationBarMenuItem(title: "Refresh") {
            modMailConversationViewModel.refreshModMailConversation()
        })
        navigationBarMenuKey = navigationBarMenuManager.push(menuItems)
    }
    
//    private func sendMessage() {
//        guard sendMessageTask == nil else {
//            snackbarManager.showSnackbar(.info("A message is being sent"))
//            return
//        }
//        
////        let messageToSend = messageText
////        let subredditName = modMailConversationViewModel.conversation?.owner.displayName ?? ""
////        let selectedReplyAsOption = modMailConversationViewModel.selectedReplyAsOption
////        let authorName = selectedReplyAsOption.getAuthorName(
////            subredditName: subredditName
////        )
//        sendMessageTask = Task {
//            await modMailConversationViewModel.sendMessage()
//            
////            if let detail {
////                modMailShareableViewModel.updatedConversationDetail = detail
////                self.messageText = ""
////            }
//            self.sendMessageTask = nil
//        }
//    }
    
    private enum FieldType: Hashable {
        case message
    }
}
