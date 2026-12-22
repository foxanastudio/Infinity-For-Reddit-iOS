//
//  PopularOrAllView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2025-07-16.
//

import SwiftUI

struct PopularOrAllView: View {
    @EnvironmentObject var accountViewModel: AccountViewModel
    
    let subredditName: String
    
    var body: some View {
        PostListingAdaptiveView(
            postListingMetadata:PostListingMetadata(
                postListingType:.subreddit(subredditName: subredditName),
                pathComponents: ["subreddit": subredditName],
                queries: nil,
                params: nil
            )
        )
        .themedNavigationBar()
        .addTitleToInlineNavigationBar(subredditName.capitalized, 1.0)
    }
}
