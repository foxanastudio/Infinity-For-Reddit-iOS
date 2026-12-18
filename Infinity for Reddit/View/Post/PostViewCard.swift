//
//  PostViewCard.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2024-12-08.
//

import SwiftUI
import SDWebImageSwiftUI
import Flow

struct PostViewCard: View {
    @EnvironmentObject private var accountViewModel: AccountViewModel
    @EnvironmentObject private var themeViewModel: CustomThemeViewModel
    @EnvironmentObject private var snackbarManager: SnackbarManager
    
    @StateObject private var videoPlayerViewModel: VideoPlayerViewModel
    
    //@ObservedObject var postViewModel: PostViewModel
    @ObservedObject private var post: Post
    
    @State private var voteTask: Task<Void, Never>?
    @State private var saveTask: Task<Void, Never>?
    
    @AppStorage(InterfacePostUserDefaultsUtils.hidePostTypeKey, store: .interfacePost) private var hidePostType: Bool = false
    @AppStorage(InterfacePostUserDefaultsUtils.hidePostFlairKey, store: .interfacePost) private var hidePostFlair: Bool = false
    @AppStorage(InterfacePostUserDefaultsUtils.hideSubredditAndUserPrefixKey, store: .interfacePost) private var hideSubredditAndUserPrefix: Bool = false
    @AppStorage(InterfacePostUserDefaultsUtils.hideNVotesKey, store: .interfacePost) private var hideNVotes: Bool = false
    @AppStorage(InterfacePostUserDefaultsUtils.hideNCommentsKey, store: .interfacePost) private var hideNComments: Bool = false
    @AppStorage(InterfacePostUserDefaultsUtils.hideTextPostContentKey, store: .interfacePost) private var hideTextPostContent: Bool = false
    @AppStorage(InterfacePostUserDefaultsUtils.limitMediaHeightKey, store: .interfacePost) private var limitMediaHeight: Bool = false
    @AppStorage(InterfaceUserDefaultsUtils.voteButtonsOnTheRightKey, store: .interface) private var voteButtonsOnTheRight: Bool = false

    let iconType: IconType
    let isParentVisible: Bool
    let postFeedScrollIdle: Bool
    let postFeedGeometry: GeometryProxy
    let onPostTap: (Double) -> Void
    let onIconTap: () -> Void
    let onSubredditTap: () -> Void
    let onUserTap: () -> Void
    let onUpvote: () async -> Void
    let onDownvote: () async -> Void
    let onCommentsTap: () -> Void
    let onToggleSave: () async -> Void
    let onPostTypeClicked: () -> Void
    let onSensitiveClicked: () -> Void
    let onOpenLink: (URL) -> Void
    let onShare: () -> Void
    let onReadPost: () async -> Void
    let onLongPressPost: () -> Void
    let onSelectPost: ((Post) -> Void)?

    private let iconSize: CGFloat = 24

    init(
        //postViewModel: PostViewModel,
        post: Post,
        iconType: IconType,
        isParentVisible: Bool,
        postFeedScrollIdle: Bool,
        postFeedGeometry: GeometryProxy,
        onPostTap: @escaping (Double) -> Void,
        onIconTap: @escaping () -> Void,
        onSubredditTap: @escaping () -> Void,
        onUserTap: @escaping () -> Void,
        onUpvote: @escaping () async -> Void,
        onDownvote: @escaping () async -> Void,
        onCommentsTap: @escaping () -> Void,
        onToggleSave: @escaping () async -> Void,
        onPostTypeClicked: @escaping () -> Void,
        onSensitiveClicked: @escaping () -> Void,
        onOpenLink: @escaping (URL) -> Void,
        onShare: @escaping () -> Void,
        onReadPost: @escaping () async -> Void,
        onLongPressPost: @escaping () -> Void,
        onSelectPost: ((Post) -> Void)? = nil
    ) {
        //self.postViewModel = postViewModel
        self.post = post
        self.iconType = iconType
        self.isParentVisible = isParentVisible
        self.postFeedScrollIdle = postFeedScrollIdle
        self.postFeedGeometry = postFeedGeometry
        self.onPostTap = onPostTap
        self.onIconTap = onIconTap
        self.onSubredditTap = onSubredditTap
        self.onUserTap = onUserTap
        self.onUpvote = onUpvote
        self.onDownvote = onDownvote
        self.onCommentsTap = onCommentsTap
        self.onToggleSave = onToggleSave
        self.onPostTypeClicked = onPostTypeClicked
        self.onSensitiveClicked = onSensitiveClicked
        self.onOpenLink = onOpenLink
        self.onShare = onShare
        self.onReadPost = onReadPost
        self.onLongPressPost = onLongPressPost
        self.onSelectPost = onSelectPost
        self._videoPlayerViewModel = StateObject(wrappedValue: VideoPlayerViewModel(canPlay: postFeedScrollIdle))
    }

    var body: some View {
        TouchRipple(
            backgroundShape: RoundedRectangle(cornerRadius: 20),
            action: {
                if let onSelectPost {
                    onSelectPost(post)
                } else {
                    onPostTap(videoPlayerViewModel.currentTime)
                }
            },
            onLongPress: {
                onLongPressPost()
            }
        ) {
            VStack(alignment: .leading, spacing: 0) {
                Spacer()
                    .frame(height: 16)
                
                HStack {
                    CustomWebImage(
                        iconUrl,
                        width: iconSize,
                        height: iconSize,
                        circleClipped: true,
                        handleImageTapGesture: false,
                        fallbackView: {
                            InitialLetterAvatarImageFallbackView(name: iconFallbackText, size: iconSize)
                        }
                    )
                    .frame(width: iconSize, height: iconSize)
                    .onTapGesture {
                        onIconTap()
                    }
                    
                    VStack(alignment: .leading) {
                        Text(hideSubredditAndUserPrefix ? post.subreddit : post.subredditNamePrefixed)
                            .subreddit()
                            .onTapGesture {
                                onSubredditTap()
                            }
                        
                        Text(hideSubredditAndUserPrefix ? post.author : "u/\(post.author ?? "")")
                            .usernameOnPost(post: post)
                            .onTapGesture {
                                onUserTap()
                            }
                    }
                    .padding(.leading, 4)
                    
                    Spacer()
                    
                    TimeText(timeUTCInSeconds: post.createdUtc)
                        .secondaryText()
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                .contentShape(Rectangle())
                
                Text(post.title)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                    .postTitle(isRead: post.isRead)
                    .contentShape(Rectangle())
                
                if hidePostType && !post.spoiler
                    && !post.over18 && hidePostFlair
                    && !post.archived && !post.locked
                    && post.crosspostParent == nil && post.postType != .link {
                    // Not showing post metadata
                    EmptyView()
                } else {
                    HFlow(alignment: .center) {
                        if !hidePostType {
                            PostTypeTag(post: post)
                                .onTapGesture {
                                    onPostTypeClicked()
                                }
                        }
                        
                        if post.spoiler {
                            SpoilerTag()
                        }
                        
                        if post.over18 {
                            SensitiveTag()
                                .onTapGesture {
                                    onSensitiveClicked()
                                }
                        }
                        
                        if !hidePostFlair {
                            FlairView(flairRichtext: post.linkFlairRichtext,
                                      flairText: post.linkFlairText)
                        }
                        
                        if post.archived {
                            ArchivedTag()
                        }
                        
                        if post.locked {
                            LockedTag()
                        }
                        
                        if post.crosspostParent != nil {
                            CrosspostTag(parentPost: nil)
                        }
                        
                        switch post.postType {
                        case .link:
                            if let url = URL(string: post.url), let domain = url.host {
                                Text(domain)
                                    .secondaryText()
                            }
                        default:
                            EmptyView()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                
                Group {
                    switch post.postType {
                    case .noPreviewLink:
                        if let url = URL(string: post.url), let domain = url.host {
                            NoPreviewLinkView(domain: domain) {
                                onOpenLink(url)
                                Task {
                                    await onReadPost()
                                }
                            }
                        } else if let crosspost = post.crosspostParent, let url = URL(string: crosspost.url), let domain = url.host {
                            NoPreviewLinkView(domain: domain) {
                                onOpenLink(url)
                                Task {
                                    await onReadPost()
                                }
                            }
                        }
                    default:
                        EmptyView()
                    }
                }
                .contentShape(Rectangle())
                
                if let galleryData = post.galleryData,
                   !galleryData.items.isEmpty,
                   let mediaMetadata = post.mediaMetadata,
                   let preview = mediaMetadata[galleryData.items[0].mediaId] {
                    Spacer()
                        .frame(height: 10)
                    
                    // May not have a preview!!!!!!
                    GalleryCarousel(post: post) {
                        Task {
                            await onReadPost()
                        }
                    }
                    .applyIf(limitMediaHeight) {
                        $0.frame(height: 200)
                    }
                    .applyIf(!limitMediaHeight && preview.s?.aspectRatio != nil) {
                        $0.aspectRatio(preview.s!.aspectRatio, contentMode: .fit)
                    }
                    .contentShape(Rectangle())
                } else if !hideTextPostContent, case .text = post.postType, let selftextTruncated = post.selftextTruncated, !selftextTruncated.isEmpty {
                    Spacer()
                        .frame(height: 6)
                    
                    Text(selftextTruncated)
                        .postContent(isRead: post.isRead)
                        .padding(.horizontal, 16)
                        .contentShape(Rectangle())
                } else if case .redditVideo(let videoUrlString, _) = post.postType {
                    Spacer()
                        .frame(height: 10)
                    
                    PostVideoView(
                        post: post,
                        videoUrlString: videoUrlString,
                        isParentVisible: isParentVisible,
                        inPostListing: true,
                        postFeedScrollIdle: postFeedScrollIdle,
                        postFeedGeometry: postFeedGeometry,
                        videoPlayerViewModel: videoPlayerViewModel
                    ) {
                        Task {
                            await onReadPost()
                        }
                    }
                } else if case .video(let videoUrlString, _) = post.postType {
                    Spacer()
                        .frame(height: 10)
                    
                    PostVideoView(
                        post: post,
                        videoUrlString: videoUrlString,
                        isParentVisible: isParentVisible,
                        inPostListing: true,
                        postFeedScrollIdle: postFeedScrollIdle,
                        postFeedGeometry: postFeedGeometry,
                        videoPlayerViewModel: videoPlayerViewModel
                    ) {
                        Task {
                            await onReadPost()
                        }
                    }
                } else if post.postType.isMedia {
                    Spacer()
                        .frame(height: 10)
                    
                    PostPreviewView(post: post, inPostListing: true) {
                        Task {
                            await onReadPost()
                        }
                    }
                    .contentShape(Rectangle())
                }
                
                HStack(spacing: 0) {
                    HStack(spacing: 0) {
                        Button(action: {
                            if post.archived {
                                snackbarManager.showSnackbar(.info("This post has been archived. Vote unavailable."))
                            } else {
                                voteTask?.cancel()
                                voteTask = Task {
                                    await onUpvote()
                                }
                            }
                        }) {
                            SwiftUI.Image(systemName: post.likes == 1 ? "arrowshape.up.fill" : "arrowshape.up")
                                .postIconTemplateRendering()
                                .applyIf(post.archived) {
                                    $0.voteAndReplyUnavailbleIcon()
                                }
                                .applyIf(!post.archived) {
                                    $0.postUpvoteIcon(isUpvoted: post.likes == 1)
                                }
                        }
                        .buttonStyle(.borderless)
                        .padding(8)
                        .contentShape(Rectangle())
                        
                        VotesText(votes: accountViewModel.account.isAnonymous() ? post.score : post.score + post.likes, hideNVotes: hideNVotes)
                            .frame(width: 72, alignment: .center)
                            .postInfo()
                            .contentShape(Rectangle())
                            .onTapGesture {}
                        
                        Button(action: {
                            if post.archived {
                                snackbarManager.showSnackbar(.info("This post has been archived. Vote unavailable."))
                            } else {
                                voteTask?.cancel()
                                voteTask = Task {
                                    await onDownvote()
                                }
                            }
                        }) {
                            SwiftUI.Image(systemName: post.likes == -1 ? "arrowshape.down.fill" : "arrowshape.down")
                                .postIconTemplateRendering()
                                .applyIf(post.archived) {
                                    $0.voteAndReplyUnavailbleIcon()
                                }
                                .applyIf(!post.archived) {
                                    $0.postDownvoteIcon(isDownvoted: post.likes == -1)
                                }
                        }
                        .buttonStyle(.borderless)
                        .padding(8)
                        .contentShape(Rectangle())
                    }
                    .environment(\.layoutDirection, .leftToRight)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                    .onTapGesture {}
                    
                    HStack {
                        if !hideNComments {
                            HStack() {
                                SwiftUI.Image(systemName: "text.bubble")
                                    .postIconTemplateRendering()
                                    .postIcon()
                                
                                Text(String(post.numComments))
                                    .postInfo()
                            }
                        }
                        
                        Spacer()
                    }
                    .padding(.leading, voteButtonsOnTheRight ? 8 : 16)
                    .environment(\.layoutDirection, .leftToRight)
                    
                    Button(action: {
                        saveTask?.cancel()
                        saveTask = Task {
                            await onToggleSave()
                        }
                    }) {
                        SwiftUI.Image(systemName: post.saved ? "bookmark.fill" : "bookmark")
                            .postIconTemplateRendering()
                            .postIcon()
                    }
                    .buttonStyle(.borderless)
                    .padding(8)
                    .contentShape(Rectangle())
                    
                    Button(action: onShare) {
                        SwiftUI.Image(systemName: "square.and.arrow.up")
                            .postIconTemplateRendering()
                            .postIcon()
                    }
                    .buttonStyle(.borderless)
                    .padding(8)
                    .contentShape(Rectangle())
                }
                .environment(\.layoutDirection, voteButtonsOnTheRight ? .rightToLeft : .leftToRight)
                .padding(.horizontal, 8)
                .contentShape(Rectangle())
            }
        }
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: post.isRead ? themeViewModel.currentCustomTheme.readPostCardViewBackgroundColor : themeViewModel.currentCustomTheme.cardViewBackgroundColor))
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: -1)
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 4)
        }
        .padding(.vertical, 8)
    }
    
    var iconUrl: String? {
        switch iconType {
        case .subreddit:
            return post.subredditIconUrlString
        case .user:
            return post.userIconUrlString
        case .fromAPI:
            return post.resolvedSubredditIconUrlString
        }
    }
    
    var iconFallbackText: String {
        if iconType == .user {
            return post.author
        }
        
        return post.subreddit
    }
}

private struct NoPreviewLinkView: View {
    let domain: String
    let onTap: () -> Void
    
    var body: some View {
        Spacer()
            .frame(height: 10)
        
        Text(domain)
            .noPreviewPostTypeIndicatorBackground()
            .noPreviewPostTypeIndicator()
            .customFont()
            .onTapGesture {
                onTap()
            }
    }
}
