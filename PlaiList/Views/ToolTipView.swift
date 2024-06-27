//
//  ToolTipView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 20.05.2024.
//

import SwiftUI

struct ToolTipView: View {

    enum Direction {
        case top, bottom
    }

    let message: String
    var tipDirection: Direction = .bottom
    var action: () -> Void

    var body: some View {
        VStack(alignment: .trailing, spacing: 0) {
            Button {
                action()
            } label: {
                Image(systemName: "xmark")
                    .tint(.white)
            }
            .padding(.top,12)
            .padding(.trailing,12)
            .padding(.bottom,0)
            Text(message).foregroundStyle(Color.appText)
                .multilineTextAlignment(.center)
            .padding(8)
            Spacer(minLength: 8)
        }
        .background(BubbleShape(corderRadius: 16, direction: tipDirection).fill(Color.appPrimary))
        .shadow(radius: 10)
    }
}

#Preview {
    Text("Ehllo world")
        .background(content: {
            Color.red
        })
        .overlay {
            ToolTipView(message: "You can write anything to it") {

            }
            .frame(width:200, height: 100)
            .offset(y: -80)
        }

}

struct BubbleShape: Shape {
    let corderRadius: CGFloat
    var direction: ToolTipView.Direction = .bottom

    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.origin.x + corderRadius, y:  rect.origin.y))

            if direction == .top {
                p.addLine(to: CGPoint(x: rect.midX - 10, y: rect.minY))
                p.addLine(to: CGPoint(x:  rect.midX, y: rect.minY - 20))
                p.addLine(to: CGPoint(x: rect.midX + 10, y: rect.minY))
            }

            p.addLine(to: CGPoint(x: rect.maxX - corderRadius, y: rect.minY))

            p.addArc(center: CGPoint(x: rect.maxX - corderRadius, y:  rect.origin.y + corderRadius), radius: corderRadius, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)

            p.addLine(to: CGPoint(x: rect.maxX, y:  rect.maxY - corderRadius))

            p.addArc(center: CGPoint(x: rect.maxX - corderRadius, y:  rect.maxY - corderRadius), radius: corderRadius, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)

            if direction == .bottom {
                p.addLine(to: CGPoint(x: rect.midX + 10, y: rect.maxY))
                p.addLine(to: CGPoint(x:  rect.midX, y: rect.maxY + 20))
                p.addLine(to: CGPoint(x: rect.midX - 10, y: rect.maxY))
            }

            p.addLine(to: CGPoint(x: rect.origin.x + 8, y:  rect.maxY))

            p.addArc(center: CGPoint(x: rect.origin.x + corderRadius, y:  rect.maxY - corderRadius), radius: corderRadius, startAngle: .degrees(90), endAngle: .degrees(-180), clockwise: false)

            p.addLine(to: CGPoint(x: rect.origin.x, y:  corderRadius))

            p.addArc(center: CGPoint(x: rect.origin.x + corderRadius, y:  rect.minY + corderRadius), radius: corderRadius, startAngle: .degrees(-180), endAngle: .degrees(-90), clockwise: false)

        }
    }
}
