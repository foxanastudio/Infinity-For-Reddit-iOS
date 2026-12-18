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
                    onSelectPost: { post in
                        self.selectedPost = post
                    }
                )
            },
            detail: { post, isCompact, onBack in
                PostDetailsView(
                    postDetailsInput: .post(post),
                    videoPlaybackTime: 0
                )
            }
        )
    }
}
