//
//  EnvironmentExtensions.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.02.2024.
//
import SwiftUI

private struct GenerativeServiceKey: EnvironmentKey {
    static let defaultValue = AppleIntelligenceService()
}

private struct RouterNavigation: EnvironmentKey {
    static let defaultValue = NavigationRouter()
}

private struct MetricsDevice: EnvironmentKey {
    static let defaultValue = DeviceMetrics()
}

extension EnvironmentValues {

    var aiService: AppleIntelligenceService {
        get { self[GenerativeServiceKey.self] }
        set { self[GenerativeServiceKey.self] = newValue }
    }

    var geminiService: AppleIntelligenceService {
        get { self[GenerativeServiceKey.self] }
        set { self[GenerativeServiceKey.self] = newValue }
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
