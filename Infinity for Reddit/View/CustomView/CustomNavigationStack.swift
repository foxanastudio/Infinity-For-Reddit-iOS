//
//  CustomNavigationStack.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2025-05-29.
//

import SwiftUI

struct CustomNavigationStack<Content: View>: View {
    @EnvironmentObject private var accountViewModel: AccountViewModel
    
    @ObservedObject private var navigationManager: NavigationManager
    
    @StateObject var commentSubmissionShareableViewModel: CommentSubmissionShareableViewModel = CommentSubmissionShareableViewModel()
    @StateObject var postEditingShareableViewModel: PostEditingShareableViewModel = PostEditingShareableViewModel()
    @StateObject var modMailShareableViewModel = ModMailShareableViewModel()
    
    @AppStorage(GesturesButtonsUserDefaultsUtils.hideNavigationBarOnScrollDownKey, store: .gesturesButtons) private var hideNavigationBarOnScrollDown: Bool = false
    
    let content: () -> Content
    
    init(navigationManager: NavigationManager, @ViewBuilder content: @escaping () -> Content) {
        self.navigationManager = navigationManager
        self.content = content
    }
    
    var body: some View {
        NavigationStack(path: $navigationManager.path) {
            content()
                .navigationDestination(for: AppNavigation.self) { destination in
                    switch destination {
                    case .frontPage:
                        PostListingAdaptiveView(
                            postListingMetadata: homeTabPostListingMetadata
                        )
                        .setUpHomeTabViewChildNavigationBar(
                            setUpNavigationBarMenu: false,
                            onLogin: {
                                accountViewModel.startLogin()
                            }
                        )
                        .addTitleToInlineNavigationBar("Home")
                        .environmentObject(navigationManager)
                        .environmentObject(commentSubmissionShareableViewModel)
                        .environmentObject(postEditingShareableViewModel)
                        .navigationBarBackButtonHidden(true)
                    case .postDetails(let postDetailsInput, let videoPlaybackTime, let isInAdaptiveLayout):
                        PostDetailsView(
                            postDetailsInput: postDetailsInput,
                            videoPlaybackTime: videoPlaybackTime,
                            isInAdaptiveLayout: isInAdaptiveLayout,
                            isPresented: true
                        )
                        .environmentObject(navigationManager)
                        .environmentObject(commentSubmissionShareableViewModel)
                        .environmentObject(postEditingShareableViewModel)
                    case .postDetailsWithId(let postId, let commentId, let isContinueThread, let isInAdaptiveLayout):
                        PostDetailsView(
                            postDetailsInput: PostDetailsInput.postAndCommentId(postId: postId, commentId: commentId),
                            isContinueThread: isContinueThread,
                            isInAdaptiveLayout: isInAdaptiveLayout,
                            isPresented: true
                        )
                        .environmentObject(navigationManager)
                        .environmentObject(commentSubmissionShareableViewModel)
                        .environmentObject(postEditingShareableViewModel)
                    case .subredditDetails(let subredditName):
                        SubredditDetailsView(subredditName: subredditName)
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .userDetails(let username):
                        UserDetailsView(username: username)
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .search(let searchInSubreddit):
                        SearchView(searchInSubreddit: searchInSubreddit)
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .searchResults(let query, let searchInSubredditOrUserName, let searchInMultiReddit, let searchInThingType, let searchResultTab):
                        SearchResultsView(
                            query: query,
                            searchInSubredditOrUserName: searchInSubredditOrUserName,
                            searchInMultiReddit: searchInMultiReddit,
                            searchInThingType: searchInThingType,
                            searchResultTab: searchResultTab
                        )
                        .environmentObject(navigationManager)
                        .environmentObject(commentSubmissionShareableViewModel)
                        .environmentObject(postEditingShareableViewModel)
                    case .customFeed(let customFeed):
                        CustomFeedDetailsView(customFeed: customFeed)
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .inboxConversation(let inbox):
                        InboxConversationView(inbox: inbox, isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .modMailConversation(let conversation):
                        ModMailConversationView(conversation: conversation)
                            .environmentObject(navigationManager)
                            .environmentObject(modMailShareableViewModel)
                    case .createModMailConversation:
                        CreateModMailConversationView()
                            .environmentObject(navigationManager)
                            .environmentObject(modMailShareableViewModel)
                    case .submitComment(let commentParent):
                        SubmitCommentView(parent: commentParent)
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                    case .editComment(let commentToBeEdited):
                        EditCommentView(commentToBeEdited: commentToBeEdited)
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                    case .submitTextPost:
                        SubmitTextPostView()
                            .environmentObject(navigationManager)
                    case .submitLinkPost:
                        SubmitLinkPostView()
                            .environmentObject(navigationManager)
                    case .submitVideoPost:
                        SubmitVideoPostView()
                            .environmentObject(navigationManager)
                    case .submitImagePost:
                        SubmitImagePostView()
                            .environmentObject(navigationManager)
                    case .submitGalleryPost:
                        SubmitGalleryPostView()
                            .environmentObject(navigationManager)
                    case .submitPollPost:
                        SubmitPollPostView()
                            .environmentObject(navigationManager)
                    case .filterPosts(let postListingMetadata):
                        CustomizePostFilterView(
                            PostFilter(),
                            isInAdaptiveLayout: false
                        ) { postFilter in
                            navigationManager.replaceCurrentScreen(AppNavigation.filteredPosts(
                                postListingMetadata: postListingMetadata,
                                postFilter: postFilter
                            ))
                        }
                        .environmentObject(navigationManager)
                    case .filterHistoryPosts(let historyPostListingMetadata):
                        CustomizePostFilterView(
                            PostFilter(),
                            isInAdaptiveLayout: false
                        ) { postFilter in
                            navigationManager.replaceCurrentScreen(AppNavigation.filteredHistoryPosts(
                                historyPostListingMetadata: historyPostListingMetadata,
                                postFilter: postFilter
                            ))
                        }
                        .environmentObject(navigationManager)
                    case .filteredPosts(let postListingMetadata, let postFilter):
                        FilteredPostsView(
                            postListingMetadata: postListingMetadata,
                            postFilter: postFilter
                        )
                        .environmentObject(navigationManager)
                        .environmentObject(commentSubmissionShareableViewModel)
                        .environmentObject(postEditingShareableViewModel)
                    case .filteredHistoryPosts(let historyPostListingMetadata, let postFilter):
                        FilteredHistoryPostsView(
                            historyPostListingMetadata: historyPostListingMetadata,
                            postFilter: postFilter
                        )
                        .environmentObject(navigationManager)
                        .environmentObject(commentSubmissionShareableViewModel)
                        .environmentObject(postEditingShareableViewModel)
                    case .editPost(let post):
                        EditPostView(postToBeEdited: post)
                            .environmentObject(navigationManager)
                            .environmentObject(postEditingShareableViewModel)
                    case .crosspost(let postToBeCrossposted):
                        CrosspostView(postToBeCrossposted: postToBeCrossposted)
                            .environmentObject(navigationManager)
                    case .sendChatMessage(let recipient):
                        SendChatMessageView(recipient: recipient)
                            .environmentObject(navigationManager)
                    case .createCustomFeed:
                        CreateOrEditCustomFeedView()
                            .environmentObject(navigationManager)
                    case .editCustomFeed(let customFeedToEdit):
                        CreateOrEditCustomFeedView(customFeedToEdit: customFeedToEdit)
                            .environmentObject(navigationManager)
                    case .copyCustomFeed(let path):
                        CopyCustomFeedView(path: path)
                            .environmentObject(navigationManager)
                    case .report(let subredditName, let thingFullname):
                        ReportView(subredditName: subredditName, thingFullname: thingFullname)
                            .environmentObject(navigationManager)
                    case .wiki(let subredditName, let wikiPath):
                        WikiView(subredditName: subredditName, wikiPath: wikiPath)
                            .environmentObject(navigationManager)
                    case .appStoreEvent:
                        AppStoreEventView()
                            .environmentObject(navigationManager)
                    case .setReminder(let post, let comment):
                        SetReminderView(post: post, comment: comment)
                            .environmentObject(navigationManager)
                    }
                }
                .navigationDestination(for: MoreViewNavigation.self) { destination in
                    switch destination {
                    case .popular:
                        PopularOrAllView(subredditName: "popular")
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .all:
                        PopularOrAllView(subredditName: "all")
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .history:
                        HistoryView()
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .upvoted:
                        UpvotedView()
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .downvoted:
                        DownvotedView()
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .hidden:
                        HiddenView()
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .saved:
                        SavedView()
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .settings:
                        SettingsAdaptiveView()
                            .environmentObject(navigationManager)
                    case .test:
                        TestView()
                            .environmentObject(navigationManager)
                            .environmentObject(commentSubmissionShareableViewModel)
                            .environmentObject(postEditingShareableViewModel)
                    case .modmail:
                        ModMailView()
                            .environmentObject(navigationManager)
                            .environmentObject(modMailShareableViewModel)
                    case .reminders:
                        ReminderListingView()
                            .environmentObject(navigationManager)
                    }
                }
                .navigationDestination(for: SettingsViewNavigation.self) { destination in
                    switch destination {
                    case .notification:
                        NotificationSettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .interface:
                        InterfaceSettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .theme:
                        CustomThemeSettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .video:
                        VideoSettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .gesturesAndButtons:
                        GestureButtonsSettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .security:
                        SecuritySettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .dataSavingMode:
                        DataSavingModeSettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .proxy:
                        ProxySettingsView(isInAdaptiveLayout: false)
                    case .postHistory:
                        PostHistorySettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .contentSensitivityFilter:
                        ContentSensitivityFilterSettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .postFilter(let postToBeAdded, let subredditToBeAdded, let userToBeAdded):
                        PostFilterSettingsView(
                            postToBeAdded: postToBeAdded,
                            subredditToBeAdded: subredditToBeAdded,
                            userToBeAdded: userToBeAdded,
                            isInAdaptiveLayout: false
                        )
                        .environmentObject(navigationManager)
                    case .commentFilter(let commentToBeAdded):
                        CommentFilterSettingsView(
                            commentToBeAdded: commentToBeAdded,
                            isInAdaptiveLayout: false
                        )
                        .environmentObject(navigationManager)
                    case .sortType:
                        SortTypeSettingsView(isInAdaptiveLayout: false)
                    case .miscellaneous:
                        MiscellaneousSettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .advanced:
                        AdvancedSettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .manageSubscription:
                        ManageSubscriptionSettingsView()
                            .environmentObject(navigationManager)
                    case .about:
                        AboutSettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    }
                }
                .navigationDestination(for: CustomThemeSettingsViewNavigation.self) { destination in
                    switch destination {
                    case .customizeCustomTheme(let customThemeId, let predefindCustomThemeName, let importedCustomTheme):
                        CustomizeCustomThemeView(
                            customThemeId: customThemeId,
                            predefindCustomThemeName: predefindCustomThemeName,
                            importedCustomTheme: importedCustomTheme,
                            isInAdaptiveLayout: false
                        )
                        .environmentObject(navigationManager)
                    case .customThemeListing:
                        CustomThemeListingView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    }
                }
                .navigationDestination(for: InterfaceSettingsViewNavigation.self) { destination in
                    switch destination {
                    case .font:
                        InterfaceFontSettingsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .timeFormat:
                        InterfaceTimeFormatSettingsView(isInAdaptiveLayout: false)
                    case .post:
                        InterfacePostSettingsView(isInAdaptiveLayout: false)
                    case .postDetails:
                        InterfacePostDetailsSettingsView(isInAdaptiveLayout: false)
                    case .comment:
                        InterfaceCommentSettingsView(isInAdaptiveLayout: false)
                    }
                }
                .navigationDestination(for: AboutSettingsViewNavigation.self) { destination in
                    switch destination {
                    case .acknowledgement:
                        AcknowledgementView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    case .credits:
                        CreditsView(isInAdaptiveLayout: false)
                            .environmentObject(navigationManager)
                    }
                }
                .navigationDestination(for: FontSettingsViewNavigation.self) { destination in
                    switch destination {
                    case .fontPreview:
                        InterfaceFontFontPreviewSettingsView(isInAdaptiveLayout: false)
                    }
                }
                .navigationDestination(for: PostFilterSettingsViewNavigation.self) { destination in
                    switch destination {
                    case .createOrEditPostFilter(let postFilter, let postToBeAdded, let subredditToBeAdded, let userToBeAdded, let selectedFieldsToAddToPostFilter):
                        CustomizePostFilterView(
                            postFilter,
                            postToBeAdded: postToBeAdded,
                            subredditToBeAdded: subredditToBeAdded,
                            userToBeAdded: userToBeAdded,
                            selectedFieldsToAddToPostFilter: selectedFieldsToAddToPostFilter,
                            isInAdaptiveLayout: false
                        )
                        .environmentObject(navigationManager)
                    case .postFilterUsageListing(let postFilterId):
                        PostFilterUsageListingView(
                            postFilterId: postFilterId,
                            isInAdaptiveLayout: false
                        )
                        .environmentObject(navigationManager)
                    }
                }
                .navigationDestination(for: CommentFilterSettingsViewNavigation.self) { destination in
                    switch destination {
                    case .createOrEditCommentFilter(let commentFilter, let commentToBeAdded, let selectedFieldsToAddToCommentFilter):
                        CustomizeCommentFilterView(
                            commentFilter,
                            commentToBeAdded: commentToBeAdded,
                            selectedFieldsToAddToCommentFilter: selectedFieldsToAddToCommentFilter,
                            isInAdaptiveLayout: false
                        )
                        .environmentObject(navigationManager)
                    case .commentFilterUsageListing(let commentFilterId):
                        CommentFilterUsageListingView(
                            commentFilterId: commentFilterId,
                            isInAdaptiveLayout: false
                        )
                        .environmentObject(navigationManager)
                    }
                }
                .environmentObject(navigationManager)
        }
        .themedNavigationBarButton()
        .onChange(of: navigationManager.path) { _, newValue in
            let newCount = newValue.count
            if navigationManager.viewShouldHideNavigationBarOnScroll.count > newCount {
                navigationManager.viewShouldHideNavigationBarOnScroll = Array(navigationManager.viewShouldHideNavigationBarOnScroll.prefix(newCount))
            }
        }
        .introspect(.navigationStack, on: .iOS(.v16, .v17, .v18, .v26, .v27)) {
            // UINavigationController
            $0.hidesBarsOnSwipe = hideNavigationBarOnScrollDown && navigationManager.hideNavigationBarOnScrollDown
        }
    }
    
    var homeTabPostListingMetadata: PostListingMetadata {
        let nameOfHomeTabPostFeed = InterfaceUserDefaultsUtils.getNameOfHomeTabPostFeed(account: accountViewModel.account)
        switch InterfaceUserDefaultsUtils.getHomeTabPostFeedType(account: accountViewModel.account) {
        case HomeTabPostFeedType.subreddit.rawValue:
            return PostListingMetadata(
                postListingType:.subreddit(subredditName: nameOfHomeTabPostFeed),
                pathComponents: ["subreddit": "\(nameOfHomeTabPostFeed)"],
                queries: nil,
                params: nil
            )
        case HomeTabPostFeedType.user.rawValue:
            return PostListingMetadata(
                postListingType:.user(username: nameOfHomeTabPostFeed, userWhere: .submitted),
                pathComponents: ["username": "\(nameOfHomeTabPostFeed)"],
                queries: nil,
                params: nil
            )
        case HomeTabPostFeedType.customFeed.rawValue:
            if accountViewModel.account.isAnonymous() {
                return PostListingMetadata(
                    postListingType: .anonymousCustomFeed(
                        myCustomFeed: MyCustomFeed(
                            path: nameOfHomeTabPostFeed,
                            displayName: nameOfHomeTabPostFeed,
                            name: nameOfHomeTabPostFeed,
                            owner: Account.ANONYMOUS_ACCOUNT.username,
                            nSubscribers: 0,
                            createdUTC: 0,
                            over18: true,
                            isSubscriber: true,
                            isFavorite: false
                        ),
                        concatenatedSubscriptions: nil
                    ),
                    pathComponents: ["multipath": nameOfHomeTabPostFeed],
                    queries: nil,
                    params: nil
                )
            } else {
                return PostListingMetadata(
                    postListingType: .customFeed(path: nameOfHomeTabPostFeed),
                    pathComponents: ["multipath": nameOfHomeTabPostFeed],
                    queries: nil,
                    params: nil
                )
            }
        default:
            return PostListingMetadata(
                // Anonymous subscriptions will be fetched later in PostListingViewModel
                postListingType: accountViewModel.account.isAnonymous() ? .anonymousFrontPage(concatenatedSubscriptions: nil) : .frontPage,
                queries: nil,
                params: nil
            )
        }
    }
    
    //    var homeTabNavigationBarTitle: String {
    //        let nameOfHomeTabPostFeed = InterfaceUserDefaultsUtils.nameOfHomeTabPostFeed
    //        switch InterfaceUserDefaultsUtils.homeTabPostFeedType {
    //        case HomeTabPostFeedType.subreddit.rawValue:
    //            if !nameOfHomeTabPostFeed.isEmpty {
    //                if nameOfHomeTabPostFeed == "popular" || nameOfHomeTabPostFeed == "all" {
    //                    return nameOfHomeTabPostFeed.capitalizedFirst
    //                }
    //
    //                return "r/\(nameOfHomeTabPostFeed)"
    //            }
    //            return HomeTabPostFeedType.frontPage.description
    //        case HomeTabPostFeedType.user.rawValue:
    //            if !nameOfHomeTabPostFeed.isEmpty {
    //                return "u/\(nameOfHomeTabPostFeed)"
    //            }
    //            return HomeTabPostFeedType.frontPage.description
    //        case HomeTabPostFeedType.customFeed.rawValue:
    //            if !nameOfHomeTabPostFeed.isEmpty {
    //                return "Custom feed: \(nameOfHomeTabPostFeed)"
    //            }
    //            return HomeTabPostFeedType.frontPage.description
    //        default:
    //            return HomeTabPostFeedType.frontPage.description
    //        }
    //    }
}
