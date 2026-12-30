//
// InterfaceSettingsView.swift
// Infinity for Reddit
//
// Created by joeylr2042 on 2024-12-04
//

import SwiftUI
import Swinject
import GRDB

struct InterfaceSettingsView: View {
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var accountViewModel: AccountViewModel
    @EnvironmentObject private var adaptiveNavigationSplitViewNavigationState: AdaptiveNavigationSplitViewNavigationState

    @AppStorage(InterfaceUserDefaultsUtils.defaultSearchResultTabKey, store: .interface) private var defaultSearchResultTab: Int = 0
    @AppStorage(InterfaceUserDefaultsUtils.voteButtonsOnTheRightKey, store: .interface) private var voteButtonsOnTheRight: Bool = false
    @AppStorage(InterfaceUserDefaultsUtils.useAdaptiveDetailLayoutIphoneDuoKey, store: .interface) private var useAdaptiveDetailLayoutIphoneDuo: Bool = false
    @AppStorage(InterfaceUserDefaultsUtils.lazyModeIntervalKey, store: .interface) private var lazyModeInterval: Double = 2.5
    @AppStorage(InterfaceUserDefaultsUtils.showAbsoluteNumberOfVotesKey, store: .interface) private var showAbsoluteNumberOfVotes: Bool = true
    
    @State private var homeTabPostFeedType: HomeTabPostFeedType = HomeTabPostFeedType.frontPage
    @State private var nameOfHomeTabPostFeed: String = ""
    @State private var showHomeTabPostFeedSelectionSheet: Bool = false
    
    let isInAdaptiveLayout: Bool
    
    var body: some View {
        RootView {
            List {
                PreferenceEntry(
                    title: "Font",
                    icon: "textformat.size",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(InterfaceSettingsViewNavigation.font, InterfaceSettingsViewNavigation.font.navigationBarTitle)
                    } else {
                        navigationManager.append(InterfaceSettingsViewNavigation.font)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntry(
                    title: "Home Tab Post Feed",
                    subtitle: homeTabPostFeed,
                    icon: "house",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    showHomeTabPostFeedSelectionSheet = true
                }
                .listPlainItemNoInsets()
                
                BarebonePickerPreference(
                    selected: $defaultSearchResultTab,
                    items: InterfaceUserDefaultsUtils.defaultSearchResultTabs,
                    title: "Default Search Result Tab",
                    icon: "magnifyingglass",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) { tab in
                    if InterfaceUserDefaultsUtils.defaultSearchResultTabsText.indices.contains(tab) {
                        InterfaceUserDefaultsUtils.defaultSearchResultTabsText[tab]
                    } else {
                        InterfaceUserDefaultsUtils.defaultSearchResultTabsText[0]
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntry(
                    title: "Time Format",
                    icon: "clock",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(InterfaceSettingsViewNavigation.timeFormat, InterfaceSettingsViewNavigation.timeFormat.navigationBarTitle)
                    } else {
                        navigationManager.append(InterfaceSettingsViewNavigation.timeFormat)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntry(
                    title: "Post",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(InterfaceSettingsViewNavigation.post, InterfaceSettingsViewNavigation.post.navigationBarTitle)
                    } else {
                        navigationManager.append(InterfaceSettingsViewNavigation.post)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntry(
                    title: "Post Details",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(InterfaceSettingsViewNavigation.postDetails, InterfaceSettingsViewNavigation.postDetails.navigationBarTitle)
                    } else {
                        navigationManager.append(InterfaceSettingsViewNavigation.postDetails)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntry(
                    title: "Comment",
                    icon: "text.bubble",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(InterfaceSettingsViewNavigation.comment, InterfaceSettingsViewNavigation.comment.navigationBarTitle)
                    } else {
                        navigationManager.append(InterfaceSettingsViewNavigation.comment)
                    }
                }
                .listPlainItemNoInsets()
                
                BarebonePickerPreference(
                    selected: $lazyModeInterval,
                    items: InterfaceUserDefaultsUtils.lazyModeIntervals,
                    title: "Lazy Mode Interval",
                    icon: "magnifyingglass",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) { interval in
                    if let index = InterfaceUserDefaultsUtils.lazyModeIntervals.firstIndex(of: interval) {
                        if InterfaceUserDefaultsUtils.lazyModeIntervals.indices.contains(index) {
                            InterfaceUserDefaultsUtils.lazyModeIntervalsText[index]
                        } else {
                            InterfaceUserDefaultsUtils.lazyModeIntervalsText[2]
                        }
                    } else {
                        InterfaceUserDefaultsUtils.lazyModeIntervalsText[2]
                    }
                }
                .listPlainItemNoInsets()
                
                if !isIpad() {
                    CustomListSection(
                        "iPhone Duo",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    ) {
                        TogglePreference(
                            isEnabled: $useAdaptiveDetailLayoutIphoneDuo,
                            title: "Use Adaptive Detail Layout When Available",
                            subtitle: "Designed for iPhone Duo. May result in a less optimal layout on other iPhone models. Changes apply when opening a new page.",
                            isInAdaptiveLayout: isInAdaptiveLayout
                        )
                        .listPlainItemNoInsets()
                    }
                }
                
                CustomListSection(
                    "Post and Comment",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    TogglePreference(
                        isEnabled: $voteButtonsOnTheRight,
                        title: "Vote Buttons on the Right",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    )
                    .listPlainItemNoInsets()
                    
                    TogglePreference(
                        isEnabled: $showAbsoluteNumberOfVotes,
                        title: "Show Absolute Number of Votes",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    )
                    .listPlainItemNoInsets()
                }
            }
            .themedList()
        }
        .themedNavigationBar()
        .addTitleToInlineNavigationBar("Interface")
        .onAppear {
            nameOfHomeTabPostFeed = InterfaceUserDefaultsUtils.getNameOfHomeTabPostFeed(account: accountViewModel.account)
            switch InterfaceUserDefaultsUtils.getHomeTabPostFeedType(account: accountViewModel.account) {
            case HomeTabPostFeedType.subreddit.rawValue:
                homeTabPostFeedType = .subreddit
                break
            case HomeTabPostFeedType.user.rawValue:
                homeTabPostFeedType = .user
                break
            case HomeTabPostFeedType.customFeed.rawValue:
                homeTabPostFeedType = .customFeed
                break
            default:
                homeTabPostFeedType = .frontPage
            }
        }
        .wrapContentSheet(isPresented: $showHomeTabPostFeedSelectionSheet) {
            HomeTabPostFeedSelectionSheet { homeTabPostFeedType, nameOfHomeTabPostFeed in
                InterfaceUserDefaultsUtils.setHomeTabPostFeedType(account: accountViewModel.account, homeTabPostFeedType)
                InterfaceUserDefaultsUtils.setNameOfHomeTabPostFeed(account: accountViewModel.account, nameOfHomeTabPostFeed)
                
                self.homeTabPostFeedType = homeTabPostFeedType
                self.nameOfHomeTabPostFeed = nameOfHomeTabPostFeed ?? ""
            }
        }
    }
    
    var homeTabPostFeed: String {
        switch homeTabPostFeedType {
        case HomeTabPostFeedType.frontPage:
            return HomeTabPostFeedType.frontPage.description
        case HomeTabPostFeedType.subreddit:
            if !nameOfHomeTabPostFeed.isEmpty {
                if nameOfHomeTabPostFeed == "popular" || nameOfHomeTabPostFeed == "all" {
                    return nameOfHomeTabPostFeed.capitalizedFirst
                }
                
                return "r/\(nameOfHomeTabPostFeed)"
            }
            return HomeTabPostFeedType.frontPage.description
        case HomeTabPostFeedType.user:
            if !nameOfHomeTabPostFeed.isEmpty {
                return "u/\(nameOfHomeTabPostFeed)"
            }
            return HomeTabPostFeedType.frontPage.description
        case HomeTabPostFeedType.customFeed:
            if !nameOfHomeTabPostFeed.isEmpty {
                return "Custom feed: \(nameOfHomeTabPostFeed)"
            }
            return HomeTabPostFeedType.frontPage.description
        }
    }
}
