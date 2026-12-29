//
//  IphoneDuoLayoutObserverView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2026-12-29.
//

import SwiftUI

@available(anyAppleOS 27.1, *)
struct IphoneDuoLayoutObserverView: View {
    let proxy: GeometryProxy
    let onUpdateDuoLayout: ((CGFloat?, CGFloat?, CGFloat?)) -> ()
    
    var body: some View {
        Color.clear
            .onAppear {
                onUpdateDuoLayout(getDuoDivision(proxy))
            }
            .onGeometryChange(for: ReservedRegion?.self) { proxy in
                proxy.reservedRegions(kind: .division).first
            } action: { _ in
                onUpdateDuoLayout(getDuoDivision(proxy))
//                        print("\(duoLeftPaneWidth)")
//                        print("\(duoRightPaneWidth)")
//                        print("\(duoHingeWidth)")
            }
    }
}
