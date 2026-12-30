//
// ThemeSettingsView.swift
// Infinity for Reddit
//
// Created by joeylr2042 on 2024-12-04
//

import SwiftUI
import Swinject
import GRDB

struct CustomThemeSettingsView: View {
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var customThemeViewModel: CustomThemeViewModel
    @EnvironmentObject private var snackbarManager: SnackbarManager
    @EnvironmentObject private var adaptiveNavigationSplitViewNavigationState: AdaptiveNavigationSplitViewNavigationState
    
    @AppStorage(CustomThemeUserDefaultsUtils.themeKey, store: .theme) private var theme: Int = CustomThemeUserDefaultsUtils.themeDeviceDefault
    @AppStorage(CustomThemeUserDefaultsUtils.amoledDarkKey, store: .theme) private var amoledDark: Bool = false
    
    @State private var showCreateThemeSheet: Bool = false
    
    let isInAdaptiveLayout: Bool
    
    var body: some View {
        RootView {
            List {
                PickerPreference(
                    selectedIndex: $theme,
                    items: CustomThemeUserDefaultsUtils.themeOptions,
                    title: "Theme",
                    icon: "paintbrush.fill",
                    isInAdaptiveLayout: isInAdaptiveLayout
                )
                .listPlainItemNoInsets()
                
                TogglePreference(
                    isEnabled: $amoledDark,
                    title: "Amoled Dark",
                    icon: "moon.fill",
                    isInAdaptiveLayout: isInAdaptiveLayout
                )
                .listPlainItemNoInsets()

                CustomListSection(
                    "Customization",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    PreferenceEntry(
                        title: "Light Theme",
                        subtitle: customThemeViewModel.currentLightCustomTheme?.name ?? "Indigo",
                        icon: "sun.max",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    ) {
                        if isInAdaptiveLayout {
                            adaptiveNavigationSplitViewNavigationState.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentLightCustomTheme?.id, predefindCustomThemeName: "Indigo"), CustomThemeSettingsViewNavigation.customizeCustomTheme().navigationBarTitle)
                        } else {
                            navigationManager.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentLightCustomTheme?.id, predefindCustomThemeName: "Indigo"))
                        }
                    }
                    .listPlainItemNoInsets()
                    
                    PreferenceEntry(
                        title: "Dark Theme",
                        subtitle: customThemeViewModel.currentDarkCustomTheme?.name ?? "Indigo Dark",
                        icon: "moon",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    ) {
                        if isInAdaptiveLayout {
                            adaptiveNavigationSplitViewNavigationState.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentDarkCustomTheme?.id, predefindCustomThemeName: "Indigo Dark"), CustomThemeSettingsViewNavigation.customizeCustomTheme().navigationBarTitle)
                        } else {
                            navigationManager.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentDarkCustomTheme?.id, predefindCustomThemeName: "Indigo Dark"))
                        }
                    }
                    .listPlainItemNoInsets()
                    
                    PreferenceEntry(
                        title: "Amoled Theme",
                        subtitle: customThemeViewModel.currentAmoledCustomTheme?.name ?? "Indigo Amoled",
                        icon: "moon",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    ) {
                        if isInAdaptiveLayout {
                            adaptiveNavigationSplitViewNavigationState.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentAmoledCustomTheme?.id, predefindCustomThemeName: "Indigo Amoled"), CustomThemeSettingsViewNavigation.customizeCustomTheme().navigationBarTitle)
                        } else {
                            navigationManager.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentAmoledCustomTheme?.id, predefindCustomThemeName: "Indigo Amoled"))
                        }
                    }
                    .listPlainItemNoInsets()
                    
                    PreferenceEntry(
                        title: "Manage Themes",
                        icon: "pencil",
                        isInAdaptiveLayout: isInAdaptiveLayout
                    ) {
                        if isInAdaptiveLayout {
                            adaptiveNavigationSplitViewNavigationState.append(CustomThemeSettingsViewNavigation.customThemeListing, CustomThemeSettingsViewNavigation.customThemeListing.navigationBarTitle)
                        } else {
                            navigationManager.append(CustomThemeSettingsViewNavigation.customThemeListing)
                        }
                    }
                    .listPlainItemNoInsets()
                }
                
                CustomListSection(
                    "Predefined Themes",
                    isInAdaptiveLayout: isInAdaptiveLayout
                ) {
                    ForEach(CustomTheme.predefinedCustomThemes, id: \.self.name) { customTheme in
                        ThemeListItem(
                            themeName: customTheme.name,
                            primaryColor: Color(hex: customTheme.colorPrimary),
                            isInAdaptiveLayout: isInAdaptiveLayout
                        ) {
                            if isInAdaptiveLayout {
                                adaptiveNavigationSplitViewNavigationState.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(predefindCustomThemeName: customTheme.name), CustomThemeSettingsViewNavigation.customizeCustomTheme().navigationBarTitle)
                            } else {
                                navigationManager.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(predefindCustomThemeName: customTheme.name))
                            }
                        }
                        .listPlainItemNoInsets()
                    }
                }
            }
            .themedList()
        }
        .themedNavigationBar()
        .addTitleToInlineNavigationBar("Theme")
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    showCreateThemeSheet = true
                } label: {
                    SwiftUI.Image(systemName: "plus")
                }
            }
        }
        .onChange(of: theme) { oldValue, newValue in
            customThemeViewModel.setThemeType(newValue)
        }
        .onChange(of: amoledDark) { oldValue, newValue in
            customThemeViewModel.setAmoledDark(newValue)
        }
        .wrapContentSheet(isPresented: $showCreateThemeSheet) {
            CreateThemeSheet(onCreateLightTheme: {
                if isInAdaptiveLayout {
                    adaptiveNavigationSplitViewNavigationState.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentLightCustomTheme?.id, predefindCustomThemeName: "Indigo"), CustomThemeSettingsViewNavigation.customizeCustomTheme().navigationBarTitle)
                } else {
                    navigationManager.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentLightCustomTheme?.id, predefindCustomThemeName: "Indigo"))
                }
            }, onCreateDarkTheme: {
                if isInAdaptiveLayout {
                    adaptiveNavigationSplitViewNavigationState.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentDarkCustomTheme?.id, predefindCustomThemeName: "Indigo Dark"), CustomThemeSettingsViewNavigation.customizeCustomTheme().navigationBarTitle)
                } else {
                    navigationManager.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentDarkCustomTheme?.id, predefindCustomThemeName: "Indigo Dark"))
                }
            }, onCreateAmoledTheme: {
                if isInAdaptiveLayout {
                    adaptiveNavigationSplitViewNavigationState.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentAmoledCustomTheme?.id, predefindCustomThemeName: "Indigo Amoled"), CustomThemeSettingsViewNavigation.customizeCustomTheme().navigationBarTitle)
                } else {
                    navigationManager.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(customThemeId: customThemeViewModel.currentAmoledCustomTheme?.id, predefindCustomThemeName: "Indigo Amoled"))
                }
            }, onImportTheme: {
                if let clipboardText = UIPasteboard.general.string {
                    do {
                        let customTheme = try CustomTheme.fromJSON(clipboardText)
                        if isInAdaptiveLayout {
                            adaptiveNavigationSplitViewNavigationState.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(importedCustomTheme: customTheme), CustomThemeSettingsViewNavigation.customizeCustomTheme().navigationBarTitle)
                        } else {
                            navigationManager.append(CustomThemeSettingsViewNavigation.customizeCustomTheme(importedCustomTheme: customTheme))
                        }
                    } catch {
                        snackbarManager.showSnackbar(.info("The copied content isn’t in the right format."))
                    }
                } else {
                    snackbarManager.showSnackbar(.info("The copied content isn’t in the right format."))
                }
            })
        }
    }
}
