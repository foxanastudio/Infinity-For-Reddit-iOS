//
//  HistoryPostListingAdaptiveView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-23.
//

import SwiftUI

struct HistoryPostListingAdaptiveView: View {
    @State private var selectedPost: Post?
    @State private var videoPlaybackTime: Double = 0
    @State private var handleHistoryPostListingNavigationBarMenu: Bool = true
    @State private var pauseLazyModeExternalFlag: Bool = false
    
    private let historyPostListingMetadata: HistoryPostListingMetadata
    private let externalPostFilter: PostFilter?
    private var isSubredditPostListing: Bool = false
    private let showFilterPostsOption: Bool
    
    init(historyPostListingMetadata: HistoryPostListingMetadata,
         externalPostFilter: PostFilter? = nil,
         handleHistoryPostListingNavigationBarMenu: Bool = true,
         showFilterPostsOption: Bool = true,
         isPresented: Bool = true
    ) {
        self.historyPostListingMetadata = historyPostListingMetadata
        self.externalPostFilter = externalPostFilter
        self.handleHistoryPostListingNavigationBarMenu = handleHistoryPostListingNavigationBarMenu
        self.showFilterPostsOption = showFilterPostsOption
    }
    
    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            RootView {
                AdaptiveListDetailScaffold(
                    selection: $selectedPost,
                    list: { post in
                        HistoryPostListingView(
                            historyPostListingMetadata: historyPostListingMetadata,
                            externalPostFilter: externalPostFilter,
                            handleNavigationBarMenu: handleHistoryPostListingNavigationBarMenu,
                            showFilterPostsOption: showFilterPostsOption,
                            pauseLazyModeExternalFlag: pauseLazyModeExternalFlag,
                            isInListDetailView: true,
                            onSelectPost: { post, videoPlaybackTime in
                                self.videoPlaybackTime = videoPlaybackTime
                                self.selectedPost = post
                            }
                        )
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
            }
            .onChange(of: selectedPost) { _, newValue in
                handleHistoryPostListingNavigationBarMenu = newValue == nil
                pauseLazyModeExternalFlag.toggle()
            }
        } else {
            HistoryPostListingView(
                historyPostListingMetadata: historyPostListingMetadata,
                externalPostFilter: externalPostFilter,
                handleNavigationBarMenu: handleHistoryPostListingNavigationBarMenu,
                showFilterPostsOption: showFilterPostsOption,
                pauseLazyModeExternalFlag: pauseLazyModeExternalFlag,
                isInListDetailView: false,
                onSelectPost: nil
            )
        }
    }
}
