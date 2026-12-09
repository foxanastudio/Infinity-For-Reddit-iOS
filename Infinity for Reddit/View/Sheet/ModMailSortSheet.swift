//
//  ModMailSortSheet.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-08.
//

import SwiftUI

struct ModMailSortSheet: View {
    @Environment(\.dismiss) var dismiss
    
    let currentModMailSort: ModMailSort
    let onSelectModMailSort: (ModMailSort) -> Void
    
    var body: some View {
        SheetRootView {
            ScrollView {
                VStack(spacing: 0) {
                    Text("Sort")
                        .primaryText()
                    
                    Spacer()
                        .frame(height: 16)
                    
                    ForEach(ModMailSort.allCases, id: \.self) { modMailSort in
                        IconTextButton(endIconUrl: modMailSort == currentModMailSort ? "checkmark.seal" : nil, text: modMailSort.title) {
                            onSelectModMailSort(modMailSort)
                            dismiss()
                        }
                    }
                }
                .padding(.top, 24)
            }
        }
    }
}
