//
// SubmitLinkPostView.swift
// Infinity for Reddit
//
// Created by joeylr2042 on 2025-08-21
        
import SwiftUI

struct SubmitLinkPostView: View {
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var snackbarManager: SnackbarManager
    
    @StateObject private var postSubmissionContextViewModel: PostSubmissionContextViewModel
    @StateObject private var submitLinkPostViewModel: SubmitLinkPostViewModel
    
    @FocusState private var markdownToolbarFocusedField: MarkdownFieldType?
    @FocusState private var focusedField: FieldType?
    
    @State private var contentTextViewCanFocus: Bool = true
    @State private var markdownToolbarHeight: CGFloat = 0
    @State private var titleSelectedRange: NSRange = NSRange(location: 0, length: 0)
    @State private var bodySelectedRange: NSRange = NSRange(location: 0, length: 0)
    @State private var showMarkdownPreview: Bool = false
    @State private var cursorPosition: CGPoint = .zero
    @State private var showNoSubredditAlert: Bool = false
    @State private var width: CGFloat = 0
    
    init() {
        _postSubmissionContextViewModel = StateObject(
            wrappedValue: PostSubmissionContextViewModel(ruleRepository: RuleRepository(), flairRepository: FlairRepository())
        )
        _submitLinkPostViewModel = StateObject(
            wrappedValue: SubmitLinkPostViewModel(submitPostRepository: SubmitPostRepository())
        )
    }
    
    var body: some View {
        RootView {
            VStack(spacing: 0) {
                if width >= LayoutConstants.minimumWidthForSplitView {
                    HStack(spacing: 0) {
                        ScrollView {
                            VStack(spacing: 0) {
                                PostSubmissionMetadataView(
                                    postSubmissionContextViewModel: postSubmissionContextViewModel,
                                    showBottomDivider: false,
                                    onAccountSelected: {
                                        submitLinkPostViewModel.selectedAccount = $0
                                    },
                                    onShowNoSubredditAlert: {
                                        showNoSubredditAlert = true
                                    }
                                )
                            }
                        }
                        .frame(maxWidth: .infinity)
                        
                        ZStack {
                            VStack(spacing: 0) {
                                ScrollView {
                                    VStack(spacing: 0) {
                                        ContentView(
                                            title: $submitLinkPostViewModel.title,
                                            urlString: $submitLinkPostViewModel.urlString,
                                            content: $submitLinkPostViewModel.content,
                                            bodySelectedRange: $bodySelectedRange,
                                            contentTextViewCanFocus: $contentTextViewCanFocus,
                                            focusedField: $focusedField
                                        ) {
                                            submitLinkPostViewModel.suggestTitle()
                                        }
                                    }
                                }
                                
                                Spacer()
                                    .frame(height: markdownToolbarHeight)
                            }
                            
                            MarkdownToolbar(
                                text: $submitLinkPostViewModel.content,
                                selectedRange: $bodySelectedRange,
                                toolbarHeight: $markdownToolbarHeight,
                                focusedField: $markdownToolbarFocusedField
                            )
                        }
                        .frame(maxWidth: .infinity)
                    }
                } else {
                    ZStack {
                        VStack(spacing: 0) {
                            ScrollView {
                                VStack(spacing: 0) {
                                    PostSubmissionMetadataView(
                                        postSubmissionContextViewModel: postSubmissionContextViewModel,
                                        showBottomDivider: false,
                                        onAccountSelected: {
                                            submitLinkPostViewModel.selectedAccount = $0
                                        },
                                        onShowNoSubredditAlert: {
                                            showNoSubredditAlert = true
                                        }
                                    )
                                    
                                    ContentView(
                                        title: $submitLinkPostViewModel.title,
                                        urlString: $submitLinkPostViewModel.urlString,
                                        content: $submitLinkPostViewModel.content,
                                        bodySelectedRange: $bodySelectedRange,
                                        contentTextViewCanFocus: $contentTextViewCanFocus,
                                        focusedField: $focusedField
                                    ) {
                                        submitLinkPostViewModel.suggestTitle()
                                    }
                                }
                            }
                            
                            Spacer()
                                .frame(height: markdownToolbarHeight)
                        }
                        
                        MarkdownToolbar(
                            text: $submitLinkPostViewModel.content,
                            selectedRange: $bodySelectedRange,
                            toolbarHeight: $markdownToolbarHeight,
                            focusedField: $markdownToolbarFocusedField
                        )
                    }
                }
                
                KeyboardToolbar {
                    contentTextViewCanFocus = false
                    markdownToolbarFocusedField = nil
                    focusedField = nil
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
            .background(
                GeometryReader { geo in
                    Color.clear
                        .onAppear {
                            width = geo.size.width
                        }
                        .onChange(of: geo.size.width) { oldValue, newValue in
                            width = newValue
                        }
                }
            )
        }
        .frame(maxHeight: .infinity)
        .themedNavigationBar()
        .addTitleToInlineNavigationBar("Link Post")
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    showMarkdownPreview = true
                } label: {
                    SwiftUI.Image(systemName: "eye")
                }
                
                Button {
                    submitLinkPostViewModel.submitPost(
                        subreddit: postSubmissionContextViewModel.selectedSubreddit,
                        flair: postSubmissionContextViewModel.selectedFlair,
                        isSpoiler: postSubmissionContextViewModel.isSpoiler,
                        isSensitive: postSubmissionContextViewModel.isSensitive,
                        receivePostReplyNotifications: postSubmissionContextViewModel.receivePostReplyNotification
                    )
                } label: {
                    SwiftUI.Image(systemName: "paperplane.fill")
                }
            }
        }
        .sheet(isPresented: $showMarkdownPreview) {
            MarkdownViewerSheet(markdown: submitLinkPostViewModel.content)
        }
        .onChange(of: submitLinkPostViewModel.submitPostTask) { _, newValue in
            if newValue != nil {
                snackbarManager.showSnackbar(
                    .info("Submitting. Please wait..."),
                    autoDismiss: false,
                    canDismissByGesture: false
                )
            }
        }
        .onChange(of: submitLinkPostViewModel.submittedPostId) { _, newValue in
            if let id = newValue {
                snackbarManager.dismiss()
                navigationManager.replaceCurrentScreen(
                    AppNavigation.postDetailsWithId(
                        postId: id,
                        isInListDetailView: false
                    )
                )
            }
        }
        .showErrorUsingSnackbar(submitLinkPostViewModel.$error)
        .overlay(
            CustomAlert<EmptyView>(
                title: "No Subreddit Selected",
                confirmButtonText: "OK",
                showDismissButton: false,
                isPresented: $showNoSubredditAlert
            )
        )
    }
}

private struct ContentView: View {
    @Binding var title: String
    @Binding var urlString: String
    @Binding var content: String
    @Binding var bodySelectedRange: NSRange
    @Binding var contentTextViewCanFocus: Bool
    let focusedField: FocusState<FieldType?>.Binding
    let suggestTitle: () -> Void
    
    var body: some View {
        HStack {
            CustomTextField(
                "Title",
                text: $title,
                keyboardType: .default,
                showBorder: false,
                fieldType: .title,
                focusedField: focusedField
            )
            .lineLimit(1...5)
            
            Button("Suggest Title") {
                suggestTitle()
            }
            .filledButton(elevate: false)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        
        CustomTextField(
            "URL",
            text: $urlString,
            singleLine: true,
            keyboardType: .URL,
            showBorder: false,
            fieldType: .url,
            focusedField: focusedField
        )
        .submitLabel(.done)
        .urlTextField()
        .padding(.horizontal, 16)
        .padding(.top, 16)
        
        MarkdownTextField(
            hint: "Content",
            text: $content,
            selectedRange: $bodySelectedRange,
            canFocus: $contentTextViewCanFocus,
            minHeight: 300
        )
        .contentShape(Rectangle())
        .padding(16)
    }
}

private enum FieldType: Hashable {
    case title, url
}
