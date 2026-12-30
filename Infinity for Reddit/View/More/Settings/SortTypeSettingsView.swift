//
// SortTypeSettingsView.swift
// Infinity for Reddit
//
// Created by joeylr2042 on 2024-12-04
//

import SwiftUI

struct SortTypeSettingsView: View {
    @AppStorage(SortTypeSettingsUserDefaultsUtils.saveSortTypeKey, store: .sortTypeSettings) private var saveSortType: Bool = true
    @AppStorage(SortTypeSettingsUserDefaultsUtils.subredditDefaultSortTypeKey, store: .sortTypeSettings) private var subredditDefaultSortType: String = SortType.Kind.hot.rawValue
    @AppStorage(SortTypeSettingsUserDefaultsUtils.subredditDefaultSortTimeKey, store: .sortTypeSettings) private var subredditDefaultSortTime: String = SortType.Time.all.rawValue
    @AppStorage(SortTypeSettingsUserDefaultsUtils.userDefaultSortTypeKey, store: .sortTypeSettings) private var userDefaultSortType: String = SortType.Kind.new.rawValue
    @AppStorage(SortTypeSettingsUserDefaultsUtils.userDefaultSortTimeKey, store: .sortTypeSettings) private var userDefaultSortTime: String = SortType.Time.all.rawValue
    @AppStorage(SortTypeSettingsUserDefaultsUtils.respectSubredditRecommendedCommentSortTypeKey, store: .sortTypeSettings) private var respectSubredditRecommendedCommentSortType: Bool = false
    
    let isInAdaptiveLayout: Bool
    
    var body: some View {
        RootView {
            ScrollView {
                VStack(spacing: 0) {
                    TogglePreference(
                        isEnabled: $saveSortType,
                        title: "Save Sort Type",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    )
                    
                    GenericPickerPreference(
                        selected: $subredditDefaultSortType,
                        items: SortTypeSettingsUserDefaultsUtils.subredditSortTypes,
                        title: "Subreddit Default Sort Type",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    )
                    
                    GenericPickerPreference(
                        selected: $subredditDefaultSortTime,
                        items: SortTypeSettingsUserDefaultsUtils.sortTimes,
                        title: "Subreddit Default Sort Time",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    )
                    
                    GenericPickerPreference(
                        selected: $userDefaultSortType,
                        items: SortTypeSettingsUserDefaultsUtils.userSortTypes,
                        title: "User Default Sort Type",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    )
                    
                    GenericPickerPreference(
                        selected: $userDefaultSortTime,
                        items: SortTypeSettingsUserDefaultsUtils.sortTimes,
                        title: "User Default Sort Time",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    )
                    
                    TogglePreference(
                        isEnabled: $respectSubredditRecommendedCommentSortType,
                        title: "Respect Subreddit Recommended Comment Sort Type",
                        subtitle: "Comment sort type will not be saved",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    )
                }
            }
        }
        .themedNavigationBar()
        .addTitleToInlineNavigationBar("Sort Type")
    }
}
