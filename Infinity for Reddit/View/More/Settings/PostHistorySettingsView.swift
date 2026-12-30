//
// PostHistorySettingsView.swift
// Infinity for Reddit
//
// Created by joeylr2042 on 2024-12-04
//

import SwiftUI
import Swinject
import GRDB

struct PostHistorySettingsView: View {
    @AppStorage(PostHistoryUserDefaultsUtils.saveReadPostsKey, store: .postHistory)
    private var saveReadPosts: Bool = false
    
    @AppStorage(PostHistoryUserDefaultsUtils.limitHistorySizeKey, store: .postHistory)
    private var limitHistorySize: Bool = true
    
    @AppStorage(PostHistoryUserDefaultsUtils.historyLimitKey, store: .postHistory)
    private var historyLimit: Int = 500
    
    @AppStorage(PostHistoryUserDefaultsUtils.markPostsAsReadAfterVotingKey, store: .postHistory)
    private var markPostsAsReadAfterVoting: Bool = false
    
    @AppStorage(PostHistoryUserDefaultsUtils.markPostsAsReadOnScrollKey, store: .postHistory)
    private var markPostsAsReadOnScroll: Bool = false
    
    @AppStorage(PostHistoryUserDefaultsUtils.hideReadPostsAutomaticallyKey, store: .postHistory)
    private var hideReadPostsAutomatically: Bool = false
    
    @AppStorage(PostHistoryUserDefaultsUtils.hideReadPostsAutomaticallyInSubredditsKey, store: .postHistory)
    private var hideReadPostsAutomaticallyInSubreddits: Bool = false
    
    @AppStorage(PostHistoryUserDefaultsUtils.hideReadPostsAutomaticallyInUsersKey, store: .postHistory)
    private var hideReadPostsAutomaticallyInUsers: Bool = false
    
    @AppStorage(PostHistoryUserDefaultsUtils.hideReadPostsAutomaticallyInSearchKey, store: .postHistory)
    private var hideReadPostsAutomaticallyInSearch: Bool = false
    
    @FocusState private var focusedField: FieldType?
    
    let isInAdaptiveLayout: Bool
    
    var body: some View {
        RootView {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    List {
                        TogglePreference(
                            isEnabled: $saveReadPosts,
                            title: "Save Read Posts",
                            isInAdaptiveLayout: isInAdaptiveLayout
                        )
                        .listPlainItemNoInsets()
                        
                        TogglePreference(
                            isEnabled: $limitHistorySize,
                            title: "Limit History Size",
                            isInAdaptiveLayout: isInAdaptiveLayout
                        )
                        .listPlainItemNoInsets()
                        
                        if limitHistorySize {
                            CustomTextField(
                                "History Limit",
                                text: Binding(
                                    get: { String(self.historyLimit) },
                                    set: { self.historyLimit = Int($0) ?? 500 }
                                ),
                                singleLine: true,
                                keyboardType: .numberPad,
                                fieldType: .historyLimit,
                                focusedField: $focusedField
                            )
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .listPlainItemNoInsets()
                            .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                            .id(FieldType.historyLimit)
                        }
                        
                        if saveReadPosts {
                            TogglePreference(
                                isEnabled: $markPostsAsReadAfterVoting,
                                title: "Mark Posts as Read After Voting",
                                isInAdaptiveLayout: isInAdaptiveLayout
                            )
                            .listPlainItemNoInsets()

                            TogglePreference(
                                isEnabled: $markPostsAsReadOnScroll,
                                title: "Mark Posts as Read on Scroll",
                                isInAdaptiveLayout: isInAdaptiveLayout
                            )
                            .listPlainItemNoInsets()

                            TogglePreference(
                                isEnabled: $hideReadPostsAutomatically,
                                title: "Hide Read Posts Automatically",
                                isInAdaptiveLayout: isInAdaptiveLayout
                            )
                            .listPlainItemNoInsets()
                            
                            if hideReadPostsAutomatically {
                                TogglePreference(
                                    isEnabled: $hideReadPostsAutomaticallyInSubreddits,
                                    title: "Hide Read Posts Automatically in Subreddits",
                                    isInAdaptiveLayout: isInAdaptiveLayout
                                )
                                .listPlainItemNoInsets()
                                
                                TogglePreference(
                                    isEnabled: $hideReadPostsAutomaticallyInUsers,
                                    title: "Hide Read Posts Automatically in Users",
                                    isInAdaptiveLayout: isInAdaptiveLayout
                                )
                                .listPlainItemNoInsets()
                                
                                TogglePreference(
                                    isEnabled: $hideReadPostsAutomaticallyInSearch,
                                    title: "Hide Read Posts Automatically in Search",
                                    isInAdaptiveLayout: isInAdaptiveLayout
                                )
                                .listPlainItemNoInsets()
                            }
                        }
                    }
                    .themedList()
                    .onChange(of: focusedField) { oldField, newField in
                        guard let field = newField else { return }
                        DispatchQueue.main.async {
                            withAnimation {
                                proxy.scrollTo(field, anchor: .center)
                            }
                        }
                    }
                }
                .animation(.easeInOut, value: saveReadPosts)
                .animation(.easeInOut, value: hideReadPostsAutomatically)
                
                KeyboardToolbar {
                    focusedField = nil
                }
            }
        }
        .themedNavigationBar()
        .addTitleToInlineNavigationBar("Post History")
    }
    
    private enum FieldType: Hashable {
        case historyLimit
    }
}
