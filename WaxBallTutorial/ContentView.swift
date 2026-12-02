//
//  ContentView.swift
//  WaxBallTutorial
//
//  Created by 조민지 on 8/14/26.
//

import SwiftUI
import RealityKit
import RealityKitContent

struct ContentView: View {
    @Environment(\.openImmersiveSpace)
    private var openImmersiveSpace

    @Environment(\.dismissWindow)
    private var dismissWindow
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Image("ExhibitionThumbnail")
                .resizable()
                .scaledToFill()
                .frame(width: 720, height: 400)
                .clipped()

            LinearGradient(
                colors: [
                    .clear,
                    .black.opacity(0.72)
                ],
                startPoint: .center,
                endPoint: .bottom
            )

            Button {
                Task {
                    let result = await openImmersiveSpace(
                        id: "WaxBallSpace"
                    )

                    if result == .opened {
                        dismissWindow(id: "MainWindow")
                    }
                }
            } label: {
                Label(
                    "왁뿌하러 가기",
                    systemImage: "hand.tap.fill"
                )
                .font(.title3.weight(.bold))
                .foregroundStyle(
                    Color(red: 0.03, green: 0.16, blue: 0.25)
                )
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
            .background(.yellow, in: Capsule())
            .hoverEffect()
            .padding(.bottom, 28)
        }
        .frame(width: 720, height: 400)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }
}

#Preview(windowStyle: .automatic) {
    ContentView()
}
