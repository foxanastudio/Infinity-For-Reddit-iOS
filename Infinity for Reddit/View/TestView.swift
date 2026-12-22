//
//  TestView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2025-02-22.
//

import SwiftUI

struct TestView: View {
    var body: some View {
        PostListingAdaptiveView(
            postListingMetadata:PostListingMetadata(
                postListingType:.subreddit(subredditName: "popular"),
                pathComponents: ["subreddit": "popular"],
                queries: nil,
                params: nil
            )
        )
    }
}
