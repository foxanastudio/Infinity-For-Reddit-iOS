//
// SubmitVideoPostView.swift
// Infinity for Reddit
//
// Created by joeylr2042 on 2025-08-21

import SwiftUI
import MijickCamera
import PhotosUI
import AVKit

struct SubmitVideoPostView: View {
    @EnvironmentObject private var snackbarManager: SnackbarManager
    
    @Environment(\.dismiss) var dismiss
    
    @StateObject private var postSubmissionContextViewModel: PostSubmissionContextViewModel
    @StateObject private var submitVideoPostViewModel: SubmitVideoPostViewModel
    
    @FocusState private var markdownToolbarFocusedField: MarkdownFieldType?
    @FocusState private var focusedField: FieldType?
    
    @State private var contentTextViewCanFocus: Bool = true
    @State private var markdownToolbarHeight: CGFloat = 0
    @State private var titleSelectedRange: NSRange = NSRange(location: 0, length: 0)
    @State private var bodySelectedRange: NSRange = NSRange(location: 0, length: 0)
    @State private var showMarkdownPreview: Bool = false
    @State private var showCamera: Bool = false
    @State private var showVideoPicker: Bool = false
    @State private var selectedVideoItem: PhotosPickerItem? = nil
    @State private var processingVideoTask: Task<Void, Never>? = nil
    @State private var showNoSubredditAlert: Bool = false
    @State private var width: CGFloat = 0
    
    init() {
        _postSubmissionContextViewModel = StateObject(
            wrappedValue: PostSubmissionContextViewModel(ruleRepository: RuleRepository(), flairRepository: FlairRepository())
        )
        _submitVideoPostViewModel = StateObject(
            wrappedValue: SubmitVideoPostViewModel(
                submitPostRepository: SubmitPostRepository(),
                mediaUploadRepository: MediaUploadRepository()
            )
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
                                        submitVideoPostViewModel.selectedAccount = $0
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
                                            title: $submitVideoPostViewModel.title,
                                            content: $submitVideoPostViewModel.content,
                                            bodySelectedRange: $bodySelectedRange,
                                            contentTextViewCanFocus: $contentTextViewCanFocus,
                                            focusedField: $focusedField,
                                            processingVideoTask: $processingVideoTask,
                                            videoURL: submitVideoPostViewModel.videoURL,
                                            clearVideo: {
                                                submitVideoPostViewModel.clearVideo()
                                            },
                                            onCameraTap: {
                                                showCamera = true
                                            },
                                            onPhotoPickerTap: {
                                                showVideoPicker = true
                                            }
                                        )
                                    }
                                }
                                
                                Spacer()
                                    .frame(height: markdownToolbarHeight)
                            }
                            
                            MarkdownToolbar(
                                text: $submitVideoPostViewModel.content,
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
                                        showBottomDivider: true,
                                        onAccountSelected: {
                                            submitVideoPostViewModel.selectedAccount = $0
                                        },
                                        onShowNoSubredditAlert: {
                                            showNoSubredditAlert = true
                                        }
                                    )
                                    
                                    ContentView(
                                        title: $submitVideoPostViewModel.title,
                                        content: $submitVideoPostViewModel.content,
                                        bodySelectedRange: $bodySelectedRange,
                                        contentTextViewCanFocus: $contentTextViewCanFocus,
                                        focusedField: $focusedField,
                                        processingVideoTask: $processingVideoTask,
                                        videoURL: submitVideoPostViewModel.videoURL,
                                        clearVideo: {
                                            submitVideoPostViewModel.clearVideo()
                                        },
                                        onCameraTap: {
                                            showCamera = true
                                        },
                                        onPhotoPickerTap: {
                                            showVideoPicker = true
                                        }
                                    )
                                }
                            }
                            
                            Spacer()
                                .frame(height: markdownToolbarHeight)
                        }
                        
                        MarkdownToolbar(
                            text: $submitVideoPostViewModel.content,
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
        .addTitleToInlineNavigationBar("Video Post")
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    showMarkdownPreview = true
                } label: {
                    SwiftUI.Image(systemName: "eye")
                }
                
                Button {
                    guard processingVideoTask == nil else {
                        submitVideoPostViewModel.error = PostSubmissionError.videoStillBeingProcessedError
                        return
                    }
                    
                    submitVideoPostViewModel.submitPost(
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
            MarkdownViewerSheet(markdown: submitVideoPostViewModel.content)
        }
        .photosPicker(
            isPresented: $showVideoPicker,
            selection: $selectedVideoItem,
            matching: .videos,
            photoLibrary: .shared()
        )
        .onChange(of: selectedVideoItem) { _, newValue in
            guard let newValue else {
                return
            }
            
            processingVideoTask?.cancel()
            processingVideoTask = Task {
                await submitVideoPostViewModel.processVideo(videoItem: newValue)
                self.selectedVideoItem = nil
                self.processingVideoTask = nil
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            if Utils.checkCameraAvailability() {
                MCamera()
                    .onVideoCaptured { videoURL, controller in
                        processingVideoTask?.cancel()
                        processingVideoTask = Task {
                            await submitVideoPostViewModel.setCapturedVideo(url: videoURL)
                            self.processingVideoTask = nil
                        }
                        
                        controller.closeMCamera()
                    }
                    .setCloseMCameraAction {
                        showCamera = false
                    }
                    .setCameraOutputType(.video)
                    .setAudioAvailability(true)
                    .setCameraScreen { cameraManager, id, closeMCameraAction in
                        DefaultCameraScreen(
                            cameraManager: cameraManager,
                            namespace: id,
                            closeMCameraAction: closeMCameraAction
                        ).cameraOutputSwitchAllowed(false)
                    }
                    .startSession()
            } else {
                VStack {
                    Text("Camera not available")
                        .padding(.bottom, 60)
                        .customFont()
                    
                    Button("Close") {
                        showCamera = false
                    }
                    .filledButton(elevate: false)
                }
            }
        }
        .onChange(of: submitVideoPostViewModel.submitPostTask) { _, newValue in
            if newValue != nil {
                snackbarManager.showSnackbar(
                    .info("Submitting. Please wait..."),
                    autoDismiss: false,
                    canDismissByGesture: false
                )
            }
        }
        .onChange(of: submitVideoPostViewModel.postSubmittedFlag) { _, newValue in
            if newValue {
                snackbarManager.showSnackbar(.info("Post submitted successfully. Your video is being processed."))
                dismiss()
            }
        }
        .showErrorUsingSnackbar(submitVideoPostViewModel.$error)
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

private struct SelectVideoToolbar: View {
    @EnvironmentObject private var customThemeViewModel: CustomThemeViewModel
    
    let onCameraTap: () -> Void
    let onPhotoPickerTap: () -> Void
    
    let buttonSize: CGFloat = 24
    
    var body: some View {
        HStack(spacing: 32) {
            Button {
                onCameraTap()
            } label: {
                SwiftUI.Image(systemName: "camera.fill")
                    .font(.system(size: buttonSize))
                    .foregroundColor(.white)
                    .padding(16)
                    .background(Circle().fill(Color(hex: customThemeViewModel.currentCustomTheme.colorAccent)))
            }
            
            Button {
                onPhotoPickerTap()
            } label: {
                SwiftUI.Image(systemName: "photo.fill.on.rectangle.fill")
                    .font(.system(size: buttonSize))
                    .foregroundColor(.white)
                    .padding(16)
                    .background(Circle().fill(Color(hex: customThemeViewModel.currentCustomTheme.colorAccent)))
            }
        }
        .padding(16)
    }
}

private struct ContentView: View {
    @Binding var title: String
    @Binding var content: String
    @Binding var bodySelectedRange: NSRange
    @Binding var contentTextViewCanFocus: Bool
    let focusedField: FocusState<FieldType?>.Binding
    @Binding var processingVideoTask: Task<Void, Never>?
    let videoURL: URL?
    let clearVideo: () -> Void
    let onCameraTap: () -> Void
    let onPhotoPickerTap: () -> Void
    
    var body: some View {
        CustomTextField(
            "Title",
            text: $title,
            keyboardType: .default,
            showBorder: false,
            fieldType: .title,
            focusedField: focusedField
        )
        .lineLimit(1...5)
        .padding(.horizontal, 16)
        .padding(.top, 16)

        MarkdownTextField(hint: "Content", text: $content, selectedRange: $bodySelectedRange, canFocus: $contentTextViewCanFocus, minHeight: 100)
            .contentShape(Rectangle())
            .padding(16)
        
        if let videoURL {
            VStack (spacing: 16) {
                Button(action: {
                    clearVideo()
                }) {
                    Text("Select again")
                        .colorAccentText()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                InlineVideoPlayerWithSelfContainedViewModel(videoURL: videoURL, aspectRatio: nil, muteVideo: true, isSensitive: false)
                    .frame(maxWidth: .infinity)
                    .frame(height: 400)
                    .cornerRadius(8)
            }
            .padding(.horizontal, 16)
        } else {
            if processingVideoTask == nil {
                SelectVideoToolbar(
                    onCameraTap: onCameraTap,
                    onPhotoPickerTap: onPhotoPickerTap
                )
                .frame(maxWidth: .infinity)
            } else {
                ProgressIndicator()
                    .padding(.top, 100)
            }
        }
    }
}

private enum FieldType: Hashable {
    case title
}
