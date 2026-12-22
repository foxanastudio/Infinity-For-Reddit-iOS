//
//  UserDetailsView.swift
//  Infinity for Reddit
//
//  Created by joeylr2042 on 2025-02-08.
//

import SwiftUI
import SDWebImageSwiftUI
import MarkdownUI

struct UserDetailsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var accountViewModel: AccountViewModel
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var themeViewModel: CustomThemeViewModel
    @EnvironmentObject private var navigationBarMenuManager: NavigationBarMenuManager
    @EnvironmentObject private var snackbarManager: SnackbarManager
    
    @StateObject var userDetailsViewModel : UserDetailsViewModel
    
    @State private var navigationBarMenuKey: UUID?
    @State private var selectedTab = 0
    @State private var isCurrentUserProfile: Bool = true
    @State private var isUserInfoVisible: Bool = true
    @State private var pauseLazyModeFlag: Bool = false
    @State private var blockUserAlertIsPresented: Bool = false
    
    private let userIconSize: CGFloat = 80
    
    private var navigationTitleText: String {
        "u/\(userDetailsViewModel.userData?.name ?? userDetailsViewModel.username)"
    }
    
    init(username: String) {
        _userDetailsViewModel = StateObject(
            wrappedValue: UserDetailsViewModel(
                username: username,
                userDetailsRepository: UserDetailsRepository()
            )
        )
    }
    
    var body: some View {
        RootView {
            GeometryReader { proxy in
                VStack(spacing: 0) {
                    if isUserInfoVisible {
                        ScrollView {
                            VStack(spacing: 0) {
                                CustomWebImage(
                                    proxy.size.height < 500 ? nil : userDetailsViewModel.userData?.banner,
                                    width: proxy.size.width,
                                    height: 150,
                                    handleImageTapGesture: false,
                                    centerCrop: true,
                                    fallbackView: {
                                        if #available(iOS 26, *) {
                                            Color.clear
                                                .frame(height: proxy.safeAreaInsets.top)
                                        } else {
                                            Color(hex: themeViewModel.currentCustomTheme.colorPrimary)
                                                .frame(height: proxy.safeAreaInsets.top)
                                        }
                                    }
                                )
                                
                                HStack(spacing: 0) {
                                    CustomWebImage(
                                        userDetailsViewModel.userData?.iconUrl,
                                        width: userIconSize,
                                        height: userIconSize,
                                        circleClipped: true,
                                        handleImageTapGesture: false,
                                        fallbackView: {
                                            InitialLetterAvatarImageFallbackView(name: userDetailsViewModel.userData?.name ?? "", size: userIconSize)
                                        }
                                    )
                                    
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("u/\(userDetailsViewModel.userData?.name ?? userDetailsViewModel.username)")
                                            .username()
                                        
                                        Button(userDetailsViewModel.userData?.isSubscribed ?? false ? "Followed" : "Follow") {
                                            userDetailsViewModel.toggleFollowUser()
                                        }
                                        .subscribeButton(isSubscribed: userDetailsViewModel.userData?.isSubscribed ?? false)
                                    }
                                    .padding(.horizontal, 16)
                                    
                                    Spacer()
                                }
                                .padding(16)
                                
                                HStack {
                                    Text("Karma: \(userDetailsViewModel.userData?.totalKarma ?? 0)")
                                        .primaryText()
                                    
                                    Spacer()
                                    
                                    Text("Cake day: \(Utils.getFormattedCakeDay(userDetailsViewModel.userData?.cakeday ?? 0))")
                                        .primaryText()
                                        .padding(.leading, 20)
                                }
                                .padding(.bottom, 16)
                                .padding(.horizontal, 16)
                                
                                if let description = userDetailsViewModel.userData?.description, !description.isEmpty {
                                    Markdown(description)
                                        .themedMarkdown()
                                        .padding(.horizontal, 16)
                                        .padding(.bottom, 16)
                                        .markdownLinkHandler { url in
                                            navigationManager.openLink(url)
                                        }
                                }
                            }
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .animation(.easeInOut, value: isUserInfoVisible)
                        }
                        .frame(maxHeight: getScreenHeight(proxy) / 2)
                        .fixedSize(horizontal: false, vertical: true)
                        .modify {
                            if #available(iOS 26, *) {
                                $0.scrollEdgeEffectHidden(true, for: .top)
                            } else {
                                $0
                            }
                        }
                    } else {
                        Spacer()
                            .frame(height: proxy.safeAreaInsets.top)
                            .transition(.move(edge: .bottom))
                            .animation(.easeInOut, value: isUserInfoVisible)
                    }
                    
                    SegmentedPicker(
                        selectedValue: $selectedTab,
                        values: ["Posts", "Comments"]
                    )
                    .padding(4)
                    
                    ZStack {
                        PostListingAdaptiveView(
                            postListingMetadata: PostListingMetadata(
                                postListingType:.user(username: userDetailsViewModel.username, userWhere: .submitted),
                                pathComponents: ["username": "\(userDetailsViewModel.username)"],
                                queries: nil,
                                params: nil
                            ),
                            handleToolbarMenu: isIpad(),
                            pauseLazyModeExternalFlag: pauseLazyModeFlag,
                            onStartLazyMode: {
                                if isUserInfoVisible {
                                    withAnimation {
                                        isUserInfoVisible = false
                                    }
                                }
                            },
                            onScroll: {
                                if isUserInfoVisible {
                                    withAnimation {
                                        isUserInfoVisible = false
                                    }
                                }
                            },
                            isPresented: selectedTab == 0
                        )
                        .opacity(selectedTab == 0 ? 1 : 0)
                        .allowsHitTesting(selectedTab == 0)
                        
                        CommentListingView(
                            commentListingMetadata: CommentListingMetadata(
                                commentListingType:.user(username: userDetailsViewModel.username),
                                pathComponents: ["username": "\(userDetailsViewModel.username)"],
                                queries: nil
                            ),
                            isPresented: selectedTab == 1,
                            onScroll: {
                                if isUserInfoVisible {
                                    withAnimation {
                                        isUserInfoVisible = false
                                    }
                                }
                            }
                        )
                        .opacity(selectedTab == 1 ? 1 : 0)
                        .allowsHitTesting(selectedTab == 1)
                    }
                }
                .edgesIgnoringSafeArea(.top)
                .modify {
                    if #available(iOS 26, *) {
                        $0
                    } else {
                        $0.overlay(alignment: .top) {
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(
                                            colors: [
                                                Color(hex: themeViewModel.currentCustomTheme.colorPrimary),
                                                isUserInfoVisible ? .clear : Color(hex: themeViewModel.currentCustomTheme.colorPrimary)
                                            ]
                                        ),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(height: proxy.safeAreaInsets.top)
                                .ignoresSafeArea()
                        }
                    }
                }
                .onChange(of: proxy.size) { _, newValue in
                    if getScreenHeight(proxy) < 500 {
                        isUserInfoVisible = false
                    }
                }
            }
        }
        .task {
            if userDetailsViewModel.userData == nil {
                await userDetailsViewModel.fetchUserDetails()
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationTitle(navigationTitleText)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 4) {
                    Text(navigationTitleText)
                        .navigationBarPrimaryText()
                    
                    SwiftUI.Image(systemName: "chevron.down.circle")
                        .resizable()
                        .frame(width: 16, height: 16)
                        .navigationBarPrimaryText()
                        .rotationEffect(.degrees(isUserInfoVisible ? 180 : 0))
                }
                .modify {
                    if #available(iOS 26, *) {
                        $0.navigationBarTitleGlassEffect()
                    } else {
                        $0
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation {
                        isUserInfoVisible.toggle()
                    }
                }
            }
            
            if !isIpad() {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationBarMenu()
                }
            }
        }
        .onAppear {
            if let key = navigationBarMenuKey {
                navigationBarMenuManager.pop(key: key)
            }
            navigationBarMenuKey = navigationBarMenuManager.push([
                NavigationBarMenuItem(title: "Add to Post Filter") {
                    navigationManager.append(SettingsViewNavigation.postFilter(userToBeAdded: userDetailsViewModel.userData?.name ?? userDetailsViewModel.username))
                },
                
                NavigationBarMenuItem(title: "Send Message") {
                    navigationManager.append(AppNavigation.sendChatMessage(recipient: userDetailsViewModel.userData?.name ?? userDetailsViewModel.username))
                },
                
                NavigationBarMenuItem(title: "Block User") {
                    guard !AccountViewModel.shared.account.isAnonymous() else {
                        snackbarManager.showSnackbar(.info("Blocking users requires login. Filter this user’s content locally instead."))
                        navigationManager.append(SettingsViewNavigation.postFilter(postToBeAdded: nil, subredditToBeAdded: nil, userToBeAdded: userDetailsViewModel.username))
                        return
                    }
                    
                    guard (userDetailsViewModel.userData?.name ?? userDetailsViewModel.username).lowercased() != accountViewModel.account.username.lowercased() else {
                        snackbarManager.showSnackbar(.info("You can't block yourself."))
                        return
                    }
                    
                    blockUserAlertIsPresented = true
                },
                
                NavigationBarMenuItem(title: "Report") {
                    navigationManager.openLink("https://www.reddit.com/report")
                }
            ])
        }
        .onDisappear {
            guard let navigationBarMenuKey else {
                return
            }
            navigationBarMenuManager.pop(key: navigationBarMenuKey)
        }
        .showErrorUsingSnackbar(userDetailsViewModel.$error)
        .onChange(of: userDetailsViewModel.userBlockedFlag) { _, userBlockedFlag in
            // We don't care about the Bool value
            snackbarManager.showSnackbar(.info("User blocked. Refresh to remove their content across the app."))
            dismiss()
        }
        .overlay(
            CustomAlert(
                title: "Block \(userDetailsViewModel.username)?",
                buttonStyle: .warning,
                isPresented: $blockUserAlertIsPresented
            ) {
                EmptyView()
            } onConfirm: {
                userDetailsViewModel.blockUser()
            }
        )
    }
    
    func getScreenHeight(_ proxy: GeometryProxy) -> CGFloat {
        return proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
    }
}
