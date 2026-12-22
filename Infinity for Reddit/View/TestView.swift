//
//  TestView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2025-02-22.
//

import SwiftUI

struct TestView: View {
    @EnvironmentObject private var customThemeViewModel: CustomThemeViewModel
    @State private var selectedPost: Post?
    @State private var videoPlaybackTime: Double = 0
    @State private var handlePostListingNavigationBarMenu: Bool = true
    @State private var pauseLazyModeExternalFlag: Bool = false
    
    var body: some View {
        AdaptiveListDetailScaffold(
            selection: $selectedPost,
            list: { post in
                PostListingAdaptiveView(
                    postListingMetadata:PostListingMetadata(
                        postListingType:.subreddit(subredditName: "popular"),
                        pathComponents: ["subreddit": "popular"],
                        queries: nil,
                        params: nil
                    ),
                    handleToolbarMenu: handlePostListingNavigationBarMenu,
                    pauseLazyModeExternalFlag: pauseLazyModeExternalFlag,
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
            }
        )
        .onChange(of: selectedPost) { _, newValue in
            handlePostListingNavigationBarMenu = newValue == nil
            pauseLazyModeExternalFlag.toggle()
        }
    }
}
