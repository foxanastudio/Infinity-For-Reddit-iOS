//
//  AdaptiveNavigationSplitView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-24.
//

import SwiftUI

struct AdaptiveNavigationSplitView<
    Content: View,
    Detail: View,
    EmptyDetail: View
>: View {
    @ObservedObject private var adaptiveNavigationSplitViewNavigationState: AdaptiveNavigationSplitViewNavigationState

    private let expandedWidth: CGFloat
    private let contentWidth: CGFloat

    private let content: () -> Content
    // destination, isCompact
    private let detail: (AnyHashable, Bool) -> Detail
    private let emptyDetailView: () -> EmptyDetail

    init(
        expandedWidth: CGFloat = LayoutConstants.minimumWidthForSplitView,
        contentWidth: CGFloat = 320,
        adaptiveNavigationSplitViewNavigationState: AdaptiveNavigationSplitViewNavigationState,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder detail: @escaping (AnyHashable, Bool) -> Detail,
        @ViewBuilder emptyDetailView: @escaping () -> EmptyDetail
    ) {
        self.expandedWidth = expandedWidth
        self.contentWidth = contentWidth
        self.adaptiveNavigationSplitViewNavigationState = adaptiveNavigationSplitViewNavigationState
        self.content = content
        self.detail = detail
        self.emptyDetailView = emptyDetailView
    }
    
    private var detailAnimation: Animation {
        .snappy(duration: 0.34, extraBounce: 0.04)
    }

    var body: some View {
        GeometryReader { proxy in
            let isExpanded = proxy.size.width >= expandedWidth
            let detailIsVisibleInCompactMode = !isExpanded && !adaptiveNavigationSplitViewNavigationState.destination.isEmpty

            let layout: AnyLayout = isExpanded
                ? AnyLayout(HStackLayout(spacing: 16))
                : AnyLayout(ZStackLayout(alignment: .leading))

            layout {
                content()
                    //.frame(width: isExpanded ? listWidth : nil)
                    //.frame(maxWidth: isExpanded ? nil : .infinity, maxHeight: .infinity)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .offset(x: detailIsVisibleInCompactMode ? -48 : 0)
                    .scaleEffect(detailIsVisibleInCompactMode ? 0.97 : 1.0, anchor: .center)
                    .opacity(!detailIsVisibleInCompactMode ? 1 : 0)
                    .allowsHitTesting(!detailIsVisibleInCompactMode)
                    .accessibilityHidden(detailIsVisibleInCompactMode)
                    .environmentObject(adaptiveNavigationSplitViewNavigationState)

                Group {
                    if !adaptiveNavigationSplitViewNavigationState.destination.isEmpty {
                        detail(adaptiveNavigationSplitViewNavigationState.destination.last!, !isExpanded)
                            .transition(.asymmetric(
                                insertion: .opacity,
                                removal: .opacity
                            ))
                            .environmentObject(adaptiveNavigationSplitViewNavigationState)
                    } else if isExpanded {
                        emptyDetailView()
                            .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(x: !isExpanded && adaptiveNavigationSplitViewNavigationState.destination.isEmpty ? 320 : 0)
                .opacity(isExpanded || !adaptiveNavigationSplitViewNavigationState.destination.isEmpty ? 1 : 0)
                .allowsHitTesting(isExpanded || !adaptiveNavigationSplitViewNavigationState.destination.isEmpty)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationBarBackButtonHidden(!adaptiveNavigationSplitViewNavigationState.destination.isEmpty)
            .toolbar {
                if !adaptiveNavigationSplitViewNavigationState.destination.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            adaptiveNavigationSplitViewNavigationState.goBack()
                        } label: {
                            SwiftUI.Image(systemName: "chevron.backward")
                                .navigationBarImage()
                        }
                    }
                }
            }
            .animation(detailAnimation, value: adaptiveNavigationSplitViewNavigationState.destination)
            .animation(detailAnimation, value: isExpanded)
        }
    }
}
