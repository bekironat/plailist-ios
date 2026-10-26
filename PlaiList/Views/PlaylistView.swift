//
//  PlaylistView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 26.02.2024.
//

import MusicKit
import NukeUI
import SwiftUI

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
    @Environment(\.openURL) var openURL
    @EnvironmentObject var viewModel: ViewModel
    @State var alertMessage: AlertMessage?
    @State var shareUrl: SharableUrl?

    @State private var musicSubscription: MusicSubscription?
    @State private var isShowingSubscriptionOffer = false
    @State private var subscriptionOfferOptions: MusicSubscriptionOffer.Options = .default

    private let accentCrimson = Color(red: 0.98, green: 0.141, blue: 0.235)
    private let cardSurface = Color(red: 0.11, green: 0.11, blue: 0.118)
    private let obsidianBg = Color(red: 0.075, green: 0.075, blue: 0.082)

    private var hasAppleMusicSubscription: Bool {
        musicSubscription?.canPlayCatalogContent ?? false
    }

    var foundSongs: [PlaylistSong] {
        switch list.provider {
        case .apple:
            return list.songs.filter { $0.musicSong != nil }
        case .youtube:
            return list.songs.filter { $0.youtubeVideo != nil }
        }
    }

    /// Generates an instant playable YouTube playlist URL from all matched video IDs.
    var youtubeQueueURL: URL? {
        let videoIds = foundSongs.compactMap { $0.youtubeVideo?.id }.filter { !$0.isEmpty }
        guard !videoIds.isEmpty else { return nil }
        let joined = videoIds.joined(separator: ",")
        return URL(string: "https://www.youtube.com/watch_videos?video_ids=\(joined)")
    }

    fileprivate func saveAppleMusic() -> Task<Void, Never> {
        return Task {
            if await !AppleMusicManager.shared.check(playlist: list) {
                do {
                    if let _ = try await AppleMusicManager.shared.save(playlist: list) {
                        alertMessage = AlertMessage(
                            name: "Success".localized,
                            message: "Your playlist has been saved to Apple Music.".localized
                        )
                    }
                } catch {
                    alertMessage = AlertMessage(
                        name: "Error".localized,
                        message: error.localizedDescription
                    )
                }
            } else {
                alertMessage = AlertMessage(
                    name: "Notice".localized,
                    message: "Playlist already exists in your Apple Music library.".localized
                )
            }
        }
    }

    fileprivate func sharePlaylist() {
        if list.provider == .apple {
            Task {
                if let url = await AppleMusicManager.shared.fetch(playlist: list) {
                    shareUrl = SharableUrl(url: url)
                } else {
                    do {
                        if let url = try await AppleMusicManager.shared.save(playlist: list) {
                            shareUrl = SharableUrl(url: url)
                        }
                    } catch {
                        alertMessage = AlertMessage(
                            name: "Error".localized,
                            message: error.localizedDescription
                        )
                    }
                }
            }
        } else if list.provider == .youtube {
            if let url = youtubeQueueURL {
                shareUrl = SharableUrl(url: url)
            }
        }
    }

    var body: some View {
        ZStack {
            obsidianBg.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        headerBanner
                            .padding(.top, 8)

                        ForEach(Array(foundSongs.enumerated()), id: \.element.item.id) { index, theSong in
                            Button {
                                startPlaying(song: theSong)
                            } label: {
                                SongView(
                                    index: index + 1,
                                    listing: theSong,
                                    provider: list.provider
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }

                bottomActionDeck
            }
        }
        .navigationTitle(list.title)
        .navigationBarTitleDisplayMode(.inline)
        .alert(item: $alertMessage) { item in
            Alert(
                title: Text(item.name),
                message: Text(item.message),
                dismissButton: .cancel(Text("OK".localized))
            )
        }
        .sheet(item: $shareUrl) { sharable in
            ShareSheetViewController(url: sharable.url)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    if list.provider == .apple {
                        Button {
                            savePlaylist()
                        } label: {
                            Label("Save to Apple Music".localized, systemImage: "plus.square.on.square")
                        }
                    } else if list.provider == .youtube, let url = youtubeQueueURL {
                        Button {
                            openURL(url)
                        } label: {
                            Label("Open Mix Queue in YouTube", systemImage: "play.rectangle.fill")
                        }
                    }
                    Button {
                        sharePlaylist()
                    } label: {
                        Label("Share Playlist".localized, systemImage: "square.and.arrow.up")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle.fill")
                        .foregroundStyle(.white)
                }
            }
        }
        .task {
            for await subscription in MusicSubscription.subscriptionUpdates {
                musicSubscription = subscription
            }
        }
        .musicSubscriptionOffer(
            isPresented: $isShowingSubscriptionOffer,
            options: subscriptionOfferOptions
        )
    }

    private var headerBanner: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                accentCrimson,
                                Color(red: 0.6, green: 0.08, blue: 0.28),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)

                Image(systemName: list.provider == .apple ? "applelogo" : "play.rectangle.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(list.provider == .apple ? "APPLE MUSIC PLAYLIST" : "YOUTUBE MUSIC MIX")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.0)
                    .foregroundStyle(accentCrimson)

                Text(list.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text("\(foundSongs.count) matched tracks ready to play")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
            }

            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(cardSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }

    private var bottomActionDeck: some View {
        VStack(spacing: 10) {
            Button {
                startPlaying(song: foundSongs.first)
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: list.provider == .apple ? "applelogo" : "play.fill")
                        .font(.system(size: 18, weight: .bold))
                    Text(
                        list.provider == .apple
                            ? "Start Listening with Apple Music"
                            : "Play Mix in PlaiList Player"
                    )
                    .font(.system(size: 16, weight: .bold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    accentCrimson,
                                    Color(red: 0.85, green: 0.08, blue: 0.22),
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
            }
            .disabled(foundSongs.isEmpty)

            if list.provider == .apple {
                Button {
                    savePlaylist()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.down.app.fill")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Save Playlist to Apple Music".localized)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(cardSurface)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                    )
                }
            } else if list.provider == .youtube, let queueURL = youtubeQueueURL {
                Button {
                    openURL(queueURL)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.up.right.video.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(accentCrimson)
                        Text("Open Full Playlist Queue in YouTube")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(cardSurface)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                    )
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 16)
        .background(
            obsidianBg.opacity(0.96)
                .overlay(alignment: .top) {
                    Divider().background(Color.white.opacity(0.08))
                }
        )
    }

    private func savePlaylist() {
        if list.provider == .apple {
            let _ = saveAppleMusic()
        }
    }

    private func startPlaying(song: PlaylistSong?) {
        guard let song else { return }
        if !hasAppleMusicSubscription && list.provider == .apple {
            guard let id = song.musicSong?.id else { return }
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
            .environmentObject(ViewModel())
    }
}

struct SongView: View {
    var index: Int = 1
    let listing: PlaylistSong
    let provider: PlaylistProvider

    private let accentCrimson = Color(red: 0.98, green: 0.141, blue: 0.235)
    private let cardSurface = Color(red: 0.11, green: 0.11, blue: 0.118)

    var imageUrl: URL? {
        switch provider {
        case .apple:
            return listing.musicSong?.artwork?.url(width: 120, height: 120)
        case .youtube:
            if let thumb = listing.youtubeVideo?.thumbnail, !thumb.isEmpty {
                return URL(string: thumb)
            }
            return nil
        }
    }

    var title: String {
        switch provider {
        case .apple:
            return listing.musicSong?.title ?? listing.item.song
        case .youtube:
            return listing.youtubeVideo?.title ?? listing.item.song
        }
    }

    var artist: String {
        switch provider {
        case .apple:
            return listing.musicSong?.artistName ?? listing.item.artist
        case .youtube:
            return listing.youtubeVideo?.channelTitle ?? listing.item.artist
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(String(format: "%02d", index))
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(accentCrimson.opacity(0.85))
                .frame(width: 22, alignment: .leading)

            LazyImage(url: imageUrl) { state in
                if let image = state.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        Color.white.opacity(0.06)
                        Image(systemName: provider == .youtube ? "play.rectangle.fill" : "music.note")
                            .foregroundStyle(accentCrimson.opacity(0.8))
                    }
                }
            }
            .frame(width: 54, height: 54)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(artist)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            Image(systemName: "play.circle.fill")
                .font(.system(size: 24))
                .foregroundStyle(accentCrimson)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(cardSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.05), lineWidth: 1)
                )
        )
    }
}
