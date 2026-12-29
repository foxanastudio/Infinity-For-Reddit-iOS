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
    
    @State private var useAdaptiveDetailLayoutIphoneDuo = InterfaceUserDefaultsUtils.useAdaptiveDetailLayoutIphoneDuo
    @State private var duoLeftPaneWidth: CGFloat?
    @State private var duoRightPaneWidth: CGFloat?
    @State private var duoHingeWidth: CGFloat?
    
    @Binding private var selection: Item?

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
            Color.clear
                .onAppear {
                    if useAdaptiveDetailLayoutIphoneDuo {
                        if #available(anyAppleOS 27.1, *) {
                            updateDuoDivision(proxy)
                        }
                    }
                }
            
            let isExpanded = proxy.size.width >= expandedWidth || duoRightPaneWidth != nil
            let detailIsVisibleInCompactMode = !isExpanded && selection != nil

            let layout: AnyLayout = isExpanded
            ? AnyLayout(HStackLayout(spacing: duoHingeWidth ?? 16))
                : AnyLayout(ZStackLayout(alignment: .leading))

            layout {
                list($selection)
                    //.frame(width: isExpanded ? listWidth : nil)
                    //.frame(maxWidth: isExpanded ? nil : .infinity, maxHeight: .infinity)
                    .frame(maxWidth: duoLeftPaneWidth ?? .infinity, maxHeight: .infinity)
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
                .frame(maxWidth: duoRightPaneWidth ?? .infinity, maxHeight: .infinity)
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
        }
    }
    
    @available(anyAppleOS 27.1, *)
    func updateDuoDivision(_ proxy: GeometryProxy) {
        let division = proxy.reservedRegions(kind: .division).first {
            $0.frame.height > $0.frame.width
        }
        if let division {
            let leftPane = division.frame.minX
            let rightPane = proxy.size.width - division.frame.maxX
            let hingeWidth = division.frame.width
            
            if leftPane < 200 || rightPane < 200 {
                duoLeftPaneWidth = nil
                duoRightPaneWidth = nil
                duoHingeWidth = nil
            } else {
                duoLeftPaneWidth = leftPane
                duoRightPaneWidth = rightPane
                duoHingeWidth = hingeWidth
            }
        } else {
            duoLeftPaneWidth = nil
            duoRightPaneWidth = nil
            duoHingeWidth = nil
        }
    }
}
