//
//  ChatContainerView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 19.04.2024.
//

import SwiftUI

enum MessageDirection {
    case left
    case right
}

struct ChatContainerView<V: View>: View {
    @EnvironmentObject var viewModel: ViewModel
    let direction: MessageDirection
    let content: () -> V

    @ViewBuilder var sender: some View {
        if direction == .left {
            Image("logo")
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: "person.fill")
                .resizable()
                .foregroundStyle(Color.appText)
                .scaledToFit()
        }
    }

    var body: some View {
        HStack {
            if direction == .right {
                Spacer()
                if viewModel.loading {
                    ProgressView()
                        .tint(.white)
                        .padding(.top, 0)
                        .padding(.trailing, 8)
                        .padding(.bottom, 10)
                }
            }
            VStack(alignment: direction == .left ? .leading : .trailing) {
                content()
                    .background(Color.background)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                sender
                    .frame(width: 24, height: 24)
                    .clipShape( /*@START_MENU_TOKEN@*/Circle() /*@END_MENU_TOKEN@*/)
                    .overlay( /*@START_MENU_TOKEN@*/
                        Circle() /*@END_MENU_TOKEN@*/.stroke(Color.white, lineWidth: 1))
            }
            if direction == .left {
                Spacer()
            }
        }
        .padding(16)
    }
}

#Preview {
    ScrollView {
        VStack {
            ChatContainerView(
                direction: .left,
                content: {
                    Text(
                        "Hello, World! Hello, World! Hello, World! Hello, World! Hello, World! Hello, World!"
                    )
                    .foregroundStyle(Color.appText)
                    .padding()
                })

            ChatContainerView(
                direction: .right,
                content: {
                    Text("Hello, World!")
                        .foregroundStyle(Color.appText)
                        .padding()
                })
        }
    }
    .background(Color.background)
}
