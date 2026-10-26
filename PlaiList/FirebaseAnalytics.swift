//
//  FirebaseAnalytics.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.04.2024.
//

import FirebaseAnalytics

class FirebaseAnalytics {
    class func sendGenerative(result: GenerativePlaylistModel) {
        Analytics.logEvent(
            "received_generative_ai_result",
            parameters: [
                "title": result.title,
                "playlist_count": result.playlist.count,
                "prompt": result.prompt ?? "",
                "ai_service": "apple_intelligence",
            ]
        )
    }

    class func sendGenerated(playlist: Playlist) {
        let service: String
        switch playlist.provider {
        case .apple:
            service = "Apple Music"
        case .youtube:
            service = "YouTube"
        }

        let list = playlist.songs.compactMap { track -> PlaylistItem? in
            if let song = track.musicSong {
                return PlaylistItem(
                    artist: song.artistName, song: song.title, album: song.albumTitle)
            } else if let video = track.youtubeVideo {
                return PlaylistItem(
                    artist: video.channelTitle, song: video.title, album: nil)
            } else if let song = track.spotifySong {
                return PlaylistItem(artist: song.artist, song: song.name, album: song.album)
            }
            return nil
        }

        var eventParameters: [String: Any] = [
            "service": service,
            "title": playlist.title,
            "prompt": playlist.prompt,
            "playlist_count": list.count,
        ]

        for (index, song) in playlist.songs.enumerated() {
            eventParameters["playlist_index_\(index)_artist"] = song.item.artist
            eventParameters["playlist_index_\(index)_album"] = song.item.album ?? ""
            eventParameters["playlist_index_\(index)_song"] = song.item.song
        }

        Analytics.logEvent("generated_playlist", parameters: eventParameters)
    }

    class func sendError(text: String, for prompt: String = "other errors") {
        Analytics.logEvent(
            "ai_error",
            parameters: [
                "service": "apple_intelligence",
                "error": text,
                "prompt": prompt,
            ]
        )
    }

    class func sendPlaying(track: PlaylistSong) {
        if let song = track.musicSong {
            Analytics.logEvent(
                "playing_song",
                parameters: [
                    "service": "Apple Music",
                    "song": song.title,
                    "album": song.albumTitle ?? "",
                    "artist": song.artistName,
                ]
            )
        } else if let video = track.youtubeVideo {
            Analytics.logEvent(
                "playing_song",
                parameters: [
                    "service": "YouTube",
                    "song": video.title,
                    "album": "",
                    "artist": video.channelTitle,
                ]
            )
        } else if let song = track.spotifySong {
            Analytics.logEvent(
                "playing_song",
                parameters: [
                    "service": "Spotify",
                    "song": song.name,
                    "album": song.album,
                    "artist": song.artist,
                ]
            )
        }
    }
}
