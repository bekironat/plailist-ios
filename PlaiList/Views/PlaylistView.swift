//
//  PlaylistView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 26.02.2024.
//

import SwiftUI
import MusicKit
import NukeUI

struct ShareSheetViewController: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
    }
}

struct SharableUrl: Identifiable {
    let id = UUID()
    let url: URL
}

struct PlaylistView: View {
    let list: Playlist
    @Environment(\.router) var router
    @EnvironmentObject var viewModel: ViewModel
    @State var alertMessage: AlertMessage?
    @State var shareUrl:SharableUrl?

    @State private var musicSubscription: MusicSubscription?
    @State private var isShowingSubscriptionOffer = false
    @State private var subscriptionOfferOptions: MusicSubscriptionOffer.Options = .default

    private var hasAppleMusicSubscription: Bool {
        let canPlayAppleMusic = musicSubscription?.canPlayCatalogContent ?? false
        return canPlayAppleMusic
    }

    private var canBecomeAppleMusicSubscriber: Bool {
        let canBecomeSubscriber = musicSubscription?.canBecomeSubscriber ?? false
        return canBecomeSubscriber
    }

    var foundSongs: [PlaylistSong] {
        if  list.provider == .apple {
            return list.songs.filter { $0.musicSong != nil }
        } else {
            return list.songs.filter { $0.spotifySong != nil }
        }
    }

    fileprivate func saveAppleMusic() -> Task<(), Never> {
        return Task {
            if await !AppleMusicManager.shared.check(playlist: list) {
                do {
                    if let _ = try await AppleMusicManager.shared.save(playlist: list) {
                        alertMessage = AlertMessage(name: "Success".localized, message: "Your playlist has been saved".localized)
                    }
                }
                catch {
                    alertMessage = AlertMessage(name: "Error".localized, message:error.localizedDescription)
                }
            } else {
                alertMessage = AlertMessage(name: "Error".localized,message: "Playlist already exists".localized)
            }
        }
    }
    
    fileprivate func shareAppleMusic() -> Task<(), Never> {
        return Task {
            if let url = await AppleMusicManager.shared.fetch(playlist: list) {
                shareUrl = SharableUrl(url: url)
            } else {
                do {
                    if let url = try await AppleMusicManager.shared.save(playlist: list) {
                        shareUrl = SharableUrl(url: url)
                    }
                }
                catch {
                    alertMessage = AlertMessage(name: "Error".localized, message:error.localizedDescription)
                }
            }
        }
    }

    fileprivate func saveSpotify() -> Task<(), Never> {
        return Task {
            do {
                let spotifyList = await SpotifyManager.shared.check(playlist: list)
                if  spotifyList == nil {
                    let createdList = try await SpotifyManager.shared.create(playlist: list)
                    let _ = try await SpotifyManager.shared.fill(playlist: list, id: createdList.id)
                    alertMessage = AlertMessage(name: "Success".localized, message: "Your playlist has been saved".localized)
                } else {
                    alertMessage = AlertMessage(name: "Error".localized,message: "Playlist already exists".localized)
                }
            } catch {
                    alertMessage = AlertMessage(name: "Error".localized, message:error.localizedDescription)
            }
        }
    }

    fileprivate func shareSpotify() -> Task<(), Never> {
        return Task {
            do {
                let response = await SpotifyManager.shared.check(playlist: list)
                if let href = response?.externalUrls?.spotify, let url = URL(string: href) {
                    shareUrl = SharableUrl(url: url)
                } else {
                    let playlist = try await SpotifyManager.shared.create(playlist: list)
                    let _ = try await SpotifyManager.shared.fill(playlist: list, id: playlist.id)
                    if let href = playlist.externalUrls?.spotify, let url = URL(string: href) {
                        shareUrl = SharableUrl(url: url)
                    }
                }
            } catch {
                alertMessage = AlertMessage(name: "Error".localized, message:error.localizedDescription)
            }
        }
    }

    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea()
            VStack {
                ScrollView {
                    VStack(alignment: .leading) {
                        Spacer(minLength: 16)
                        ForEach(foundSongs, id: \.item.id) { theSong in
                            Button {
                                Task {
                                    await MainActor.run {
                                        startPlaying(song: theSong)
                                    }
                                }
                            } label: {
                                SongView(listing: theSong, provider: list.provider)
                            }
                        }
                        .padding(.bottom, 8)
                        .padding(.horizontal, 32)
                    }
                }
                HStack(alignment: .center) {
                    Spacer()
                    Button {
                        startPlaying(song: foundSongs.first)
                    } label: {
                        Text("Start Listening with ".localized)
                            .foregroundStyle(Color.appText)
                            .font(.system(size: 16))
                        if list.provider == .apple {
                            (Text(Image(systemName: "applelogo")).font(.system(size: 28, weight: .bold)) + Text(" Music").font(.system(size: 22, weight: .bold)))
                                .foregroundStyle(Color.appText)
                                .frame(width: 96, height: 32)
                        } else {
                            Image("SpotifyLogo")
                                .resizable()
                                .frame(width: 116 ,height: 34)
                        }
                    }
                    Spacer()
                }
                .background {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.black)
                        .frame(height: 48)
                }
                .padding()
                Button(action: {
                    savePlaylist()
                }, label: {Label("Save the playlist to \(list.provider == .apple ? "Apple Music" : "Spotify")".localized, systemImage: "arrow.down.app.fill")})
                .padding()
            }
            .padding(.bottom, 16)
        }
        .navigationTitle(list.title)
        .navigationBarTitleDisplayMode(.inline)
        .alert(item: $alertMessage) { item in
            Alert(title: Text(item.name), message: Text(item.message), dismissButton: .cancel(Text("OK".localized)))
        }
        .sheet(item: $shareUrl, content: { sharable in
            ShareSheetViewController(url: sharable.url)
        })
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        savePlaylist()
                    }, label: {Label("Save the playlist".localized, systemImage: "arrow.down.app.fill")})
                    Button(action: {
                        if list.provider == .apple {
                            let _ = shareAppleMusic()
                        } else {
                            let _ = shareSpotify()
                        }
                    }, label: {Label("Share the playlist".localized, systemImage: "square.and.arrow.up")})
                } label: {
                    Image(systemName: "ellipsis.circle.fill".localized)
                }
            }
        }
        .task {
            for await subscription in MusicSubscription.subscriptionUpdates {
                musicSubscription = subscription
            }
        }
        .musicSubscriptionOffer(isPresented: $isShowingSubscriptionOffer, options: subscriptionOfferOptions)
    }

    private func savePlaylist() {
        if list.provider == .apple {
            let _ = saveAppleMusic()
        } else {
            let _ = saveSpotify()
        }
    }

    private func startPlaying(song: PlaylistSong?) {
        if !hasAppleMusicSubscription && viewModel.playlist?.provider == .apple {
            guard let id = song?.musicSong?.id else { return }
            subscriptionOfferOptions.messageIdentifier = .playMusic
            subscriptionOfferOptions.itemID = id
            isShowingSubscriptionOffer = true
        } else {
            viewModel.selected(song: song, from: list)
        }
    }
}

#Preview {
    NavigationStack {
        PlaylistView(list: PreviewData.playlist)
    }
}

struct SongView: View {
    let listing: PlaylistSong
    let provider: PlaylistProvider

    var imageUrl: URL? {
        if provider == .apple {
           return listing.musicSong?.artwork?.url(width: 64, height: 64)
        } else {
            return URL(string: listing.spotifySong?.images.first(where: { $0.width == 64 && $0.height == 64})?.url ?? "")
        }
    }

    var title: String {
        if provider == .apple {
           return listing.musicSong?.title ?? ""
        } else {
            return listing.spotifySong?.name ?? ""
        }
    }

    var artist: String {
        if provider == .apple {
           return listing.musicSong?.artistName ?? ""
        } else {
            return listing.spotifySong?.artist ?? ""
        }
    }


    var body: some View {
        HStack {
            LazyImage(url: imageUrl)
                .background(Color.promptBackground)
                .scaledToFit()
                .clipped()
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundStyle(.appText)
                Text(artist)
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            Spacer()
        }
    }
}
