//
//  SettingsAdaptiveView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-24.
//

import SwiftUI

struct SettingsAdaptiveView: View {
    @EnvironmentObject private var navigationManager: NavigationManager
    
    @StateObject private var settingsAdaptiveNavigationSharedViewModel: SettingsAdaptiveNavigationSharedViewModel = SettingsAdaptiveNavigationSharedViewModel()
    
    @State private var columnVisibility = NavigationSplitViewVisibility.all
    
    var body: some View {
        if isIpad() {
            RootView {
                NavigationSplitView(columnVisibility: $columnVisibility) {
                    SettingsView()
                        .environmentObject(navigationManager)
                        .environmentObject(settingsAdaptiveNavigationSharedViewModel)
                } detail: {
                    RootView {
                        if let destination = settingsAdaptiveNavigationSharedViewModel.destination.last as? SettingsViewNavigation {
                            switch destination {
                            case SettingsViewNavigation.notification:
                                NotificationSettingsView()
                                    .environmentObject(navigationManager)
                            case .interface:
                                InterfaceSettingsView()
                                    .environmentObject(navigationManager)
                                    .environmentObject(settingsAdaptiveNavigationSharedViewModel)
                            case .theme:
                                CustomThemeSettingsView()
                                    .environmentObject(navigationManager)
                                    .environmentObject(settingsAdaptiveNavigationSharedViewModel)
                            case .video:
                                VideoSettingsView()
                                    .environmentObject(navigationManager)
                            case .gesturesAndButtons:
                                GestureButtonsSettingsView()
                                    .environmentObject(navigationManager)
                            case .security:
                                SecuritySettingsView()
                                    .environmentObject(navigationManager)
                            case .dataSavingMode:
                                DataSavingModeSettingsView()
                                    .environmentObject(navigationManager)
                            case .proxy:
                                ProxySettingsView()
                            case .postHistory:
                                PostHistorySettingsView()
                                    .environmentObject(navigationManager)
                            case .contentSensitivityFilter:
                                ContentSensitivityFilterSettingsView()
                                    .environmentObject(navigationManager)
                            case .postFilter(let postToBeAdded, let subredditToBeAdded, let userToBeAdded):
                                PostFilterSettingsView(postToBeAdded: postToBeAdded, subredditToBeAdded: subredditToBeAdded, userToBeAdded: userToBeAdded)
                                    .environmentObject(navigationManager)
                            case .createOrEditPostFilter(let postFilter, let postToBeAdded, let subredditToBeAdded, let userToBeAdded, let selectedFieldsToAddToPostFilter):
                                CustomizePostFilterView(postFilter, postToBeAdded: postToBeAdded, subredditToBeAdded: subredditToBeAdded, userToBeAdded: userToBeAdded, selectedFieldsToAddToPostFilter: selectedFieldsToAddToPostFilter)
                                    .environmentObject(navigationManager)
                            case .postFilterUsageListing(let postFilterId):
                                PostFilterUsageListingView(postFilterId: postFilterId)
                                    .environmentObject(navigationManager)
                            case .commentFilter(let commentToBeAdded):
                                CommentFilterSettingsView(commentToBeAdded: commentToBeAdded)
                                    .environmentObject(navigationManager)
                            case .createOrEditCommentFilter(let commentFilter, let commentToBeAdded, let selectedFieldsToAddToCommentFilter):
                                CustomizeCommentFilterView(commentFilter, commentToBeAdded: commentToBeAdded, selectedFieldsToAddToCommentFilter: selectedFieldsToAddToCommentFilter)
                                    .environmentObject(navigationManager)
                            case .commentFilterUsageListing(let commentFilterId):
                                CommentFilterUsageListingView(commentFilterId: commentFilterId)
                                    .environmentObject(navigationManager)
                            case .sortType:
                                SortTypeSettingsView()
                            case .miscellaneous:
                                MiscellaneousSettingsView()
                                    .environmentObject(navigationManager)
                            case .advanced:
                                AdvancedSettingsView()
                                    .environmentObject(navigationManager)
                            case .manageSubscription:
                                ManageSubscriptionSettingsView()
                                    .environmentObject(navigationManager)
                            case .about:
                                AboutSettingsView()
                                    .environmentObject(navigationManager)
                                    .environmentObject(settingsAdaptiveNavigationSharedViewModel)
                            }
                        } else if let destination = settingsAdaptiveNavigationSharedViewModel.destination.last as? InterfaceSettingsViewNavigation {
                            switch destination {
                            case .font:
                                InterfaceFontSettingsView()
                                    .environmentObject(navigationManager)
                                    .environmentObject(settingsAdaptiveNavigationSharedViewModel)
                            case .timeFormat:
                                InterfaceTimeFormatSettingsView()
                            case .post:
                                InterfacePostSettingsView()
                            case .postDetails:
                                InterfacePostDetailsSettingsView()
                            case .comment:
                                InterfaceCommentSettingsView()
                            }
                        } else if let destination = settingsAdaptiveNavigationSharedViewModel.destination.last as? AboutSettingsViewNavigation {
                            switch destination {
                            case .acknowledgement:
                                AcknowledgementView()
                                    .environmentObject(navigationManager)
                            case .credits:
                                CreditsView()
                                    .environmentObject(navigationManager)
                            }
                        } else if let destination = settingsAdaptiveNavigationSharedViewModel.destination.last as? CustomThemeSettingsViewNavigation {
                            switch destination {
                            case .customizeCustomTheme(let customThemeId, let predefindCustomThemeName, let importedCustomTheme):
                                CustomizeCustomThemeView(
                                    customThemeId: customThemeId,
                                    predefindCustomThemeName: predefindCustomThemeName,
                                    importedCustomTheme: importedCustomTheme
                                )
                                .environmentObject(navigationManager)
                            case .customThemeListing:
                                CustomThemeListingView()
                                    .environmentObject(navigationManager)
                                    .environmentObject(settingsAdaptiveNavigationSharedViewModel)
                            }
                        } else if let destination = settingsAdaptiveNavigationSharedViewModel.destination.last as? FontSettingsViewNavigation {
                            switch destination {
                            case .fontPreview:
                                InterfaceFontFontPreviewSettingsView()
                            }
                        } else {
                            RootView {
                                ContentUnavailableView(
                                    "Select a Setting",
                                    systemImage: "gearshape",
                                    description: Text("Choose a setting to view and customize.")
                                )
                            }
                        }
                    }
                    .themedNavigationBar()
                    .addTitleToInlineNavigationBar(settingsAdaptiveNavigationSharedViewModel.navigationBarTitle.last ?? "")
                    .toolbar {
                        if !settingsAdaptiveNavigationSharedViewModel.destination.isEmpty {
                            ToolbarItem(placement: .topBarLeading) {
                                Button {
                                    settingsAdaptiveNavigationSharedViewModel.goBack()
                                } label: {
                                    SwiftUI.Image(systemName: "chevron.backward")
                                        .navigationBarImage()
                                }
                            }
                        }
                    }
                }
            }
        } else {
            SettingsView()
                .environmentObject(navigationManager)
                .environmentObject(settingsAdaptiveNavigationSharedViewModel)
        }
    }
}
