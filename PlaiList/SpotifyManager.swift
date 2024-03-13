//
//  SpotifyManager.swift
//  PlaiList
//
//  Created by Bekir AKIN on 7.03.2024.
//

import Foundation

enum SpotifySearchError: Error {
    case NoAccessToken
    case NotFound
    case NotValidSearchRequest
    case RequestError
    case ResponseNotSuccess
    case ResponseNotValid
}

struct SpotifySearchResponse: Codable {
    struct Image: Codable {
          let height: Int
          let url: String
          let width: Int
    }

    struct Artist: Codable {
        let id: String
        let name: String
        let uri: String
    }

    struct Album: Codable {
        let uri: String
        let name: String
        let images: [Image]?
    }

    struct Item: Codable {
        let id: String
        let name: String
        let uri: String
        let artists: [Artist]
        let album: Album
    }

    struct Track: Codable {
        let items: [Item]
    }

    let tracks: Track
}

enum SpotifyConnectionStatus {
    case connected
    case disconnected(error: String?)
}

class SpotifyManager: NSObject, SPTAppRemoteDelegate, SPTAppRemotePlayerStateDelegate {

    private let SpotifyClientID = "f83ae824ed504a12b86cf4ce22f5148b"
    private let SpotifyRedirectURL = URL(string: "plailist://spotify-login-result")!
    static private let AccessTokenKey = "spotify-access-token-key"

    static let SpotifyConnectionNotification = Notification.Name("SpotifyConnectionNotification")

    lazy var appRemote: SPTAppRemote = {
        let configuration = SPTConfiguration(clientID: SpotifyClientID, redirectURL: SpotifyRedirectURL)
        let appRemote = SPTAppRemote(configuration: configuration, logLevel: .debug)
        appRemote.connectionParameters.accessToken = accessToken
        appRemote.delegate = self
        return appRemote
    }()

    var accessToken = UserDefaults.standard.string(forKey: AccessTokenKey) {
        didSet {
            let defaults = UserDefaults.standard
            defaults.set(accessToken, forKey: Self.AccessTokenKey)
        }
    }

    func load(url: URL) {
        guard let parameters = appRemote.authorizationParameters(from: url) else { return }

        if let access_token = parameters[SPTAppRemoteAccessTokenKey] {
            appRemote.connectionParameters.accessToken = access_token
            self.accessToken = access_token
            NotificationCenter.default.post(name: Self.SpotifyConnectionNotification, object: SpotifyConnectionStatus.connected)
        } else if let errorDescription = parameters[SPTAppRemoteErrorDescriptionKey] {
            NotificationCenter.default.post(name: Self.SpotifyConnectionNotification, object: SpotifyConnectionStatus.disconnected(error: errorDescription))
        }
        if !appRemote.isConnected {
            appRemote.connect()
        }
    }

    static let shared: SpotifyManager = {
        SpotifyManager()
    }()

    override init() {
        super.init()
    }

    var isConnected: Bool {
        appRemote.isConnected
    }

    func resume() {
        if appRemote.isConnected {
            appRemote.playerAPI?.resume()
        }
    }

    func pause() {
        if appRemote.isConnected {
            appRemote.playerAPI?.pause()
        }
    }

    func connect() {
       if appRemote.isConnected == false {
           DispatchQueue.main.async {[weak self] in
               self?.appRemote.authorizeAndPlayURI("")
           }
       }
    }

    func playSelected(_ song: SpotifySong) {
        if appRemote.isConnected {
            appRemote.playerAPI?.play(song.uri, asRadio: false, callback: { result, connectionError in
                print(connectionError)
            })
        } else {
            appRemote.authorizeAndPlayURI(song.uri)
        }
    }

    func loadTracks(_ playlist: Playlist) {
        playlist.songs.forEach { list in
            if let uri = list.spotifySong?.uri {
                appRemote.playerAPI?.enqueueTrackUri(uri)
            }
        }
    }

    func skipNext() {
        appRemote.playerAPI?.skip(toNext: { result, connectionError in
        })
    }

    func skipPrevious() {
        appRemote.playerAPI?.skip(toPrevious: { result, connectionError in
        })
    }

    func search(artist: String, song: String) async throws -> SpotifySearchResponse {
        guard let token = accessToken else { throw SpotifySearchError.NoAccessToken }
        var components = URLComponents(string: "https://api.spotify.com/v1/search")
        components?.queryItems = [URLQueryItem(name: "q", value: "artist:\(artist) track:\(song)"),
                                  URLQueryItem(name: "type", value: "track"),
                                  URLQueryItem(name: "limit", value: "1"),
                                  URLQueryItem(name: "market", value: "TR"),
                                  URLQueryItem(name: "offset", value: "1")]
        guard let searchUrl = components?.url else { throw SpotifySearchError.NoAccessToken }
        var searchRequest = URLRequest(url: searchUrl)
        searchRequest.httpMethod = "Get"
        searchRequest.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        do {
            let (data, response) = try await URLSession.shared.data(for: searchRequest)
            debugPrint("Spotify json: \(String(data: data, encoding: .utf8))")
            guard let httpResponse = response as? HTTPURLResponse,
                httpResponse.statusCode >= 200 && httpResponse.statusCode < 400
            else {
                throw SpotifySearchError.ResponseNotSuccess
            }
            let json = try JSONDecoder().decode(SpotifySearchResponse.self, from: data)
            return json
        } catch {
            debugPrint(error.localizedDescription)
            if error is DecodingError {
                throw SpotifySearchError.ResponseNotValid
            }
            throw SpotifySearchError.RequestError
        }
    }

    func appRemoteDidEstablishConnection(_ appRemote: SPTAppRemote) {
        print("connected")
        self.appRemote = appRemote
        appRemote.playerAPI?.delegate = self
        appRemote.playerAPI?.subscribe(toPlayerState: { (result, error) in
            if let error = error {
                debugPrint(error.localizedDescription)
            }
        })
        appRemote.playerAPI?.pause()
    }

    func appRemote(_ appRemote: SPTAppRemote, didDisconnectWithError error: Error?) {
        print("disconnected")
    }

    func appRemote(_ appRemote: SPTAppRemote, didFailConnectionAttemptWithError error: Error?) {
        print("failed")
        appRemote.disconnect()
    }

    func playerStateDidChange(_ playerState: SPTAppRemotePlayerState) {
        print("player state changed")
        print("isPaused", playerState.isPaused)
        print("track.uri", playerState.track.uri)
        print("track.name", playerState.track.name)
        print("track.imageIdentifier", playerState.track.imageIdentifier)
        print("track.artist.name", playerState.track.artist.name)
        print("track.album.name", playerState.track.album.name)
        print("track.isSaved", playerState.track.isSaved)
        print("playbackSpeed", playerState.playbackSpeed)
        print("playbackOptions.isShuffling", playerState.playbackOptions.isShuffling)
        print("playbackOptions.repeatMode", playerState.playbackOptions.repeatMode.hashValue)
        print("playbackPosition", playerState.playbackPosition)
    }
}
