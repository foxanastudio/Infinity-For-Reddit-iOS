//
// SubmitPollPostView.swift
// Infinity for Reddit
//
// Created by joeylr2042 on 2025-08-21
        
import SwiftUI
import PhotosUI
import MijickCamera

struct SubmitPollPostView: View {
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var snackbarManager: SnackbarManager
    @EnvironmentObject private var customThemeViewModel: CustomThemeViewModel
    
    @StateObject private var postSubmissionContextViewModel: PostSubmissionContextViewModel
    @StateObject private var submitPollPostViewModel: SubmitPollPostViewModel
    
    @FocusState private var markdownToolbarFocusedField: MarkdownFieldType?
    @FocusState private var focusedField: FieldType?

    @State private var contentTextViewCanFocus: Bool = true
    @State private var markdownToolbarHeight: CGFloat = 0
    @State private var titleSelectedRange: NSRange = NSRange(location: 0, length: 0)
    @State private var bodySelectedRange: NSRange = NSRange(location: 0, length: 0)
    @State private var showMarkdownPreview: Bool = false
    @State private var cursorPosition: CGPoint = .zero
    @State private var showEmbeddedImagesSheet: Bool = false
    @State private var showCamera: Bool = false
    @State private var showPhotoPicker: Bool = false
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var showNoSubredditAlert: Bool = false
    @State private var width: CGFloat = 0
    
    init() {
        _postSubmissionContextViewModel = StateObject(
            wrappedValue: PostSubmissionContextViewModel(ruleRepository: RuleRepository(), flairRepository: FlairRepository())
        )
        _submitPollPostViewModel = StateObject(
            wrappedValue: SubmitPollPostViewModel(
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
                                        submitPollPostViewModel.selectedAccount = $0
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
                                            title: $submitPollPostViewModel.title,
                                            content: $submitPollPostViewModel.content,
                                            bodySelectedRange: $bodySelectedRange,
                                            contentTextViewCanFocus: $contentTextViewCanFocus,
                                            focusedField: $focusedField,
                                            votingDuration: $submitPollPostViewModel.votingDuration,
                                            pollOptions: $submitPollPostViewModel.pollOptions
                                        )
                                    }
                                }
                                
                                Spacer()
                                    .frame(height: markdownToolbarHeight)
                            }
                            
                            MarkdownToolbar(
                                text: $submitPollPostViewModel.content,
                                selectedRange: $bodySelectedRange,
                                toolbarHeight: $markdownToolbarHeight,
                                focusedField: $markdownToolbarFocusedField,
                                enableImageUpload: true,
                                onImageUpload: {
                                    showEmbeddedImagesSheet = true
                                }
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
                                            submitPollPostViewModel.selectedAccount = $0
                                        },
                                        onShowNoSubredditAlert: {
                                            showNoSubredditAlert = true
                                        }
                                    )
                                    
                                    ContentView(
                                        title: $submitPollPostViewModel.title,
                                        content: $submitPollPostViewModel.content,
                                        bodySelectedRange: $bodySelectedRange,
                                        contentTextViewCanFocus: $contentTextViewCanFocus,
                                        focusedField: $focusedField,
                                        votingDuration: $submitPollPostViewModel.votingDuration,
                                        pollOptions: $submitPollPostViewModel.pollOptions
                                    )
                                }
                            }
                            
                            Spacer()
                                .frame(height: markdownToolbarHeight)
                        }
                        
                        MarkdownToolbar(
                            text: $submitPollPostViewModel.content,
                            selectedRange: $bodySelectedRange,
                            toolbarHeight: $markdownToolbarHeight,
                            focusedField: $markdownToolbarFocusedField,
                            enableImageUpload: true,
                            onImageUpload: {
                                showEmbeddedImagesSheet = true
                            }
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
        .addTitleToInlineNavigationBar("Poll Post")
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    showMarkdownPreview = true
                } label: {
                    SwiftUI.Image(systemName: "eye")
                }
                
                Button {
                    submitPollPostViewModel.submitPost(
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
            MarkdownViewerSheet(markdown: submitPollPostViewModel.content)
        }
        .sheet(isPresented: $showEmbeddedImagesSheet) {
            MarkdownEmbeddedImagesSheet(embeddedImages: $submitPollPostViewModel.embeddedImages, onCaptureImage: {
                showEmbeddedImagesSheet = false
                showCamera = true
            }, onSelectImage: {
                showEmbeddedImagesSheet = false
                showPhotoPicker = true
            }, onInsertImage: { uploadedImage, caption in
                showEmbeddedImagesSheet = false
                
                MarkdownUtils.insertImageOrGifIntoMarkdownString(
                    content: &submitPollPostViewModel.content,
                    selectedRange: &bodySelectedRange,
                    caption: caption,
                    imageOrGifId: uploadedImage.imageId ?? ""
                )
            })
        }
        .photosPicker(
            isPresented: $showPhotoPicker,
            selection: $selectedPhotoItem,
            matching: .images,
            photoLibrary: .shared()
        )
        .fullScreenCover(isPresented: $showCamera) {
            if Utils.checkCameraAvailability() {
                MCamera()
                    .onImageCaptured { capturedImage, controller in
                        submitPollPostViewModel.addEmbeddedImage(capturedImage)
                        controller.closeMCamera()
                        showEmbeddedImagesSheet = true
                    }
                    .setCloseMCameraAction {
                        showCamera = false
                    }
                    .setCameraOutputType(.photo)
                    .setAudioAvailability(false)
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
        .onChange(of: selectedPhotoItem) { _, newValue in
            guard let newValue else {
                return
            }
            
            showEmbeddedImagesSheet = true
            Task {
                if let imageData = try? await newValue.loadTransferable(type: Data.self),
                   let image = UIImage(data: imageData) {
                    printInDebugOnly(Utils.isGIF(imageData: imageData))
                    submitPollPostViewModel.addEmbeddedImage(image)
                } else {
                    // Error handling
                }
                
                self.selectedPhotoItem = nil
            }
        }
        .onChange(of: submitPollPostViewModel.submitPostTask) { _, newValue in
            if newValue != nil {
                snackbarManager.showSnackbar(
                    .info("Submitting. Please wait..."),
                    autoDismiss: false,
                    canDismissByGesture: false
                )
            }
        }
        .onChange(of: submitPollPostViewModel.submittedPostUrlString) { _, newValue in
            if let urlString = newValue {
                snackbarManager.dismiss()
                navigationManager.replaceCurrentScreen(urlString)
            }
        }
        .showErrorUsingSnackbar(submitPollPostViewModel.$error)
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
    @Binding var content: String
    @Binding var bodySelectedRange: NSRange
    @Binding var contentTextViewCanFocus: Bool
    let focusedField: FocusState<FieldType?>.Binding
    @Binding var votingDuration: Int
    @Binding var pollOptions: [String]
    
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
        
        MarkdownTextField(
            hint: "Content",
            text: $content,
            selectedRange: $bodySelectedRange,
            canFocus: $contentTextViewCanFocus
        )
        .contentShape(Rectangle())
        .padding(16)
        
        CustomDivider()
        
        Menu {
            ForEach(1..<8, id: \.self) { index in
                Button(index == 1 ? "1 day" : "\(index) days") {
                    votingDuration = index
                }
            }
        } label: {
            HStack(spacing: 8) {
                RowText("Voting Duration: \(votingDuration) \(votingDuration > 1 ? "days" : "day")")
                    .primaryText()
                
                SwiftUI.Image(systemName: "chevron.down")
                    .primaryIcon()
            }
            .padding(.horizontal, 16)
        }
        .padding(.top, 16)
        
        VStack(alignment: .leading, spacing: 8) {
            ForEach(0..<6, id: \.self) { index in
                let placeholder = index < 2
                ? "Option \(index + 1) (Required)"
                : "Option \(index + 1)"
                
                CustomTextField(
                    placeholder,
                    text: $pollOptions[index],
                    singleLine: true,
                    keyboardType: .default,
                    showBorder: false,
                    fieldType: .option(index),
                    focusedField: focusedField
                )
                .submitLabel(.done)
                .padding(.horizontal, 16)
                .padding(.top, 16)
            }
        }
    }
}

private enum FieldType: Hashable {
    case title
    case option(Int)
}
