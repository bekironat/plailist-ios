//
//  PlaylistPreviewView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import MusicKit
import SwiftUI

struct PlaylistPreviewView: View {

    let result: GenerativePlaylistModel
    var fromSavedSection: Bool = false
    @State var provider: PlaylistProvider?
    @State var loading: Bool = false
    @State var isSavedToLibrary: Bool = false
    @State var showPromptSheet: Bool = false
    @State var alertMessage: AlertMessage?
    @State var musicAuthorizationStatus: MusicAuthorization.Status = .notDetermined
    @EnvironmentObject var viewModel: ViewModel
    @Binding var showPlaylist: Bool
    @Environment(\.openURL) var openURL

    private let accentCrimson = Color(red: 0.98, green: 0.141, blue: 0.235)
    private let cardSurface = Color(red: 0.11, green: 0.11, blue: 0.118)

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            editorialHeaderCard

            providerActionSection

            tracklistSection
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 32)
        .navigationTitle(result.title)
        .navigationBarTitleDisplayMode(.inline)
        .alert(item: $alertMessage) { item in
            Alert(
                title: Text(item.name),
                message: Text(item.message),
                dismissButton: .cancel(Text("OK".localized))
            )
        }
        .onAppear {
            Task {
                self.musicAuthorizationStatus = await MusicAuthorization.request()
            }
        }
    }

    // MARK: - Editorial Header Card

    private var editorialHeaderCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    accentCrimson,
                                    Color(red: 0.65, green: 0.08, blue: 0.32),
                                    Color(red: 0.14, green: 0.14, blue: 0.18),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 88, height: 88)
                        .shadow(color: accentCrimson.opacity(0.3), radius: 12, x: 0, y: 6)

                    VStack(spacing: 4) {
                        Image(systemName: "waveform.badge.magnifyingglass")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.white)
                        Text("AI MIX")
                            .font(.system(size: 10, weight: .heavy))
                            .tracking(1.2)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "apple.intelligence")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(accentCrimson)
                        Text("CURATED MIX")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(1.0)
                            .foregroundStyle(accentCrimson)
                    }

                    Text(result.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(2)

                    Text("\(result.playlist.count) tracks • Grounded in live charts")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.6))
                }

                Spacer(minLength: 0)
            }

            if !result.badges.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(result.badges, id: \.self) { badge in
                            Text(badge)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.9))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(Color.white.opacity(0.08))
                                )
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(cardSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }

    // MARK: - Provider Conversion & Save Actions

    private var providerActionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("BUILD REAL PLAYLIST ON")
                .font(.system(size: 11, weight: .bold))
                .tracking(1.1)
                .foregroundStyle(.white.opacity(0.5))

            HStack(spacing: 12) {
                Button {
                    continueToAppleMusic()
                } label: {
                    HStack(spacing: 8) {
                        if viewModel.loading && provider == .apple {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: "applelogo")
                                .font(.system(size: 16, weight: .bold))
                        }
                        Text("Apple Music")
                            .font(.system(size: 15, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        accentCrimson,
                                        Color(red: 0.85, green: 0.1, blue: 0.25),
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                }
                .disabled(viewModel.loading)

                Button {
                    continueToYouTube()
                } label: {
                    HStack(spacing: 8) {
                        if viewModel.loading && provider == .youtube {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: "play.rectangle.fill")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(Color(red: 1.0, green: 0.15, blue: 0.15))
                        }
                        Text("YouTube")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(red: 0.16, green: 0.16, blue: 0.18))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
                            )
                    )
                }
                .disabled(viewModel.loading)
            }

            if !fromSavedSection {
                Button {
                    saveGenerativeResponse()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: isSavedToLibrary ? "checkmark.circle.fill" : "bookmark.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(isSavedToLibrary ? Color.green : accentCrimson)
                        Text(isSavedToLibrary ? "Saved to Library" : "Save Mix to Library")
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
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                    )
                }
                .disabled(viewModel.loading || isSavedToLibrary)
            }
        }
    }

    // MARK: - Tracklist Section

    private var tracklistSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("GENERATED TRACKLIST")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.1)
                    .foregroundStyle(.white.opacity(0.5))
                Spacer()
                Text("Tap provider above to match & play")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.4))
            }

            VStack(spacing: 8) {
                ForEach(Array(result.playlist.enumerated()), id: \.element.id) { index, song in
                    HStack(alignment: .center, spacing: 12) {
                        Text(String(format: "%02d", index + 1))
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .foregroundStyle(accentCrimson.opacity(0.85))
                            .frame(width: 24, alignment: .leading)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(song.song)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white)
                                .lineLimit(1)

                            HStack(spacing: 4) {
                                Text(song.artist)
                                    .font(.system(size: 13, weight: .regular))
                                    .foregroundStyle(.white.opacity(0.65))
                                    .lineLimit(1)

                                if let album = song.album, !album.isEmpty {
                                    Text("• \(album)")
                                        .font(.system(size: 12, weight: .regular))
                                        .foregroundStyle(.white.opacity(0.45))
                                        .lineLimit(1)
                                }
                            }
                        }

                        Spacer(minLength: 4)

                        if let badge = song.badge, !badge.isEmpty {
                            Text(badge)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(badgeColor(for: badge))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(badgeColor(for: badge).opacity(0.14))
                                )
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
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
        }
    }

    private func badgeColor(for badge: String) -> Color {
        let lower = badge.lowercased()
        if lower.contains("trend") || lower.contains("chart") {
            return accentCrimson
        } else if lower.contains("new") {
            return Color(red: 0.2, green: 0.84, blue: 0.55)
        } else if lower.contains("deep") {
            return Color(red: 0.45, green: 0.65, blue: 1.0)
        } else {
            return Color.white.opacity(0.75)
        }
    }

    // MARK: - Actions

    fileprivate func continueToAppleMusic() {
        viewModel.stopPlaying()
        provider = .apple
        Task {
            if musicAuthorizationStatus != .authorized {
                musicAuthorizationStatus = await MusicAuthorization.request()
            }
            guard musicAuthorizationStatus == .authorized else {
                alertMessage = AlertMessage(
                    name: "Apple Music Access",
                    message: "Apple Music authorization is required to search and play Apple Music catalog songs. You can also match this mix directly on YouTube."
                )
                return
            }
            await viewModel.searchAndGenerateList(provider: .apple, result: result)
            showPlaylist = true
        }
    }

    private func continueToYouTube() {
        viewModel.stopPlaying()
        provider = .youtube
        Task {
            await viewModel.searchAndGenerateList(provider: .youtube, result: result)
            showPlaylist = true
        }
    }

    private func saveGenerativeResponse() {
        CoreDataStack.shared.savePlaylist(
            title: result.title,
            prompt: result.prompt ?? "",
            id: result.id,
            items: result.playlist
        )
        withAnimation(.easeInOut(duration: 0.2)) {
            isSavedToLibrary = true
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            PlaylistPreviewView(result: PreviewData.result, showPlaylist: .constant(false))
                .environmentObject(ViewModel())
        }
        .background(Color.background)
    }
}
