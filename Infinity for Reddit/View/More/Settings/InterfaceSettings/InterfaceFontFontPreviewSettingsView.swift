//
//  InterfaceFontFontPreviewSettingsView.swift
//  Infinity for Reddit
//
//  Created by Joeylr on 2025-11-14.
//

import SwiftUI

struct InterfaceFontFontPreviewSettingsView: View {
    @AppStorage(InterfaceFontUserDefaultsUtils.fontScaleKey, store: .interfaceFont) private var fontScale: Int = 2
    
    let isInAdaptiveLayout: Bool
    
    var body: some View {
        RootView {
            List {
                ForEach(0...16, id: \.self) { index in
                    if let fontFamily = FontFamily(rawValue: index) {
                        HStack(spacing: 0) {
                            Spacer()
                                .frame(width: 24)

                            Spacer()
                                .frame(width: 24)

                            VStack(spacing: 4) {
                                RowText(fontFamily.displayName)
                                    .font(
                                        fontFamily.font(
                                            size: AppFontSize.f17.scaledInterfaceFontSize(
                                                FontScale(rawValue: fontScale),
                                                uiFontMetrics: UIFontMetrics(forTextStyle: .body)
                                            )
                                        )
                                    )
                                    .primaryText()
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        .listPlainItemNoInsets()
                        .limitedWidth(isInAdaptiveLayout: isInAdaptiveLayout)
                    }
                }
            }
            .themedList()
        }
        .themedNavigationBar()
        .addTitleToInlineNavigationBar("Font Preview")
    }
}
