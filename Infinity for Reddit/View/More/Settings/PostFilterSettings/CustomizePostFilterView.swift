//
//  CustomizePostFilterView.swift
//  Infinity for Reddit
//
//  Created by joeylr2042 on 2024-12-07.
//

import SwiftUI
import Swinject
import Combine

struct CustomizePostFilterView: View {
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var customizePostFilterViewModel: CustomizePostFilterViewModel
    
    @State private var subredditSelectionPurpose: SubredditSelectionSheetPurpose?
    @State private var userSelectionPurpose: UserSelectionSheetPurpose?
    
    @FocusState private var focusedField: FieldType?
    
    private let showInSheet: Bool
    private let isInAdaptiveLayout: Bool
    private let adaptiveNavigationSplitViewNavigationState: AdaptiveNavigationSplitViewNavigationState?
    private let onApplyPostFilter: ((PostFilter) -> Void)?
    
    init(
        _ postFilter: PostFilter?,
        showInSheet: Bool = false,
        isInAdaptiveLayout: Bool,
        adaptiveNavigationSplitViewNavigationState: AdaptiveNavigationSplitViewNavigationState? = nil,
        onApplyPostFilter: ((PostFilter) -> Void)? = nil
    ) {
        self.showInSheet = showInSheet
        self.isInAdaptiveLayout = isInAdaptiveLayout
        self.adaptiveNavigationSplitViewNavigationState = adaptiveNavigationSplitViewNavigationState
        self.onApplyPostFilter = onApplyPostFilter
        _customizePostFilterViewModel = StateObject(
            wrappedValue: CustomizePostFilterViewModel(
                postFilter: postFilter,
                customizePostFilterRepository: CustomizePostFilterRepository()
            )
        )
    }
    
    init(
        _ postFilter: PostFilter?,
        postToBeAdded: Post?,
        subredditToBeAdded: String?,
        userToBeAdded: String?,
        selectedFieldsToAddToPostFilter: [SelectedFieldToAddToPostFilter]?,
        isInAdaptiveLayout: Bool,
        adaptiveNavigationSplitViewNavigationState: AdaptiveNavigationSplitViewNavigationState? = nil
    ) {
        self.showInSheet = false
        self.isInAdaptiveLayout = isInAdaptiveLayout
        self.adaptiveNavigationSplitViewNavigationState = adaptiveNavigationSplitViewNavigationState
        self.onApplyPostFilter = nil
        _customizePostFilterViewModel = StateObject(
            wrappedValue: CustomizePostFilterViewModel(
                postFilter: postFilter,
                postToBeAdded: postToBeAdded,
                subredditToBeAdded: subredditToBeAdded,
                userToBeAdded: userToBeAdded,
                selectedFieldsToAddToPostFilter: selectedFieldsToAddToPostFilter,
                customizePostFilterRepository: CustomizePostFilterRepository()
            )
        )
    }
    
    var body: some View {
        RootView {
            VStack(spacing: 0) {
                if showInSheet {
                    HStack(spacing: 0) {
                        Text("Cancel")
                            .neutralTextButton()
                            .onTapGesture {
                                dismiss()
                            }
                        
                        Spacer()
                        
                        if let onApplyPostFilter = onApplyPostFilter {
                            Text("Apply")
                                .positiveTextButton()
                                .padding(.trailing, 16)
                                .onTapGesture {
                                    onApplyPostFilter(customizePostFilterViewModel.getPostFilter())
                                    dismiss()
                                }
                        }
                        
                        Text("Save")
                            .positiveTextButton()
                            .onTapGesture {
                                customizePostFilterViewModel.savePostFilter()
                            }
                    }
                    .padding(16)
                }
                
                ScrollViewReader { proxy in
                    ScrollView {
                        FilledCardView {
                            VStack(spacing: 16) {
                                Text("The name should be unique.")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Post Filter Name",
                                                text: $customizePostFilterViewModel.name,
                                                singleLine: true,
                                                showBackground: false,
                                                fieldType: .postFilterName,
                                                focusedField: $focusedField)
                                .submitLabel(.done)
                                .id(FieldType.postFilterName)
                            }
                            .padding(16)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 8)
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                        
                        FilledCardView {
                            VStack(spacing: 0) {
                                Text("To see certain types of posts, please turn on the switch corresponding to the types.")
                                    .primaryText()
                                    .padding(.horizontal, 16)
                                    .padding(.top, 16)
                                    .padding(.bottom, 8)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                TogglePreference(
                                    isEnabled: $customizePostFilterViewModel.showText,
                                    title: "Text",
                                    icon: "text.page",
                                    isInAdaptiveLayout: isInAdaptiveLayout
                                )
                                
                                TogglePreference(
                                    isEnabled: $customizePostFilterViewModel.showLink,
                                    title: "Link",
                                    icon: "link",
                                    isInAdaptiveLayout: isInAdaptiveLayout
                                )
                                
                                TogglePreference(
                                    isEnabled: $customizePostFilterViewModel.showImage,
                                    title: "Image",
                                    icon: "photo",
                                    isInAdaptiveLayout: isInAdaptiveLayout
                                )
                                
                                TogglePreference(
                                    isEnabled: $customizePostFilterViewModel.showGif,
                                    title: "Gif",
                                    icon: "photo",
                                    isInAdaptiveLayout: isInAdaptiveLayout
                                )
                                
                                TogglePreference(
                                    isEnabled: $customizePostFilterViewModel.showVideo,
                                    title: "Video",
                                    icon: "video",
                                    isInAdaptiveLayout: isInAdaptiveLayout
                                )
                                
                                TogglePreference(
                                    isEnabled: $customizePostFilterViewModel.showGallery,
                                    title: "Gallery",
                                    icon: "square.stack",
                                    isInAdaptiveLayout: isInAdaptiveLayout
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                        
                        FilledCardView {
                            VStack(spacing: 0) {
                                Text("To only see sensitive or spoiler posts, please turn on the corresponding switch.")
                                    .primaryText()
                                    .padding(.horizontal, 16)
                                    .padding(.top, 16)
                                    .padding(.bottom, 8)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                TogglePreference(
                                    isEnabled: $customizePostFilterViewModel.onlySensitive,
                                    title: "Only Sensitive Content",
                                    icon: "figure.child.and.lock",
                                    isInAdaptiveLayout: isInAdaptiveLayout
                                )
                                
                                TogglePreference(
                                    isEnabled: $customizePostFilterViewModel.onlySpoiler,
                                    title: "Only Spoiler",
                                    icon: "exclamationmark.triangle.fill",
                                    isInAdaptiveLayout: isInAdaptiveLayout
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                        
                        FilledCardView {
                            VStack(spacing: 16) {
                                Text("Posts will be filtered out if they contain the following keywords in their title")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Title: excludes keywords (key1,key2)",
                                                text: $customizePostFilterViewModel.excludesKeywords,
                                                showBackground: false,
                                                fieldType: .excludeKeywords,
                                                focusedField: $focusedField)
                                    .lineLimit(1...5)
                                    .id(FieldType.excludeKeywords)
                                
                                Text("Posts will be filtered out if they do not contain the following keywords in their title.")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Title: contains keywords (key1,key2)",
                                                text: $customizePostFilterViewModel.containsKeywords,
                                                showBackground: false,
                                                fieldType: .containKeywords,
                                                focusedField: $focusedField)
                                    .lineLimit(1...5)
                                    .id(FieldType.containKeywords)
                            }
                            .padding(16)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                        
                        FilledCardView {
                            VStack(spacing: 16) {
                                Text("Posts will be filtered out if their title matches the following regular expression.")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Title: excludes regex",
                                                text: $customizePostFilterViewModel.excludesRegex,
                                                showBackground: false,
                                                fieldType: .titleExcludeRegex,
                                                focusedField: $focusedField)
                                    .lineLimit(1...5)
                                    .id(FieldType.titleExcludeRegex)
                                
                                Text("Posts will be filtered out if their title does not match the following regular expression.")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Title: contains regex",
                                                text: $customizePostFilterViewModel.containsRegex,
                                                showBackground: false,
                                                fieldType: .titleContainRegex,
                                                focusedField: $focusedField)
                                    .lineLimit(1...5)
                                    .id(FieldType.titleContainRegex)
                            }
                            .padding(16)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                        
                        FilledCardView {
                            VStack(spacing: 16) {
                                Text("Posts from the following subreddits will be filtered out.")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                HStack(spacing: 0) {
                                    CustomTextField("E.g. funny,AskReddit",
                                                    text: $customizePostFilterViewModel.excludeSubreddits,
                                                    showBackground: false,
                                                    fieldType: .excludeSubreddits,
                                                    focusedField: $focusedField)
                                        .lineLimit(1...5)
                                        .id(FieldType.excludeSubreddits)
                                    
                                    Button(action: {
                                        subredditSelectionPurpose = .excludeSubreddits
                                    }) {
                                        SwiftUI.Image(systemName: "plus.bubble")
                                            .resizable()
                                            .scaledToFit()
                                            .primaryIcon()
                                            .frame(width: 28)
                                    }
                                    .padding(.leading, 16)
                                }
                                
                                Text("Posts will be filtered out if they are not from the following subreddits")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                HStack(spacing: 0) {
                                    CustomTextField("E.g. funny,AskReddit",
                                                    text: $customizePostFilterViewModel.containSubreddits,
                                                    showBackground: false,
                                                    fieldType: .containSubreddits,
                                                    focusedField: $focusedField)
                                        .lineLimit(1...5)
                                        .id(FieldType.containSubreddits)
                                    
                                    Button(action: {
                                        subredditSelectionPurpose = .containSubreddits
                                    }) {
                                        SwiftUI.Image(systemName: "plus.bubble")
                                            .resizable()
                                            .scaledToFit()
                                            .primaryIcon()
                                            .frame(width: 28)
                                    }
                                    .padding(.leading, 16)
                                }
                            }
                            .padding(16)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                        
                        FilledCardView {
                            VStack(spacing: 16) {
                                Text("Posts submitted by the following users will be filtered out.")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                HStack {
                                    CustomTextField("E.g. Hostilenemy,random",
                                                    text: $customizePostFilterViewModel.excludeUsers,
                                                    showBackground: false,
                                                    fieldType: .excludeUsers,
                                                    focusedField: $focusedField)
                                        .lineLimit(1...5)
                                        .id(FieldType.excludeUsers)
                                    
                                    Button(action: {
                                        userSelectionPurpose = .excludeUsers
                                    }) {
                                        SwiftUI.Image(systemName: "person.crop.circle.badge.plus")
                                            .resizable()
                                            .scaledToFit()
                                            .primaryIcon()
                                            .frame(width: 28)
                                    }
                                    .padding(.leading, 16)
                                }
                                
                                Text("Posts will be filtered out if they are not from the following users.")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                HStack {
                                    CustomTextField("E.g. Hostilenemy,random",
                                                    text: $customizePostFilterViewModel.containUsers,
                                                    showBackground: false,
                                                    fieldType: .containUsers,
                                                    focusedField: $focusedField)
                                        .lineLimit(1...5)
                                        .id(FieldType.containUsers)
                                    
                                    Button(action: {
                                        userSelectionPurpose = .containUsers
                                    }) {
                                        SwiftUI.Image(systemName: "person.crop.circle.badge.plus")
                                            .resizable()
                                            .scaledToFit()
                                            .primaryIcon()
                                            .frame(width: 28)
                                    }
                                    .padding(.leading, 16)
                                }
                            }
                            .padding(16)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                        
                        FilledCardView {
                            VStack(spacing: 16) {
                                Text("Posts that have the following flairs will be filtered out.")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Exclude flairs (e.g., flair1,flair2)",
                                                text: $customizePostFilterViewModel.excludeFlairs,
                                                showBackground: false,
                                                fieldType: .excludeFlairs,
                                                focusedField: $focusedField)
                                    .lineLimit(1...5)
                                    .id(FieldType.excludeFlairs)
                                
                                Text("Posts that do not have the following flairs will be filtered out.")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Contain flairs (e.g., flair1,flair2)",
                                                text: $customizePostFilterViewModel.containFlairs,
                                                showBackground: false,
                                                fieldType: .containFlairs,
                                                focusedField: $focusedField)
                                    .lineLimit(1...5)
                                    .id(FieldType.containFlairs)
                            }
                            .padding(16)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                        
                        FilledCardView {
                            VStack(spacing: 16) {
                                Text("Link posts that have the following urls will be filtered out.")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Exclude domains",
                                                text: $customizePostFilterViewModel.excludeDomains,
                                                showBackground: false,
                                                fieldType: .excludeDomains,
                                                focusedField: $focusedField)
                                    .lineLimit(1...5)
                                    .id(FieldType.excludeDomains)
                                
                                Text("Link posts that do not have the following urls will be filtered out.")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Contain domains",
                                                text: $customizePostFilterViewModel.containDomains,
                                                showBackground: false,
                                                fieldType: .containDomains,
                                                focusedField: $focusedField)
                                    .lineLimit(1...5)
                                    .id(FieldType.containDomains)
                            }
                            .padding(16)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                        
                        FilledCardView {
                            VStack(spacing: 16) {
                                Text("Posts that have a score lower than the following value will be filtered out (-1 means no restriction).")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Min vote (-1: no restriction)",
                                                text: $customizePostFilterViewModel.minVoteString,
                                                singleLine: true,
                                                showBackground: false,
                                                fieldType: .minVotes,
                                                focusedField: $focusedField)
                                .submitLabel(.done)
                                .id(FieldType.minVotes)
                                .onReceive(Just(customizePostFilterViewModel.minVoteString)) { newValue in
                                    var sanitized = ""
                                    if newValue.hasPrefix("-") {
                                        sanitized = "-"
                                    }
                                    
                                    sanitized += newValue
                                        .dropFirst(sanitized == "-" ? 1 : 0)
                                        .filter { $0.isNumber }
                                    
                                    if sanitized != newValue {
                                        customizePostFilterViewModel.minVoteString = sanitized
                                    }
                                    
                                    let newMinVote = Int(sanitized) ?? -1
                                    if customizePostFilterViewModel.minVote != newMinVote {
                                        customizePostFilterViewModel.minVote = newMinVote
                                    }
                                }
                                    
                                
                                Text("Posts that have a score higher than the following value will be filtered out (-1 means no restriction).")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Max vote (-1: no restriction)",
                                                text: $customizePostFilterViewModel.maxVoteString,
                                                singleLine: true,
                                                showBackground: false,
                                                fieldType: .maxVotes,
                                                focusedField: $focusedField)
                                .submitLabel(.done)
                                .id(FieldType.maxVotes)
                                .onReceive(Just(customizePostFilterViewModel.maxVoteString)) { newValue in
                                    var sanitized = ""
                                    if newValue.hasPrefix("-") {
                                        sanitized = "-"
                                    }
                                    
                                    sanitized += newValue
                                        .dropFirst(sanitized == "-" ? 1 : 0)
                                        .filter { $0.isNumber }
                                    
                                    if sanitized != newValue {
                                        customizePostFilterViewModel.maxVoteString = sanitized
                                    }
                                    
                                    let newMaxVote = Int(sanitized) ?? -1
                                    if customizePostFilterViewModel.maxVote != newMaxVote {
                                        customizePostFilterViewModel.maxVote = newMaxVote
                                    }
                                }
                                    
                            }
                            .padding(16)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                        
                        FilledCardView {
                            VStack(spacing: 16) {
                                Text("Posts will be filtered out if the number of their comments is less than the following value. (-1 means no restriction).")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Min comments (-1: no restriction)",
                                                text: $customizePostFilterViewModel.minCommentsString,
                                                singleLine: true,
                                                showBackground: false,
                                                fieldType: .minComments,
                                                focusedField: $focusedField)
                                .submitLabel(.done)
                                .id(FieldType.minComments)
                                .onReceive(Just(customizePostFilterViewModel.minCommentsString)) { newValue in
                                    var sanitized = ""
                                    if newValue.hasPrefix("-") {
                                        sanitized = "-"
                                    }
                                    
                                    sanitized += newValue
                                        .dropFirst(sanitized == "-" ? 1 : 0)
                                        .filter { $0.isNumber }
                                    
                                    if sanitized != newValue {
                                        customizePostFilterViewModel.minCommentsString = sanitized
                                    }
                                    
                                    let newMinComments = Int(sanitized) ?? -1
                                    if customizePostFilterViewModel.minComments != newMinComments {
                                        customizePostFilterViewModel.minComments = newMinComments
                                    }
                                }
                                    
                                
                                Text("Posts will be filtered out if the number of their comments is larger than the following value. (-1 means no restriction).")
                                    .primaryText()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                CustomTextField("Max comments (-1: no restriction)",
                                                text: $customizePostFilterViewModel.maxCommentsString,
                                                singleLine: true,
                                                showBackground: false,
                                                fieldType: .maxComments,
                                                focusedField: $focusedField)
                                .submitLabel(.done)
                                .id(FieldType.maxComments)
                                .onReceive(Just(customizePostFilterViewModel.maxCommentsString)) { newValue in
                                    var sanitized = ""
                                    if newValue.hasPrefix("-") {
                                        sanitized = "-"
                                    }
                                    
                                    sanitized += newValue
                                        .dropFirst(sanitized == "-" ? 1 : 0)
                                        .filter { $0.isNumber }
                                    
                                    if sanitized != newValue {
                                        customizePostFilterViewModel.maxCommentsString = sanitized
                                    }
                                    
                                    let newMaxComments = Int(sanitized) ?? -1
                                    if customizePostFilterViewModel.maxComments != newMaxComments {
                                        customizePostFilterViewModel.maxComments = newMaxComments
                                    }
                                }
                                    
                            }
                            .padding(16)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 16)
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                    }
                    .themedList()
                    .onChange(of: focusedField) { oldField, newField in
                        guard let field = newField else { return }
                        DispatchQueue.main.async {
                            withAnimation {
                                proxy.scrollTo(field, anchor: .center)
                            }
                        }
                    }
                }
                
                KeyboardToolbar {
                    focusedField = nil
                }
            }
        }
        .themedNavigationBar()
        .applyIf(!showInSheet) {
            $0.toolbar {
                if let onApplyPostFilter = onApplyPostFilter {
                    Button("", systemImage: "checkmark.circle") {
                        onApplyPostFilter(customizePostFilterViewModel.getPostFilter())
                    }
                }
                
                Button("", systemImage: "tray.and.arrow.down.fill") {
                    customizePostFilterViewModel.savePostFilter()
                }
            }
        }
        .applyIf(showInSheet) {
            $0.interactiveDismissDisabled(true)
        }
        .onChange(of: customizePostFilterViewModel.savedPostFilterFlag) {
            if let onApplyPostFilter {
                onApplyPostFilter(customizePostFilterViewModel.getPostFilter())
            } else {
                guard isInAdaptiveLayout, let adaptiveNavigationSplitViewNavigationState else {
                    dismiss()
                    return
                }
                adaptiveNavigationSplitViewNavigationState.goBack()
            }
        }
        .showErrorUsingSnackbar(customizePostFilterViewModel.$error)
        .sheet(item: $subredditSelectionPurpose) { item in
            NavigationStack {
                SubredditAndUserMultiSelectionSheet(subscriptionSelectionMode: .subredditMultiSelection(selectedSubreddits: nil, onConfirmSelection: { things in
                    if item == .excludeSubreddits {
                        addSubredditsToExcludeSubreddits(things)
                    } else if item == .containSubreddits {
                        addSubredditsToContainSubreddits(things)
                    }
                }))
            }
        }
        .sheet(item: $userSelectionPurpose) { item in
            NavigationStack {
                SubredditAndUserMultiSelectionSheet(subscriptionSelectionMode: .userMultiSelection(selectedUsers: nil, onConfirmSelection: { things in
                    if item == .excludeUsers {
                        addUsersToExcludeUsers(things)
                    } else if item == .containUsers {
                        addUsersToContainUsers(things)
                    }
                }))
            }
        }
    }
    
    private func addSubredditsToExcludeSubreddits(_ things: [Thing]) {
        for thing in things {
            switch thing {
            case .subscribedSubreddit(let subscribedSubredditData):
                addSubredditToExcludeSubreddits(subscribedSubredditData.name)
            case .subreddit(let subredditData):
                addSubredditToExcludeSubreddits(subredditData.name)
            default:
                break
            }
        }
    }
    
    private func addSubredditToExcludeSubreddits(_ subreddit: String) {
        if customizePostFilterViewModel.excludeSubreddits.isEmpty {
            customizePostFilterViewModel.excludeSubreddits = subreddit
        } else if customizePostFilterViewModel.excludeSubreddits.last != "," {
            customizePostFilterViewModel.excludeSubreddits += ",\(subreddit)"
        } else {
            customizePostFilterViewModel.excludeSubreddits += subreddit
        }
    }
    
    private func addSubredditsToContainSubreddits(_ things: [Thing]) {
        for thing in things {
            switch thing {
            case .subscribedSubreddit(let subscribedSubredditData):
                addSubredditsToContainSubreddit(subscribedSubredditData.name)
            case .subreddit(let subredditData):
                addSubredditsToContainSubreddit(subredditData.name)
            default:
                break
            }
        }
    }
    
    private func addSubredditsToContainSubreddit(_ subreddit: String) {
        if customizePostFilterViewModel.containSubreddits.isEmpty {
            customizePostFilterViewModel.containSubreddits = subreddit
        } else if customizePostFilterViewModel.containSubreddits.last != "," {
            customizePostFilterViewModel.containSubreddits += ",\(subreddit)"
        } else {
            customizePostFilterViewModel.containSubreddits += subreddit
        }
    }
    
    private func addUsersToExcludeUsers(_ things: [Thing]) {
        for thing in things {
            switch thing {
            case .subscribedUser(let subscribedUserData):
                addUserToExcludeUsers(subscribedUserData.name)
            case .user(let userData):
                addUserToExcludeUsers(userData.name)
            default:
                break
            }
        }
    }
    
    private func addUserToExcludeUsers(_ username: String) {
        if customizePostFilterViewModel.excludeUsers.isEmpty {
            customizePostFilterViewModel.excludeUsers = username
        } else if customizePostFilterViewModel.excludeUsers.last != "," {
            customizePostFilterViewModel.excludeUsers += ",\(username)"
        } else {
            customizePostFilterViewModel.excludeUsers += username
        }
    }
    
    private func addUsersToContainUsers(_ things: [Thing]) {
        for thing in things {
            switch thing {
            case .subscribedUser(let subscribedUserData):
                addUsersToContainUser(subscribedUserData.name)
            case .user(let userData):
                addUsersToContainUser(userData.name)
            default:
                break
            }
        }
    }
    
    private func addUsersToContainUser(_ username: String) {
        if customizePostFilterViewModel.containUsers.isEmpty {
            customizePostFilterViewModel.containUsers = username
        } else if customizePostFilterViewModel.containUsers.last != "," {
            customizePostFilterViewModel.containUsers += ",\(username)"
        } else {
            customizePostFilterViewModel.containUsers += username
        }
    }
    
    private enum FieldType: Hashable {
        case postFilterName, excludeKeywords, containKeywords, titleExcludeRegex, titleContainRegex, excludeSubreddits, containSubreddits, excludeUsers, containUsers,
             excludeFlairs, containFlairs, excludeDomains, containDomains, minVotes, maxVotes, minComments, maxComments
    }
    
    private enum SubredditSelectionSheetPurpose: Identifiable {
        var id: Self {
            self
        }
        
        case excludeSubreddits, containSubreddits
    }
    
    private enum UserSelectionSheetPurpose: Identifiable {
        var id: Self {
            self
        }
        
        case excludeUsers, containUsers
    }
}
