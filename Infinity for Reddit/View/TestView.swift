//
//  TestView.swift
//  Infinity for Reddit
//
//  Created by Docile Alligator on 2025-02-22.
//

import SwiftUI

struct TestView: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                if #available(anyAppleOS 27.1, *) {
                    ZStack {
                        let divisions = proxy.reservedRegions(
                            kind: .division
                        )
                        
                        let hasFoldRegion = !divisions.isEmpty
                        
                        let hasEnoughWidth = proxy.size.width >= 700
                        
                        let useAdaptiveLayout =
                        UIDevice.current.userInterfaceIdiom == .pad ||
                        (hasFoldRegion && hasEnoughWidth)
                        
                        let hinge = divisions.first {
                            $0.frame.height > $0.frame.width
                        }
                        
                        let hingeWidth = hinge?.frame.width ?? 0
                        let hingeFrame = hinge?.frame
                        
                        if let hingeFrame {
                            if hingeFrame.height > hingeFrame.width {
                                HStack {
                                    Color.blue
                                        .frame(width: hingeFrame.minX)
                                    
                                    Color.clear
                                        .frame(width: hingeFrame.width)
                                    
                                    Color.black
                                        .frame(width: proxy.size.width - hingeFrame.maxX)
                                }
                                .onAppear {
                                    print("left \(hingeFrame.minX)")
                                    print("right \(proxy.size.width - hingeFrame.maxX)")
                                }
                                Text("hingeframe minx \(hingeFrame.minX)")
                                    .padding(40)
                                
                            } else {
                                Text("horizontal hinge")
                                    .padding(40)
                            }
                        }
                    }
                }
            }
        }
    }
}
