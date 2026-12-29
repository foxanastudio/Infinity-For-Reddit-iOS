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
    @State private var showAdaptiveLayout = shouldShowAdaptiveLayout()
    
    private let historyPostListingMetadata: HistoryPostListingMetadata
    private let externalPostFilter: PostFilter?
    private var isSubredditPostListing: Bool = false
    private let showFilterPostsOption: Bool
    private let isPresented: Bool
    
    init(historyPostListingMetadata: HistoryPostListingMetadata,
         externalPostFilter: PostFilter? = nil,
         showFilterPostsOption: Bool = true,
         isPresented: Bool = true
    ) {
        self.historyPostListingMetadata = historyPostListingMetadata
        self.externalPostFilter = externalPostFilter
        self.showFilterPostsOption = showFilterPostsOption
        self.isPresented = isPresented
    }
    
    var body: some View {
        if showAdaptiveLayout {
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
                            isInListDetailView: true,
                            isPresented: isPresented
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
