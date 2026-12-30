//
//  PostFilterSettingsViewNavigation.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-30.
//

enum PostFilterSettingsViewNavigation: Hashable {
    case createOrEditPostFilter(postFilter: PostFilter? = nil, postToBeAdded: Post? = nil, subredditToBeAdded: String? = nil, userToBeAdded: String? = nil, selectedFieldsToAddToPostFilter: [SelectedFieldToAddToPostFilter]? = nil)
    case postFilterUsageListing(postFilterId: Int)
    
    var navigationBarTitle: String {
        switch self {
        case .createOrEditPostFilter(let postFilter, _, _, _, _):
            postFilter == nil ? "Create Post Filter" : "Edit Post Filter"
        case .postFilterUsageListing:
            "Post Filter Usage"
        }
    }
}
