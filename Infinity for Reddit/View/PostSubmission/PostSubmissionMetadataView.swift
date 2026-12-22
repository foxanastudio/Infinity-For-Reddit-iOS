//
//  PostSubmissionMetadataView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-22.
//

import SwiftUI

struct PostSubmissionMetadataView: View {
    let postSubmissionContextViewModel: PostSubmissionContextViewModel
    let showBottomDivider: Bool
    let onAccountSelected: (Account) -> Void
    let onShowNoSubredditAlert: () -> Void
    
    var body: some View {
        UserPicker(onAccountSelected: onAccountSelected)
        
        PostSubmissionSubredditChooserView(postSubmissionContextViewModel: postSubmissionContextViewModel, onSubredditSelected: { subscribedSubredditData in
            postSubmissionContextViewModel.selectedSubreddit = subscribedSubredditData
        }, onShowNoSubredditAlert: onShowNoSubredditAlert)
        
        CustomDivider()
        
        PostSubmissionContextView(postSubmissionContextViewModel: postSubmissionContextViewModel)
        
        if showBottomDivider {
            CustomDivider()
        }
    }
}
