//
//  OnboardingScreenView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.03.2024.
//

import SwiftUI

struct OnboardingScreenView: View {
    let onboarding: TabScreen

    var body: some View {
        VStack {
            Spacer()
            ZStack {
                Image(onboarding.image)
                    .resizable()
                    .scaledToFit()
                    .clipped()
                    .blur(radius: 12)
                Image(onboarding.image)
                    .resizable()
                    .scaledToFit()
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(10)
            }

            Text(onboarding.title.localized)
                .fontWeight(.bold)
                .font(.title)
                .padding(.vertical,16)
                .foregroundStyle(Color.appText)
            Text(onboarding.text.localized)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.appText)
            Spacer()
        }
        .padding(32)
        .background(Color.clear)
    }
}

#Preview {
    OnboardingScreenView(onboarding: .screen1)
        .background(Color.black)
}
