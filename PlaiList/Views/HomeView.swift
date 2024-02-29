//
//  ContentView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 15.02.2024.
//

import SwiftUI

struct HomeView: View {
    @State var promptText: String = "90's road trip punk rock songs with modarate tempo"
    @State var results: GenerativePlaylistModel?
    @State var showList = false
    @Environment(\.router) var router
    @Environment(\.geminiService) var gemini
    @State var loading: Bool = false

    var body: some View {

        ZStack {
            VStack {
                Spacer()
                Image(systemName: "music.note.list")
                    .imageScale(.large)
                    .foregroundStyle(.text)
                Text("Hello, Welcome to Plailist!")
                    .font(.title)
                    .foregroundStyle(.text)
                Text("Your ai playlist generator")
                    .font(.headline)
                    .foregroundStyle(.text)
                HStack {
                    TextField("What do you want to listen?", text: $promptText, axis: .vertical)
                        .font(.callout)
                        .foregroundStyle(.text)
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
                Spacer()
                }
            if loading {
                VStack {
                    ProgressView()
                        .tint(.white)
                        .padding(4)
                    Text("Loading")
                        .font(.callout)
                        .fontWeight(.semibold)
                        .tint(.white)
                }
                .frame(width: 120, height: 120)
                .background {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.appSecondary)
                }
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
