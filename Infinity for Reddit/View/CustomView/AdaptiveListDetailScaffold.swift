//
//  AdaptiveListDetailScaffold.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-18.
//

import SwiftUI

struct AdaptiveListDetailScaffold<
    Item: Hashable & Identifiable,
    ListContent: View,
    DetailContent: View,
    EmptyDetailView: View
>: View {
    @EnvironmentObject private var snackbarManager: SnackbarManager
    
    @Binding private var selection: Item?
    
//    @State private var canGoBack: Bool = false
//    @State private var relockCanGoBackTask: Task<Void, Never>?

    private let expandedWidth: CGFloat
    private let listWidth: CGFloat

    private let list: (Binding<Item?>) -> ListContent

    // item, isCompact, onBack
    private let detail: (
        Item,
        Bool,
        @escaping () -> Void
    ) -> DetailContent
    
    private let emptyDetailView: () -> EmptyDetailView

    init(
        selection: Binding<Item?>,
        expandedWidth: CGFloat = LayoutConstants.minimumWidthForSplitView,
        listWidth: CGFloat = 320,
        @ViewBuilder list: @escaping (Binding<Item?>) -> ListContent,
        @ViewBuilder detail: @escaping (
            Item,
            Bool,
            @escaping () -> Void
        ) -> DetailContent,
        @ViewBuilder emptyDetailView: @escaping () -> EmptyDetailView
    ) {
        self._selection = selection
        self.expandedWidth = expandedWidth
        self.listWidth = listWidth
        self.list = list
        self.detail = detail
        self.emptyDetailView = emptyDetailView
    }
    
    private var detailAnimation: Animation {
        .snappy(duration: 0.34, extraBounce: 0.04)
    }

    var body: some View {
        GeometryReader { proxy in
            let isExpanded = proxy.size.width >= expandedWidth
            let detailIsVisibleInCompactMode = !isExpanded && selection != nil

            let layout: AnyLayout = isExpanded
                ? AnyLayout(HStackLayout(spacing: 16))
                : AnyLayout(ZStackLayout(alignment: .leading))

            layout {
                list($selection)
                    //.frame(width: isExpanded ? listWidth : nil)
                    //.frame(maxWidth: isExpanded ? nil : .infinity, maxHeight: .infinity)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .offset(x: detailIsVisibleInCompactMode ? -48 : 0)
                    .scaleEffect(detailIsVisibleInCompactMode ? 0.97 : 1.0, anchor: .center)
                    .opacity(!detailIsVisibleInCompactMode ? 1 : 0)
                    .allowsHitTesting(!detailIsVisibleInCompactMode)
                    .accessibilityHidden(detailIsVisibleInCompactMode)

                Group {
                    if let selection {
                        detail(
                            selection,
                            !isExpanded,
                            {
                                withAnimation {
                                    self.selection = nil
                                }
                            }
                        )
                        .id(selection.id)
                        .transition(.asymmetric(
                            insertion: .opacity,
                            removal: .opacity
                        ))
                    } else if isExpanded {
                        emptyDetailView()
                            .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(x: !isExpanded && selection == nil ? 320 : 0)
                .opacity(isExpanded || selection != nil ? 1 : 0)
                .allowsHitTesting(isExpanded || selection != nil)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationBarBackButtonHidden(detailIsVisibleInCompactMode)
            .toolbar {
                if detailIsVisibleInCompactMode {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            selection = nil
                        } label: {
                            SwiftUI.Image(systemName: "chevron.backward")
                                .navigationBarImage()
                        }
                    }
                }
            }
            .animation(detailAnimation, value: selection?.id)
            .animation(detailAnimation, value: isExpanded)
//            .background {
//                PopGestureInterceptor {
//                    if isExpanded || selection == nil {
//                        snackbarManager.dismiss()
//                        return true
//                    }
//                    
//                    if canGoBack {
//                        snackbarManager.dismiss()
//                        relockCanGoBackTask?.cancel()
//                        relockCanGoBackTask = nil
//                        selection = nil
//                        return false
//                    }
//                    
//                    snackbarManager.showSnackbar(.info("Press again to go back"), autoDismiss: false)
//                    
//                    if relockCanGoBackTask == nil {
//                        relockCanGoBackTask = Task {
//                            try? await Task.sleep(for: .seconds(0.3))
//                            
//                            canGoBack = true
//                            
//                            try? await Task.sleep(for: .seconds(1))
//                            
//                            canGoBack = false
//                            snackbarManager.dismiss()
//                            
//                            relockCanGoBackTask = nil
//                        }
//                    }
//                    
//                    return false
//                }
//            }
        }
    }
}

//struct PopGestureInterceptor: UIViewControllerRepresentable {
//
//    var onBackAttempt: () -> Bool
//
//    class Coordinator: NSObject, UIGestureRecognizerDelegate {
//
//        var onBackAttempt: (() -> Bool)?
//
//        weak var edgeGesture: UIGestureRecognizer?
//        weak var contentGesture: UIGestureRecognizer?
//
//        weak var previousEdgeDelegate: (any UIGestureRecognizerDelegate)?
//        weak var previousContentDelegate: (any UIGestureRecognizerDelegate)?
//
//        func gestureRecognizerShouldBegin(
//            _ gestureRecognizer: UIGestureRecognizer
//        ) -> Bool {
//
//            if gestureRecognizer === edgeGesture ||
//               gestureRecognizer === contentGesture {
//
//                return onBackAttempt?() ?? true
//            }
//
//            return true
//        }
//    }
//
//    func makeCoordinator() -> Coordinator {
//        let coordinator = Coordinator()
//        coordinator.onBackAttempt = onBackAttempt
//        return coordinator
//    }
//
//    func makeUIViewController(
//        context: Context
//    ) -> UIViewController {
//        UIViewController()
//    }
//
//    func updateUIViewController(
//        _ controller: UIViewController,
//        context: Context
//    ) {
//        DispatchQueue.main.async {
//            guard let nav = controller.navigationController,
//                  let edge = nav.interactivePopGestureRecognizer
//            else {
//                return
//            }
//
//            let coordinator = context.coordinator
//
//            // Traditional edge swipe
//            if edge.delegate !== coordinator {
//                coordinator.previousEdgeDelegate = edge.delegate
//                edge.delegate = coordinator
//            }
//
//            coordinator.edgeGesture = edge
//            edge.isEnabled = true
//
//            // iOS 26 full-screen swipe
//            if #available(iOS 26.0, *) {
//                if let content = nav.interactiveContentPopGestureRecognizer {
//
//                    if content.delegate !== coordinator {
//                        coordinator.previousContentDelegate = content.delegate
//                        content.delegate = coordinator
//                    }
//
//                    coordinator.contentGesture = content
//                    content.isEnabled = true
//                }
//            }
//        }
//    }
//
//    static func dismantleUIViewController(
//        _ controller: UIViewController,
//        coordinator: Coordinator
//    ) {
//        guard let nav = controller.navigationController else {
//            return
//        }
//
//        if let edge = nav.interactivePopGestureRecognizer,
//           edge.delegate === coordinator {
//            edge.delegate = coordinator.previousEdgeDelegate
//        }
//
//        if #available(iOS 26.0, *) {
//            if let content = nav.interactiveContentPopGestureRecognizer,
//               content.delegate === coordinator {
//                content.delegate = coordinator.previousContentDelegate
//            }
//        }
//    }
//}
