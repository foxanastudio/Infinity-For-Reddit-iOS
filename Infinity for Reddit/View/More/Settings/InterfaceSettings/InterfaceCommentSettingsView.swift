//
//  InterfaceCommentSettingsView.swift
//  Infinity for Reddit
//
//  Created by joeylr2042 on 2024-12-13.
//

import SwiftUI
import Swinject
import GRDB

struct InterfaceCommentSettingsView: View {
    @AppStorage(InterfaceCommentUserDefaultsUtils.showTopLevelCommentsFirstKey, store: .interfaceComment)
    private var showTopLevelCommentsFirst: Bool = false
    
    @AppStorage(InterfaceCommentUserDefaultsUtils.showCommentDividerKey, store: .interfaceComment)
    private var showCommentDivider: Bool = false
    
    @AppStorage(InterfaceCommentUserDefaultsUtils.showOnlyOneCommentLevelIndicatorKey, store: .interfaceComment)
    private var showOnlyOneCommentLevelIndicator: Bool = false
    
    @AppStorage(InterfaceCommentUserDefaultsUtils.hideToolbarKey, store: .interfaceComment)
    private var hideToolbar: Bool = false
    
    @AppStorage(InterfaceCommentUserDefaultsUtils.fullyCollapseCommentKey, store: .interfaceComment)
    private var fullyCollapseComment: Bool = false
    
    @AppStorage(InterfaceCommentUserDefaultsUtils.showAuthorAvatarKey, store: .interfaceComment)
    private var showAuthorAvatar: Bool = false
    
    //    @AppStorage(InterfaceCommentUserDefaultsUtils.alwaysShowNChildCommentsKey, store: .interfaceComment)
    //    private var alwaysShowNChildComments: Bool = false
    
    @AppStorage(InterfaceCommentUserDefaultsUtils.hideNVotesKey, store: .interfaceComment)
    private var hideNVotes: Bool = false
    
    @AppStorage(InterfaceCommentUserDefaultsUtils.showFewerToolbarOptionsThresholdKey, store: .interfaceComment)
    private var showFewerToolbarOptionsThreshold: Int = 5
    
    @AppStorage(InterfaceCommentUserDefaultsUtils.markdownEmbeddedMediaTypeKey, store: .interfaceComment)
    private var markdownEmbeddedMediaType: Int = 15
    
    let isInAdaptiveLayout: Bool
    
    var body: some View {
        RootView {
            List {
                TogglePreference(
                    isEnabled: $showTopLevelCommentsFirst,
                    title: "Show Top-level Comments First",
                    isInAdaptiveLayout: isInAdaptiveLayout
                )
                .listPlainItemNoInsets()
                
                TogglePreference(
                    isEnabled: $showCommentDivider,
                    title: "Show Comment Divider",
                    isInAdaptiveLayout: isInAdaptiveLayout
                )
                .listPlainItemNoInsets()
                
                TogglePreference(
                    isEnabled: $showOnlyOneCommentLevelIndicator,
                    title: "Show Only One Comment Level Indicator",
                    isInAdaptiveLayout: isInAdaptiveLayout
                )
                .listPlainItemNoInsets()
                
                TogglePreference(
                    isEnabled: $hideToolbar,
                    title: "Hide Comment Toolbar",
                    isInAdaptiveLayout: isInAdaptiveLayout
                )
                .listPlainItemNoInsets()
                
                TogglePreference(
                    isEnabled: $fullyCollapseComment,
                    title: "Fully Collapse Comment",
                    isInAdaptiveLayout: isInAdaptiveLayout
                )
                .listPlainItemNoInsets()
                
                TogglePreference(
                    isEnabled: $showAuthorAvatar,
                    title: "Show Author Avatar",
                    isInAdaptiveLayout: isInAdaptiveLayout
                )
                .listPlainItemNoInsets()
                
                //                TogglePreference(isEnabled: $alwaysShowNChildComments, title: "Always Show the Number of Child Comments")
                //                    .listPlainItemNoInsets()
                
                TogglePreference(
                    isEnabled: $hideNVotes,
                    title: "Hide the Number of Votes",
                    isInAdaptiveLayout: isInAdaptiveLayout
                )
                .listPlainItemNoInsets()
                
                SliderPreference(
                    value: Binding(
                        get: {
                            Float(showFewerToolbarOptionsThreshold)
                        },
                        set: {
                            showFewerToolbarOptionsThreshold = Int($0)
                        }
                    ),
                    maxValue: 10,
                    title: "Show Fewer Toolbar Options Starting From",
                    subtitle: "Level \(showFewerToolbarOptionsThreshold)",
                    isInAdaptiveLayout: isInAdaptiveLayout
                )
                .listPlainItemNoInsets()
                
                BarebonePickerPreference(
                    selected: $markdownEmbeddedMediaType,
                    items: InterfaceCommentUserDefaultsUtils.markdownEmbeddedMediaTypes,
                    title: "Markdown Embedded Media Type",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) { layout in
                    InterfaceCommentUserDefaultsUtils.markdownEmbeddedMediaTypesText[InterfaceCommentUserDefaultsUtils.markdownEmbeddedMediaTypes.firstIndex(of: layout) ?? 0]
                }
                .listPlainItemNoInsets()
            }
            .themedList()
        }
        .themedNavigationBar()
        .addTitleToInlineNavigationBar("Comment")
    }
}
