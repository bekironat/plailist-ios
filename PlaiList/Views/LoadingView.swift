//
//  LoadingView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 1.03.2024.
//

import SwiftUI

struct LoadingView: View {
    var body: some View {
        VStack {
            ProgressView()
                .tint(.white)
                .padding(4)
            Text("Loading".localized)
                .font(.callout)
                .fontWeight(.semibold)
                .foregroundStyle(Color.appText)
        }
        .frame(width: 120, height: 120)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.appPrimary)
        }
    }
}

#Preview {
    LoadingView()
}
