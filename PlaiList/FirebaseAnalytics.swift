//
//  FirebaseAnalytics.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.04.2024.
//

import FirebaseAnalytics


class FirebaseAnalytics {
    class func sendGenerative(result: GenerativePlaylistModel) {
        //guard let json = try? JSONEncoder().encode(result.playlist) else { return }
        Analytics.logEvent("received_generative_ai_result", parameters: ["title" : result.title,
                                                                         "playlist_count": result.playlist.count,
                                                                         "prompt": result.prompt,
                                                                         "ai_service": "gemini"])
    }

    class func sendGenerated(playlist: Playlist) {
        let service = playlist.provider == .apple ? "Apple Music" : "Spotify"
        let list = playlist.songs.compactMap { track in
            if let song = track.musicSong {
                return PlaylistItem(artist: song.artistName , song: song.title, album: song.albumTitle)
            } else if let song = track.spotifySong {
                return PlaylistItem(artist: song.artist , song: song.name, album: song.album)
            }
            return nil
        }
        //guard let json = try? JSONEncoder().encode(list) else { return }
        Analytics.logEvent("generated_playlist", parameters: ["service": service,
                                                              "title": playlist.title,
                                                              "prompt": playlist.prompt,
                                                              "playlist_count": list.count])
    }

    class func sendError(text: String, for prompt: String = "other errors") {
        Analytics.logEvent("ai_error", parameters: ["service": "gemini",
                                                              "erorr": text,
                                                              "prompt": prompt])
    }

    class func sendPlaying(track: PlaylistSong) {

        if let song = track.musicSong {
            let service = "Apple Music"
            let item = PlaylistItem(artist: song.artistName, song: song.title, album: song.albumTitle)
            Analytics.logEvent("playing_song", parameters: ["service": service,
                                                            "song": item.song, "album": item.album, "artist": item.artist])
        } else if let song = track.spotifySong {
            let service = "Spotify"
            let item = PlaylistItem(artist: song.artist, song: song.name, album: song.album)
            Analytics.logEvent("playing_song", parameters: ["service": service,
                                                            "song": item.song, "album": item.album, "artist": item.artist])
        }
    }
}
