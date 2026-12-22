//
//  PostListingAdaptiveView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-18.
//

import SwiftUI
import Swinject
import GRDB
import Alamofire

struct PostListingAdaptiveView: View {
    @State private var selectedPost: Post?
    @State private var videoPlaybackTime: Double = 0
    @State private var handlePostListingNavigationBarMenu: Bool = true
    @State private var pauseLazyModeExternalFlag: Bool = false
    
    private let postListingMetadata: PostListingMetadata
    private let externalPostFilter: PostFilter?
    private var isSubredditPostListing: Bool = false
    private let showFilterPostsOption: Bool
    private let scrollProxy: ScrollViewProxy?
    private var onStartLazyMode: (() -> Void)?
    private var onStopLazyMode: (() -> Void)?
    private var onScroll: (() -> Void)?
    private let isPresented: Bool
    
    init(postListingMetadata: PostListingMetadata,
         externalPostFilter: PostFilter? = nil,
         handleToolbarMenu: Bool = true,
         showFilterPostsOption: Bool = true,
         isPresented: Bool = true
    ) {
        self.postListingMetadata = postListingMetadata
        self.externalPostFilter = externalPostFilter
        if case .subreddit = postListingMetadata.postListingType {
            isSubredditPostListing = true
        }
        self.handlePostListingNavigationBarMenu = handleToolbarMenu
        self.showFilterPostsOption = showFilterPostsOption
        self.isPresented = isPresented
        self.scrollProxy = nil
    }
    
    init(postListingMetadata: PostListingMetadata,
         externalPostFilter: PostFilter? = nil,
         handleToolbarMenu: Bool,
         showFilterPostsOption: Bool = true,
         scrollProxy: ScrollViewProxy? = nil,
         pauseLazyModeExternalFlag: Bool,
         onStartLazyMode: (() -> Void)? = nil,
         onStopLazyMode: (() -> Void)? = nil,
         onScroll: (() -> Void)? = nil,
         isPresented: Bool = true
    ) {
        self.postListingMetadata = postListingMetadata
        self.externalPostFilter = externalPostFilter
        if case .subreddit = postListingMetadata.postListingType {
            isSubredditPostListing = true
        }
        self.handlePostListingNavigationBarMenu = handleToolbarMenu
        self.showFilterPostsOption = showFilterPostsOption
        self.scrollProxy = scrollProxy
        self.pauseLazyModeExternalFlag = pauseLazyModeExternalFlag
        self.onStartLazyMode = onStartLazyMode
        self.onStopLazyMode = onStopLazyMode
        self.onScroll = onScroll
        self.isPresented = isPresented
    }
    
    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            AdaptiveListDetailScaffold(
                selection: $selectedPost,
                list: { post in
                    PostListingView(
                        postListingMetadata: postListingMetadata,
                        externalPostFilter: externalPostFilter,
                        handleToolbarMenu: handlePostListingNavigationBarMenu,
                        showFilterPostsOption: showFilterPostsOption,
                        scrollProxy: scrollProxy,
                        pauseLazyModeExternalFlag: pauseLazyModeExternalFlag,
                        onStartLazyMode: onStartLazyMode,
                        onStopLazyMode: onStopLazyMode,
                        onScroll: onScroll,
                        isPresented: isPresented,
                        isInListDetailView: true,
                        onSelectPost: { post, videoPlaybackTime in
                            self.videoPlaybackTime = videoPlaybackTime
                            self.selectedPost = post
                        }
                    )
                    .themedNavigationBar()
                    .addTitleToInlineNavigationBar("Popular")
                },
                detail: { post, isCompact, onBack in
                    PostDetailsView(
                        postDetailsInput: .post(post),
                        videoPlaybackTime: videoPlaybackTime,
                        isInListDetailView: true
                    )
                },
                emptyDetailView: {
                    ContentUnavailableView(
                        "No Post Selected",
                        systemImage: "text.bubble",
                        description: Text("Select a post from the list to view its comments.")
                    )
                }
            )
            .onChange(of: selectedPost) { _, newValue in
                handlePostListingNavigationBarMenu = newValue == nil
                pauseLazyModeExternalFlag.toggle()
            }
        } else {
            PostListingView(
                postListingMetadata: postListingMetadata,
                externalPostFilter: externalPostFilter,
                handleToolbarMenu: handlePostListingNavigationBarMenu,
                showFilterPostsOption: showFilterPostsOption,
                scrollProxy: scrollProxy,
                pauseLazyModeExternalFlag: pauseLazyModeExternalFlag,
                onStartLazyMode: onStartLazyMode,
                onStopLazyMode: onStopLazyMode,
                onScroll: onScroll,
                isPresented: isPresented,
                isInListDetailView: false,
                onSelectPost: nil
            )
        }
    }
}
