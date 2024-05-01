//
//  AppImageView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 1.03.2024.
//

import SwiftUI
import NukeUI
import Nuke

struct AppImageView: View {
    let imageUrl: URL?
    var resizeMode: ContentMode = .fit

        var body: some View {
            //Image("albumCover")
            //    .resizable()
            //    .aspectRatio(contentMode: .fit)
            LazyImage(url: imageUrl) { state in
                if let image = state.image {
                    image
                        .resizable()
                        .aspectRatio(contentMode: resizeMode)
                } else {
                    Color.promptBackground
                }
            }
        }
    }

#Preview {
    AppImageView(imageUrl: nil)
}
