//
//  ContentView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 15.02.2024.
//

import SwiftUI

struct HomeView: View {
    @State var promptText: String = ""
    @State var results: GenerativePlaylistModel?
    @State var showList = false
    @Environment(\.router) var router
    @Environment(\.geminiService) var gemini
    @State var loading: Bool = false

    var body: some View {

        ZStack {
            VStack {
                ZStack {
                    Image("logo")
                        .resizable()
                        .frame(width: 220, height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .blur(radius: 8)
                    Color.background
                        .frame(width: 200, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .opacity(0.6)
                        .blur(radius: 8)
                    Image("logo")
                        .resizable()
                        .frame(width: 160, height: 160)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .opacity(0.6)
                }
                .padding(.top, 64)
                Text("Welcome to Plailist")
                    .font(.title)
                    .foregroundStyle(.text)
                    .fontWeight(.bold)
                    .padding(.top, 16)
                Text("What do you want to listen?")
                    .font(.headline)
                    .foregroundStyle(.text)
                HStack {
                    TextField("Write something like \"Road trip rock songs\"", text: $promptText, axis: .vertical)
                        .font(.callout)
                        .foregroundStyle(.appPrimary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(6)
                        .disabled(loading)
                        .padding()
                        .background {
                            RoundedRectangle(cornerSize: CGSize(width: 20, height: 30))
                                .fill(Color.white)
                        }
                        .onSubmit {
                            requestPlaylist()
                        }
                    Spacer()
                    Button(action: {
                        requestPlaylist()
                    }, label: {
                        Image(systemName: "paperplane.fill")
                            .tint(.white)
                            .frame(width: 30, height: 30)
                    })
                    .padding(4)
                    .disabled(loading)
                    .background(Circle().fill(Color.appPrimary))
                }
                .padding()
                Spacer()
                }
            if loading {
                LoadingView()
            }
        }
        .ignoresSafeArea()
        .padding()
        .navigationDestination(isPresented: $showList, destination: {
            if let results {
                router.route(to: .preview(results: results))
            }
        })
    }

    func requestPlaylist() {
        Task {
            do {
                self.loading = true
                self.results = try await gemini.sendQuery(text: promptText)
                self.loading = false
                self.showList = true
            } catch {
                print("Error desc: \(error)")
            }
        }
    }

}

#Preview {
    HomeView()
}

