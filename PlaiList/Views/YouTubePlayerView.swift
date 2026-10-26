//
//  YouTubePlayerView.swift
//  PlaiList
//
//  Created by Gemini CLI on 12.03.2026.
//

import SwiftUI
import WebKit

struct YouTubePlayerView: UIViewRepresentable {
    let videoId: String
    var isPlaying: Bool = true

    final class Coordinator {
        var loadedVideoId: String?
        var isPlaying: Bool = true
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        if context.coordinator.loadedVideoId != videoId {
            context.coordinator.loadedVideoId = videoId
            context.coordinator.isPlaying = isPlaying

            let origin = "https://com.onat.plailist"
            guard
                let url = URL(
                    string:
                        "https://www.youtube.com/embed/\(videoId)?playsinline=1&autoplay=1&enablejsapi=1&rel=0&origin=\(origin)"
                )
            else {
                return
            }
            var request = URLRequest(url: url)
            request.setValue(origin, forHTTPHeaderField: "Referer")
            uiView.load(request)
        } else if context.coordinator.isPlaying != isPlaying {
            context.coordinator.isPlaying = isPlaying
            let command = isPlaying ? "playVideo" : "pauseVideo"
            let js =
                "window.postMessage(JSON.stringify({event:'command',func:'\(command)',args:''}), '*');"
            uiView.evaluateJavaScript(js, completionHandler: nil)
        }
    }
}
