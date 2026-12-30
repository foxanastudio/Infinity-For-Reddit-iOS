//
// SettingsView.swift
// Infinity for Reddit
//
// Created by joeylr2042 on 2024-12-04
//

import SwiftUI
import Swinject
import GRDB

struct SettingsView: View {
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var adaptiveNavigationSplitViewNavigationState: AdaptiveNavigationSplitViewNavigationState
    
    let isInAdaptiveLayout: Bool
    
    var body: some View {
        RootView {
            List {
                PreferenceEntryWithBackground(
                    title: "Notification",
                    icon: "bell",
                    top: true,
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.notification, SettingsViewNavigation.notification.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.notification)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Interface",
                    icon: "display",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.interface, SettingsViewNavigation.interface.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.interface)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Theme",
                    icon: "paintpalette",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.theme, SettingsViewNavigation.theme.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.theme)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Video",
                    icon: "video",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.video, SettingsViewNavigation.video.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.video)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Gestures & Buttons",
                    icon: "hand.point.up.left",
                    bottom: true,
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.gesturesAndButtons, SettingsViewNavigation.gesturesAndButtons.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.gesturesAndButtons)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Security",
                    icon: "lock.shield",
                    top: true,
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.security, SettingsViewNavigation.security.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.security)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Data Saving Mode",
                    icon: "dollarsign.bank.building",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.dataSavingMode, SettingsViewNavigation.dataSavingMode.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.dataSavingMode)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Proxy",
                    icon: "arrow.trianglehead.branch",
                    bottom: true,
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.proxy, SettingsViewNavigation.proxy.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.proxy)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Post History",
                    icon: "clock",
                    top: true,
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.postHistory, SettingsViewNavigation.postHistory.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.postHistory)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Content Sensitivity Filter",
                    icon: "figure.child.and.lock",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.contentSensitivityFilter, SettingsViewNavigation.contentSensitivityFilter.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.contentSensitivityFilter)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Post Filter",
                    icon: "line.3.horizontal.decrease.circle",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.postFilter(), SettingsViewNavigation.postFilter().navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.postFilter())
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Comment Filter",
                    icon: "line.3.horizontal.decrease.circle",
                    bottom: true,
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.commentFilter(), SettingsViewNavigation.commentFilter().navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.commentFilter())
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Sort Type",
                    icon: "arrow.up.arrow.down.circle",
                    top: true,
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.sortType, SettingsViewNavigation.sortType.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.sortType)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Miscellaneous",
                    icon: "gearshape.2",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.miscellaneous, SettingsViewNavigation.miscellaneous.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.miscellaneous)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Advanced",
                    icon: "wrench.and.screwdriver",
                    bottom: true,
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.advanced, SettingsViewNavigation.advanced.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.advanced)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Manage Subscription",
                    icon: "crown",
                    top: true,
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.manageSubscription, SettingsViewNavigation.manageSubscription.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.manageSubscription)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "About",
                    icon: "questionmark.circle",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    if isInAdaptiveLayout {
                        adaptiveNavigationSplitViewNavigationState.append(SettingsViewNavigation.about, SettingsViewNavigation.about.navigationBarTitle)
                    } else {
                        navigationManager.append(SettingsViewNavigation.about)
                    }
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Privacy Policy",
                    icon: "hand.raised.circle",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    navigationManager.openLink("https://foxanastudio.com/infinity-privacy")
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Terms of Use",
                    icon: "doc.text",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    navigationManager.openLink("https://www.apple.com/legal/internet-services/itunes/dev/stdeula")
                }
                .listPlainItemNoInsets()
                
                PreferenceEntryWithBackground(
                    title: "Reddit User Agreement",
                    icon: "text.document",
                    bottom: true,
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    navigationManager.openLink("https://www.redditinc.com/policies/user-agreement")
                }
                .listPlainItemNoInsets()
                .padding(.bottom, 16)
            }
            .themedList()
        }
        .themedNavigationBar()
        .addTitleToInlineNavigationBar("Settings")
    }
}
