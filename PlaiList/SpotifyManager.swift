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
    case NoUserId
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

struct SpotifyPlaylist: Decodable {
    let id: String
    let name: String
    let description: String
    let href: String
    let owner: SpotifyUser?
    let externalUrls: SpotifyExternalUrl?

    enum CodingKeys: String, CodingKey {
        case name, description, id
        case owner, href
        case externalUrls = "external_urls"
    }
}

struct SpotifyExternalUrl: Decodable {
    let spotify: String?
}

struct SpotifyPlaylistSearchResponse: Decodable {
    let playlists: SpotifyPlaylistItems
}

struct SpotifyPlaylistItems: Decodable {
    let items: [SpotifyPlaylist]
}

struct SpotifyPlaylistDetails: Codable {
    let name: String
    let description: String
    let isPublic: Bool

    enum CodingKeys: String, CodingKey {
        case name
        case description
        case isPublic = "public"
    }
}

struct SpotifyPlaylistResult: Codable {
    let snapshot_id: String
}

struct SpotifyPlaylistTracks: Codable {
    let uris: [String]
    let position: Int
}

struct SpotifyUser: Codable {
    let id: String
    let href: String
    let type: String
    let uri: String
    let product: String?
    let email: String?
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
    static private let SpotifyIdKey = "spotify-userid-key"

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

    var spotifyId: String {
        didSet {
            let defaults = UserDefaults.standard
            defaults.set(spotifyId, forKey: Self.SpotifyIdKey)
            defaults.synchronize()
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
        spotifyId = UserDefaults.standard.string(forKey: Self.SpotifyIdKey) ?? ""
        super.init()
    }

    var isConnected: Bool {
        appRemote.isConnected
    }

    var isValidToken: Bool {
        guard let date = UserDefaults.standard.object(forKey: "AccessTokenDate") as? Date else { return false }
        let expireDate = date.addingTimeInterval(60*60)
        return accessToken != nil && expireDate.compare(Date()) == .orderedDescending
    }

    var isSpotifyAvalaible: Bool {
        guard let url = URL(string: "spotify://user") else { return false }
       return UIApplication.shared.canOpenURL(url)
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
        self.appRemote.authorizeAndPlayURI(uri, asRadio: false, additionalScopes: ["playlist-modify-private",
                                                                                   "playlist-modify-public"])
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

    func queryPlaylists(_ playlist: Playlist) async throws -> SpotifyPlaylistSearchResponse {
        guard let token = accessToken else { throw SpotifySearchError.NoAccessToken }
        let today = DateOperations.shared.todayString
        let searchTerm = "\(playlist.title) (\(today))"
        var components = URLComponents(string: "https://api.spotify.com/v1/search")
        components?.queryItems = [URLQueryItem(name: "q", value: "\(searchTerm)"),
                                  URLQueryItem(name: "type", value: "playlist"),
                                  URLQueryItem(name: "limit", value: "1"),
                                  URLQueryItem(name: "offset", value: "1")]
        guard let searchUrl = components?.url else { throw SpotifySearchError.NotValidSearchRequest }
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
            let json = try JSONDecoder().decode(SpotifyPlaylistSearchResponse.self, from: data)
            return json
        } catch {
            debugPrint(error.localizedDescription)
            if error is DecodingError {
                throw SpotifySearchError.ResponseNotValid
            }
            throw SpotifySearchError.RequestError
        }
    }

    func check(playlist: Playlist) async -> SpotifyPlaylist? {
        let today = DateOperations.shared.todayString
        let searchTerm = "\(playlist.title) (\(today))"
        guard let response = try? await fetchUserPlaylists() else { return nil }
        return response.first { $0.name == searchTerm }
    }

    func search(artist: String, song: String) async throws -> SpotifySearchResponse {
        guard let token = accessToken else { throw SpotifySearchError.NoAccessToken }
        var components = URLComponents(string: "https://api.spotify.com/v1/search")
        components?.queryItems = [URLQueryItem(name: "q", value: "artist:\(artist) track:\(song)"),
                                  URLQueryItem(name: "type", value: "track"),
                                  URLQueryItem(name: "limit", value: "1"),
                                  //URLQueryItem(name: "market", value: spotifyCountry),
                                  URLQueryItem(name: "offset", value: "1")]
        guard let searchUrl = components?.url else { throw SpotifySearchError.NotValidSearchRequest }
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

    func fetchUserPlaylists() async throws -> [SpotifyPlaylist] {
        guard let token = accessToken else { throw SpotifySearchError.NoAccessToken }
        var components = URLComponents(string: "https://api.spotify.com/v1/me/playlists")
        components?.queryItems = [URLQueryItem(name: "limit", value: "50")]
        guard let searchUrl = components?.url else { throw SpotifySearchError.NotValidSearchRequest }
        var searchRequest = URLRequest(url: searchUrl)
        searchRequest.httpMethod = "Get"
        searchRequest.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        do {
            let (data, response) = try await URLSession.shared.data(for: searchRequest)
            guard let httpResponse = response as? HTTPURLResponse,
                httpResponse.statusCode >= 200 && httpResponse.statusCode < 400
            else {
                throw SpotifySearchError.ResponseNotSuccess
            }
            let json = try JSONDecoder().decode(SpotifyPlaylistItems.self, from: data)
            return json.items
        } catch {
            debugPrint(error.localizedDescription)
            if error is DecodingError {
                throw SpotifySearchError.ResponseNotValid
            }
            throw SpotifySearchError.RequestError
        }
    }

    func fetchUser() async throws -> SpotifyUser {
        guard let token = accessToken else { throw SpotifySearchError.NoAccessToken }
        guard let searchUrl = URL(string: "https://api.spotify.com/v1/me") else { throw SpotifySearchError.NotValidSearchRequest }
        var searchRequest = URLRequest(url: searchUrl)
        searchRequest.httpMethod = "Get"
        searchRequest.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        do {
            let (data, response) = try await URLSession.shared.data(for: searchRequest)
            guard let httpResponse = response as? HTTPURLResponse,
                httpResponse.statusCode >= 200 && httpResponse.statusCode < 400
            else {
                throw SpotifySearchError.ResponseNotSuccess
            }
            let json = try JSONDecoder().decode(SpotifyUser.self, from: data)
            return json
        } catch {
            debugPrint(error.localizedDescription)
            if error is DecodingError {
                throw SpotifySearchError.ResponseNotValid
            }
            throw SpotifySearchError.RequestError
        }
    }

    func create(playlist: Playlist) async throws -> SpotifyPlaylist {
        guard !spotifyId.isEmpty else { throw SpotifySearchError.NoUserId }
        let today = DateOperations.shared.todayString
        let searchTerm = "\(playlist.title) (\(today))"
        guard let token = accessToken else { throw SpotifySearchError.NoAccessToken }
        guard let url = URL(string: "https://api.spotify.com/v1/users/\(spotifyId)/playlists") else { throw SpotifySearchError.NotValidSearchRequest }
        var request = URLRequest(url: url)
        request.httpMethod = "Post"
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let playlistDetails = SpotifyPlaylistDetails(name: searchTerm, description: "Generated by PLAIList", isPublic: true)
        let jsonData = try JSONEncoder().encode(playlistDetails)
        request.httpBody = jsonData
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            //print("Spotify json: \(String(data: data, encoding: .utf8))")
            guard let httpResponse = response as? HTTPURLResponse,
                httpResponse.statusCode >= 200 && httpResponse.statusCode < 400
            else {
                throw SpotifySearchError.ResponseNotSuccess
            }
            let spotifyList = try JSONDecoder().decode(SpotifyPlaylist.self, from: data)
            return spotifyList
        } catch {
            debugPrint(error.localizedDescription)
            if error is DecodingError {
                throw SpotifySearchError.ResponseNotValid
            }
            throw SpotifySearchError.RequestError
        }
    }

    func fill(playlist: Playlist, id: String) async throws -> SpotifyPlaylistResult {
        guard let token = accessToken else { throw SpotifySearchError.NoAccessToken }
        guard let url = URL(string: "https://api.spotify.com/v1/playlists/\(id)/tracks") else { throw SpotifySearchError.NotValidSearchRequest }
        let uriList = playlist.songs.compactMap { $0.spotifySong?.uri }
        var request = URLRequest(url: url)
        request.httpMethod = "Post"
        request.addValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let playlistDetails = SpotifyPlaylistTracks(uris: uriList, position: 0)
        let jsonData = try JSONEncoder().encode(playlistDetails)
        request.httpBody = jsonData
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            //print("Spotify json: \(String(data: data, encoding: .utf8))")
            guard let httpResponse = response as? HTTPURLResponse,
                httpResponse.statusCode >= 200 && httpResponse.statusCode < 400
            else {
                throw SpotifySearchError.ResponseNotSuccess
            }
            let spotifyListResult = try JSONDecoder().decode(SpotifyPlaylistResult.self, from: data)
            return spotifyListResult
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
        Task {
            do {
                let user = try await fetchUser()
                spotifyId = user.id
            }
            catch {
                print("spotify user id error \(error.localizedDescription)")
            }
        }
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
        let currentSong = playlist.songs.first { listSong in
            listSong.spotifySong?.uri == playerState.track.uri
        }
        if currentSong == nil {
            if let selected {
               let index = playlist.songs.firstIndex(where: { listSong in
                    selected.spotifySong?.uri == listSong.spotifySong?.uri
                })
                if let index, playlist.songs.endIndex > index {
                    let nextSong = playlist.songs.index(after: index)
                    playSelected(playlist.songs[nextSong])
                }
            }
        } else {
            selected = currentSong
            if let selected {
                FirebaseAnalytics.sendPlaying(track: selected)
            }
        }

    }
}
