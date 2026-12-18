//
//  AdaptiveListDetailScaffold.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-18.
//

import SwiftUI

struct AdaptiveListDetailScaffold<
    Item: Hashable,
    ListContent: View,
    DetailContent: View
>: View {
    @Binding private var selection: Item?

    private let expandedWidth: CGFloat
    private let listWidth: CGFloat

    private let list: (Binding<Item?>) -> ListContent

    private let detail: (
        Item,
        Bool,
        @escaping () -> Void
    ) -> DetailContent

    init(
        selection: Binding<Item?>,
        expandedWidth: CGFloat = 760,
        listWidth: CGFloat = 320,
        @ViewBuilder list: @escaping (Binding<Item?>) -> ListContent,
        @ViewBuilder detail: @escaping (
            Item,
            Bool,
            @escaping () -> Void
        ) -> DetailContent
    ) {
        self._selection = selection
        self.expandedWidth = expandedWidth
        self.listWidth = listWidth
        self.list = list
        self.detail = detail
    }

    var body: some View {
        GeometryReader { proxy in
            let isExpanded = proxy.size.width >= expandedWidth

            let layout: AnyLayout = isExpanded
                ? AnyLayout(HStackLayout(spacing: 0))
                : AnyLayout(ZStackLayout(alignment: .leading))

            layout {
                list($selection)
                    .frame(
                        width: isExpanded ? listWidth : nil
                    )
                    .frame(
                        maxWidth: isExpanded ? nil : .infinity,
                        maxHeight: .infinity
                    )
                    .opacity(isExpanded || selection == nil ? 1 : 0)
                    .allowsHitTesting(isExpanded || selection == nil)
                    .accessibilityHidden(!isExpanded && selection != nil)

                Group {
                    if let selection {
                        detail(
                            selection,
                            !isExpanded,
                            {
                                self.selection = nil
                            }
                        )
                    } else if isExpanded {
                        ContentUnavailableView(
                            "No Selection",
                            systemImage: "doc.text",
                            description: Text("Select an item to view details.")
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .opacity(isExpanded || selection != nil ? 1 : 0)
                .allowsHitTesting(isExpanded || selection != nil)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeInOut(duration: 0.2), value: isExpanded)
        }
    }
}
