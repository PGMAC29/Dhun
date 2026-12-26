//  Banner.swift
//  Author: Prakritish Ghosh
//
//  Error and status messages. Tap to dismiss.

import SwiftUI

struct Banner: View {
    @EnvironmentObject private var messages: Messages

    var body: some View {
        ZStack {
            if let text = messages.text {
                Text(text)
                    .font(.footnote)
                    .padding(12)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    .padding()
                    .onTapGesture { messages.text = nil }
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.smooth, value: messages.text)
    }
}
