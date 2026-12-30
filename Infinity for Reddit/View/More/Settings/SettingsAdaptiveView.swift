//
//  SettingsAdaptiveView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-24.
//

import SwiftUI

struct SettingsAdaptiveView: View {
    @EnvironmentObject private var navigationManager: NavigationManager
    
    @StateObject private var adaptiveNavigationSplitViewNavigationState: AdaptiveNavigationSplitViewNavigationState = AdaptiveNavigationSplitViewNavigationState()
    
    @State private var showAdaptiveLayout = shouldShowAdaptiveLayout()
    
    var body: some View {
        if showAdaptiveLayout {
            RootView {
                AdaptiveNavigationSplitView(
                    adaptiveNavigationSplitViewNavigationState: adaptiveNavigationSplitViewNavigationState,
                    content: {
                        SettingsView(isInAdaptiveLayout: true)
                            .environmentObject(navigationManager)
                    },
                    detail: { destination, isCompact in
                        if let destination = destination as? SettingsViewNavigation {
                            switch destination {
                            case SettingsViewNavigation.notification:
                                NotificationSettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .interface:
                                InterfaceSettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .theme:
                                CustomThemeSettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .video:
                                VideoSettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .gesturesAndButtons:
                                GestureButtonsSettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .security:
                                SecuritySettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .dataSavingMode:
                                DataSavingModeSettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .proxy:
                                ProxySettingsView(isInAdaptiveLayout: true)
                            case .postHistory:
                                PostHistorySettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .contentSensitivityFilter:
                                ContentSensitivityFilterSettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .postFilter(let postToBeAdded, let subredditToBeAdded, let userToBeAdded):
                                PostFilterSettingsView(
                                    postToBeAdded: postToBeAdded,
                                    subredditToBeAdded: subredditToBeAdded,
                                    userToBeAdded: userToBeAdded,
                                    isInAdaptiveLayout: true
                                )
                                .environmentObject(navigationManager)
                            case .commentFilter(let commentToBeAdded):
                                CommentFilterSettingsView(
                                    commentToBeAdded: commentToBeAdded,
                                    isInAdaptiveLayout: true
                                )
                                .environmentObject(navigationManager)
                            case .sortType:
                                SortTypeSettingsView(isInAdaptiveLayout: true)
                            case .miscellaneous:
                                MiscellaneousSettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .advanced:
                                AdvancedSettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .manageSubscription:
                                ManageSubscriptionSettingsView()
                                    .environmentObject(navigationManager)
                            case .about:
                                AboutSettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            }
                        } else if let destination = destination as? InterfaceSettingsViewNavigation {
                            switch destination {
                            case .font:
                                InterfaceFontSettingsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .timeFormat:
                                InterfaceTimeFormatSettingsView(isInAdaptiveLayout: true)
                            case .post:
                                InterfacePostSettingsView(isInAdaptiveLayout: true)
                            case .postDetails:
                                InterfacePostDetailsSettingsView(isInAdaptiveLayout: true)
                            case .comment:
                                InterfaceCommentSettingsView(isInAdaptiveLayout: true)
                            }
                        } else if let destination = destination as? AboutSettingsViewNavigation {
                            switch destination {
                            case .acknowledgement:
                                AcknowledgementView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            case .credits:
                                CreditsView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            }
                        } else if let destination = destination as? CustomThemeSettingsViewNavigation {
                            switch destination {
                            case .customizeCustomTheme(let customThemeId, let predefindCustomThemeName, let importedCustomTheme):
                                CustomizeCustomThemeView(
                                    customThemeId: customThemeId,
                                    predefindCustomThemeName: predefindCustomThemeName,
                                    importedCustomTheme: importedCustomTheme,
                                    isInAdaptiveLayout: true
                                )
                                .environmentObject(navigationManager)
                            case .customThemeListing:
                                CustomThemeListingView(isInAdaptiveLayout: true)
                                    .environmentObject(navigationManager)
                            }
                        } else if let destination = destination as? FontSettingsViewNavigation {
                            switch destination {
                            case .fontPreview:
                                InterfaceFontFontPreviewSettingsView(isInAdaptiveLayout: true)
                            }
                        } else if let destination = destination as? PostFilterSettingsViewNavigation {
                            switch destination {
                            case .createOrEditPostFilter(let postFilter, let postToBeAdded, let subredditToBeAdded, let userToBeAdded, let selectedFieldsToAddToPostFilter):
                                CustomizePostFilterView(
                                    postFilter,
                                    postToBeAdded: postToBeAdded,
                                    subredditToBeAdded: subredditToBeAdded,
                                    userToBeAdded: userToBeAdded,
                                    selectedFieldsToAddToPostFilter: selectedFieldsToAddToPostFilter,
                                    isInAdaptiveLayout: true,
                                    adaptiveNavigationSplitViewNavigationState: adaptiveNavigationSplitViewNavigationState
                                )
                                .environmentObject(navigationManager)
                            case .postFilterUsageListing(let postFilterId):
                                PostFilterUsageListingView(
                                    postFilterId: postFilterId,
                                    isInAdaptiveLayout: true
                                )
                                .environmentObject(navigationManager)
                            }
                        } else if let destination = destination as? CommentFilterSettingsViewNavigation {
                            switch destination {
                            case .createOrEditCommentFilter(let commentFilter, let commentToBeAdded, let selectedFieldsToAddToCommentFilter):
                                CustomizeCommentFilterView(
                                    commentFilter,
                                    commentToBeAdded: commentToBeAdded,
                                    selectedFieldsToAddToCommentFilter: selectedFieldsToAddToCommentFilter,
                                    isInAdaptiveLayout: true,
                                    adaptiveNavigationSplitViewNavigationState: adaptiveNavigationSplitViewNavigationState
                                )
                                .environmentObject(navigationManager)
                            case .commentFilterUsageListing(let commentFilterId):
                                CommentFilterUsageListingView(
                                    commentFilterId: commentFilterId,
                                    isInAdaptiveLayout: true
                                )
                                .environmentObject(navigationManager)
                            }
                        }
                    },
                    emptyDetailView: {
                        ContentUnavailableView(
                            "Select a Setting",
                            systemImage: "gearshape",
                            description: Text("Choose a setting to view and customize.")
                        )
                    }
                )
            }
            .addTitleToInlineNavigationBar(adaptiveNavigationSplitViewNavigationState.navigationBarTitle.last ?? "Settings")
        } else {
            SettingsView(isInAdaptiveLayout: false)
                .environmentObject(navigationManager)
                .environmentObject(adaptiveNavigationSplitViewNavigationState)
        }
    }
}
