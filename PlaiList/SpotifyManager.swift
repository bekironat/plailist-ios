//
//  SpotifyManager.swift
//  PlaiList
//
//  Created by Bekir AKIN on 7.03.2024.
//

import Foundation
import Combine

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

enum SpotifyConnectAction {
    case play(songUri: String)
    case pause
    case authorize
    case none
    case refresh
}

class SpotifyManager: NSObject, SPTAppRemoteDelegate, SPTAppRemotePlayerStateDelegate {

    private let SpotifyClientID = "f83ae824ed504a12b86cf4ce22f5148b"
    private let SpotifyRedirectURL = URL(string: "plailist://spotify-login-result")!
    static private let AccessTokenKey = "spotify-access-token-key"

    static let SpotifyConnectionNotification = Notification.Name("SpotifyConnectionNotification")
    static let SpotifyTrackNotification = Notification.Name("SpotifyTrackNotification")
    private var connectAction: SpotifyConnectAction = .none
    private let stateSubject = CurrentValueSubject<SPTAppRemotePlayerState?, Never>(nil)
    var state: AnyPublisher<SPTAppRemotePlayerState?, Never> { stateSubject.eraseToAnyPublisher() }

    private var selected: PlaylistSong?
    private var playlist: Playlist?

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
            UserDefaults.standard.setValue(Date(),forKey: "AccessTokenDate")
            UserDefaults.standard.synchronize()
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

    func getPlayerState() async -> SPTAppRemotePlayerState?  {
        guard isConnected else { return nil }
        return await withCheckedContinuation { (continuation: CheckedContinuation<SPTAppRemotePlayerState?, Never>) in
            self.appRemote.playerAPI?.getPlayerState({ state, error in
                if let state = state as? SPTAppRemotePlayerState {
                    continuation.resume(returning: state)
                } else {
                    continuation.resume(returning: nil)
                }

            })
        }

    }

    var isValidToken: Bool {
        guard let date = UserDefaults.standard.object(forKey: "AccessTokenDate") as? Date else { return false }
        let expireDate = date.addingTimeInterval(60*60)
        return accessToken != nil && expireDate.compare(Date()) == .orderedDescending
    }

    func resume(song: SpotifySong) {
        if appRemote.isConnected {
            appRemote.playerAPI?.resume()
        } else {
            connectApp(action: .play(songUri: song.uri))
        }
    }

    func pause() {
        if appRemote.isConnected {
            appRemote.playerAPI?.pause()
        } else {
            connectApp(action: .pause)
        }
    }

    func authorize() {
        DispatchQueue.main.async { [weak self] in
            self?.connectApp(action: .authorize)
        }
    }

    func connectApp(action: SpotifyConnectAction) {
        var uri: String = ""
        connectAction = action
        switch action {
        case .play(let songUri):
            uri = songUri
        default:
            break
        }
        self.appRemote.authorizeAndPlayURI(uri)
    }

    func playSelected(_ song: PlaylistSong) {
        guard let uri = song.spotifySong?.uri else { return }
        if appRemote.isConnected {
            if selected != song {
                appRemote.playerAPI?.play(uri, asRadio: false, callback: { result, connectionError in
                    print(connectionError)
                    if let result = result as? Bool, result == true {
                        self.selected = song
                    }
                })
            }
        } else {
            appRemote.disconnect()
            connectApp(action: .play(songUri: uri))
            self.selected = song
        }
    }

    func loadTracks(_ playlist: Playlist, selectedSong: PlaylistSong?) {
        self.playlist = playlist
        if let song = selectedSong {
            playSelected(song)
            playlist.songs.forEach { list in
                if let uri = list.spotifySong?.uri {
                    appRemote.playerAPI?.enqueueTrackUri(uri)
                }
            }
        }
    }

    func skipNextSong() {
        if let current = selected, let playlist = playlist, let index = playlist.songs.firstIndex(of: current), index < playlist.songs.count {
            let song = playlist.songs[index+1]
            SpotifyManager.shared.playSelected(song)
        }
    }

    func skipPreviousSong() {
        if let current = selected, let playlist = playlist, let index = playlist.songs.firstIndex(of: current), index > 0 {
            let song = playlist.songs[index-1]
            SpotifyManager.shared.playSelected(song)
        }
    }

    func stop() {
        appRemote.playerAPI?.pause()
        appRemote.disconnect()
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
            //debugPrint("Spotify json: \(String(data: data, encoding: .utf8))")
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
        appRemote.playerAPI?.delegate = self
        appRemote.playerAPI?.subscribe(toPlayerState: { (result, error) in
            if let error = error {
                debugPrint(error.localizedDescription)
            }
        })

        switch connectAction {
        case .play:
            appRemote.playerAPI?.resume()
        case .pause, .authorize:
            appRemote.playerAPI?.pause()
        case .none, .refresh:
            break
        }
        connectAction = .none
    }

    func appRemote(_ appRemote: SPTAppRemote, didDisconnectWithError error: Error?) {
        print("disconnected")
    }

    func appRemote(_ appRemote: SPTAppRemote, didFailConnectionAttemptWithError error: Error?) {
        print("failed \(error)")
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
        stateSubject.send(playerState)

        guard let playlist else { return }
        selected = playlist.songs.first { listSong in
            listSong.spotifySong?.uri == playerState.track.uri
        }

    }
}
