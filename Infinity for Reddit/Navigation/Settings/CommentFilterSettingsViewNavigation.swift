//
//  CommentFilterSettingsViewNavigation.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-30.
//

enum CommentFilterSettingsViewNavigation: Hashable {
    case createOrEditCommentFilter(commentFilter: CommentFilter? = nil, commentToBeAdded: Comment? = nil, selectedFieldsToAddToCommentFilter: [SelectedFieldToAddToCommentFilter]? = nil)
    case commentFilterUsageListing(commentFilterId: Int)
    
    var navigationBarTitle: String {
        switch self {
        case .createOrEditCommentFilter(let commentFilter, _, _):
            commentFilter == nil ? "Create Comment Filter" : "Edit Comment Filter"
        case .commentFilterUsageListing:
            "Comment Filter Usage"
        }
    }
}
