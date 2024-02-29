//
//  EnvironmentValues.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.02.2024.
//
import SwiftUI

private struct GenerativeService: EnvironmentKey {
    static let defaultValue = GeminiService()
}

private struct RouterNavigation: EnvironmentKey {
    static let defaultValue = NavigationRouter()
}

private struct MetricsDevice: EnvironmentKey {
    static let defaultValue = DeviceMetrics()
}

extension EnvironmentValues {

    var geminiService: GeminiService {
        get { self[GenerativeService.self] }
        set { self[GenerativeService.self] = newValue }
    }

    var router: NavigationRouter {
        get { self[RouterNavigation.self] }
        set { self[RouterNavigation.self] = newValue }
    }

    var metrics: DeviceMetrics {
        get { self[MetricsDevice.self] }
        set { self[MetricsDevice.self] = newValue }
    }
}
