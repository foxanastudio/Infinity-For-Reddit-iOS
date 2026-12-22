//
//  TestView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2025-02-22.
//

import SwiftUI

struct TestView: View {
    @EnvironmentObject private var customThemeViewModel: CustomThemeViewModel
    
    var body: some View {
        PostListingAdaptiveView(
            postListingMetadata:PostListingMetadata(
                postListingType:.subreddit(subredditName: "popular"),
                pathComponents: ["subreddit": "popular"],
                queries: nil,
                params: nil
            )
        )
//        AdaptiveListDetailScaffold(
//            selection: $selectedPost,
//            list: { post in
//                PostListingAdaptiveView(
//                    postListingMetadata:PostListingMetadata(
//                        postListingType:.subreddit(subredditName: "popular"),
//                        pathComponents: ["subreddit": "popular"],
//                        queries: nil,
//                        params: nil
//                    )
//                )
//                .themedNavigationBar()
//                .addTitleToInlineNavigationBar("Popular")
//            },
//            detail: { post, isCompact, onBack in
//                PostDetailsView(
//                    postDetailsInput: .post(post),
//                    videoPlaybackTime: videoPlaybackTime,
//                    isInListDetailView: true
//                )
//            },
//            emptyDetailView: {
//                ContentUnavailableView(
//                    "No Post Selected",
//                    systemImage: "text.bubble",
//                    description: Text("Select a post from the list to view its comments.")
//                )
//            }
//        )
//        .onChange(of: selectedPost) { _, newValue in
//            handlePostListingNavigationBarMenu = newValue == nil
//            pauseLazyModeExternalFlag.toggle()
//        }
    }
}
