//
//  OnboardingScreenView.swift
//  PlaiList
//
//  Created by Bekir AKIN on 22.03.2024.
//

import SwiftUI

struct OnboardingScreenView: View {
    let onboarding: TabScreen

    private let cardSurface = Color(red: 0.11, green: 0.11, blue: 0.118)
    private let elevatedSurface = Color(red: 0.145, green: 0.145, blue: 0.16)
    private let accentCrimson = Color(red: 0.98, green: 0.141, blue: 0.235)
    private let accentViolet = Color(red: 0.541, green: 0.310, blue: 1.0)
    private let accentCyan = Color(red: 0.0, green: 0.859, blue: 0.914)

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 4)

            // Studio Visual Illustration Card
            studioPreviewCard
                .frame(maxWidth: .infinity)
                .frame(height: 310)

            // Step Badge + Editorial Title + Usage Guide
            VStack(spacing: 12) {
                HStack(spacing: 6) {
                    Image(systemName: onboarding.icon)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(accentCrimson)
                    Text(onboarding.badge)
                        .font(.system(size: 11, weight: .heavy))
                        .tracking(1.1)
                        .foregroundStyle(accentCrimson)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule(style: .continuous)
                        .fill(accentCrimson.opacity(0.14))
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(accentCrimson.opacity(0.35), lineWidth: 1)
                        )
                )

                Text(onboarding.title)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(onboarding.text)
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(.white.opacity(0.68))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 6)
            }

            Spacer(minLength: 4)
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Studio Feature Preview Cards

    @ViewBuilder
    private var studioPreviewCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(cardSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.16),
                                    accentCrimson.opacity(0.28),
                                    accentViolet.opacity(0.18),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.45), radius: 20, x: 0, y: 10)

            switch onboarding {
            case .screen1:
                screen1MixerArtwork
            case .screen2:
                screen2TempoVarianceArtwork
            case .screen3:
                screen3AppleIntelligenceArtwork
            case .screen4:
                screen4LiveTrendsProviderArtwork
            case .screen5:
                screen5LibraryAlertsArtwork
            }
        }
    }

    // MARK: Screen 1 — Quick Vibes, Mood & Genre Selector

    private var screen1MixerArtwork: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Preset Vibe Card
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("QUICK VIBE PRESET")
                            .font(.system(size: 9, weight: .heavy))
                            .tracking(0.8)
                            .foregroundStyle(.white.opacity(0.9))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(accentCrimson))
                        Spacer()
                        Text("122 BPM")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(accentCyan)
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "car.fill")
                            .foregroundStyle(accentCrimson)
                        Text("Late Night Drive")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    Text("Synthwave • Dream Pop • Electro Noir")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.65))
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                accentViolet.opacity(0.35),
                                accentCrimson.opacity(0.22),
                                elevatedSurface,
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(accentCrimson.opacity(0.6), lineWidth: 1.2)
                    )
            )

            // Mood Pills
            VStack(alignment: .leading, spacing: 7) {
                Text("1. SELECT MOOD ATMOSPHERE")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.9)
                    .foregroundStyle(.white.opacity(0.5))

                HStack(spacing: 8) {
                    previewPill(icon: "sparkles", title: "Euphoric", active: true)
                    previewPill(icon: "wind", title: "Chill", active: true)
                    previewPill(icon: "bolt.fill", title: "Energetic", active: false)
                }
            }

            // Genre & Dynamic Subgenre Chips
            VStack(alignment: .leading, spacing: 7) {
                Text("2. PICK GENRE & DYNAMIC SUBGENRES")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.9)
                    .foregroundStyle(.white.opacity(0.5))

                HStack(spacing: 8) {
                    previewChip(title: "Electronic / Dance", color: accentCrimson)
                    previewChip(title: "Synthwave", color: accentViolet)
                    previewChip(title: "Dream Pop", color: accentCyan)
                }
            }
        }
        .padding(20)
    }

    // MARK: Screen 2 — Tempo BPM, Rhythm & Discovery Variance

    private var screen2TempoVarianceArtwork: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Tempo BPM Card
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("Tempo & BPM", systemImage: "metronome.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    Text("122 BPM • Upbeat")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(accentCrimson)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 6)
                        Capsule()
                            .fill(accentCrimson)
                            .frame(width: geo.size.width * 0.58, height: 6)
                        Circle()
                            .fill(.white)
                            .frame(width: 16, height: 16)
                            .offset(x: geo.size.width * 0.58 - 8)
                    }
                }
                .frame(height: 16)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(elevatedSurface)
            )

            // Rhythm & Lyrics Row
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("RHYTHM GROOVE")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white.opacity(0.5))
                    HStack(spacing: 5) {
                        Image(systemName: "waveform.path.ecg")
                            .font(.system(size: 11))
                            .foregroundStyle(accentCyan)
                        Text("Driving Pulse")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(elevatedSurface)
                )

                VStack(alignment: .leading, spacing: 4) {
                    Text("LYRICS THEME")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white.opacity(0.5))
                    HStack(spacing: 5) {
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(accentViolet)
                        Text("Nightlife")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(elevatedSurface)
                )
            }

            // Discovery Variance Card
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("DISCOVERY VARIANCE")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(0.8)
                        .foregroundStyle(.white.opacity(0.55))
                    Spacer()
                    Text("65% • High Discovery")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(accentCyan)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 6)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [accentCrimson, accentViolet, accentCyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * 0.65, height: 6)
                        Circle()
                            .fill(.white)
                            .frame(width: 16, height: 16)
                            .offset(x: geo.size.width * 0.65 - 8)
                    }
                }
                .frame(height: 16)

                HStack {
                    Text("0% Chart Hits")
                    Spacer()
                    Text("50% Balanced")
                    Spacer()
                    Text("100% Deep Cuts")
                }
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.white.opacity(0.45))
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(elevatedSurface)
            )
        }
        .padding(20)
    }

    // MARK: Screen 3 — On-Device Apple Intelligence

    private var screen3AppleIntelligenceArtwork: some View {
        VStack(spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: "apple.intelligence")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(accentCyan)
                Text("APPLE INTELLIGENCE • ON-DEVICE MODEL")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(0.9)
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule(style: .continuous)
                    .fill(elevatedSurface)
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [accentCrimson, accentViolet, accentCyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1.2
                            )
                    )
            )

            // Neural Core Visual
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                accentCrimson.opacity(0.35),
                                accentViolet.opacity(0.20),
                                .clear,
                            ],
                            center: .center,
                            startRadius: 8,
                            endRadius: 72
                        )
                    )
                    .frame(width: 130, height: 130)

                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [accentCrimson, accentViolet, accentCyan],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
                    .frame(width: 84, height: 84)

                Image(systemName: "waveform.badge.magnifyingglass")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(.white)
            }

            // Synthesized Prompt Preview Bar
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("AUTO-SYNTHESIZED DJ BRIEF")
                        .font(.system(size: 9, weight: .heavy))
                        .tracking(0.8)
                        .foregroundStyle(accentCyan)
                    Spacer()
                    Label("Private & Local", systemImage: "lock.shield.fill")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.green)
                }
                Text("\"Curate 15 Euphoric + Chill Electronic tracks (Synthwave, Dream Pop) around 122 BPM with Driving Pulse rhythm...\"")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.8))
                    .lineLimit(2)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(elevatedSurface)
            )
        }
        .padding(20)
    }

    // MARK: Screen 4 — Live Charts & Apple Music / YouTube Playlists

    private var screen4LiveTrendsProviderArtwork: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Live Trend Sources
            HStack(spacing: 6) {
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(accentCrimson)
                Text("LIVE INTERNET MUSIC TRENDS")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(0.8)
                    .foregroundStyle(.white.opacity(0.7))
            }

            // Sample Track Rows with Source Badges
            VStack(spacing: 8) {
                sampleTrackRow(
                    num: "01",
                    title: "Midnight City",
                    artist: "M83 • Hurry Up, We're Dreaming",
                    badge: "Top Chart",
                    badgeColor: accentCrimson
                )
                sampleTrackRow(
                    num: "02",
                    title: "After Dark",
                    artist: "Mr.Kitty • Time",
                    badge: "Trending",
                    badgeColor: accentViolet
                )
                sampleTrackRow(
                    num: "03",
                    title: "Nightcall",
                    artist: "Kavinsky • OutRun",
                    badge: "New Release",
                    badgeColor: Color(red: 0.2, green: 0.84, blue: 0.55)
                )
            }

            // Side-by-side Provider Conversion Buttons
            HStack(spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "applelogo")
                        .font(.system(size: 13, weight: .bold))
                    Text("Apple Music")
                        .font(.system(size: 13, weight: .bold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(accentCrimson)
                )

                HStack(spacing: 6) {
                    Image(systemName: "play.rectangle.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color(red: 1.0, green: 0.2, blue: 0.2))
                    Text("YouTube Mix")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(elevatedSurface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.white.opacity(0.18), lineWidth: 1)
                        )
                )
            }
        }
        .padding(20)
    }

    // MARK: Screen 5 — Library & Notifications

    private var screen5LibraryAlertsArtwork: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Saved Mixes Library", systemImage: "music.note.list")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                Text("iCloud Synced")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(accentCyan)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(accentCyan.opacity(0.14)))
            }

            savedMixRow(
                title: "Neon Horizon Synthwave",
                subtitle: "15 tracks • Euphoric • 122 BPM",
                color: accentCrimson
            )
            savedMixRow(
                title: "High-Octane Cardio Rush",
                subtitle: "15 tracks • Workout • 140 BPM",
                color: accentViolet
            )

            // Notification Banner Preview
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(accentCrimson.opacity(0.2))
                        .frame(width: 38, height: 38)
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(accentCrimson)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Weekly Trending Drops Ready")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Tap Continue below to enable fresh vibe alerts")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.6))
                }
                Spacer()
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(elevatedSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(accentCrimson.opacity(0.4), lineWidth: 1)
                    )
            )
        }
        .padding(20)
    }

    // MARK: - Helper Subviews

    private func previewPill(icon: String, title: String, active: Bool) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
            Text(title)
                .font(.system(size: 12, weight: .semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(
            Capsule(style: .continuous)
                .fill(active ? accentCrimson : elevatedSurface)
        )
    }

    private func previewChip(title: String, color: Color) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(color.opacity(0.24))
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(color.opacity(0.6), lineWidth: 1)
                    )
            )
    }

    private func sampleTrackRow(
        num: String,
        title: String,
        artist: String,
        badge: String,
        badgeColor: Color
    ) -> some View {
        HStack(spacing: 10) {
            Text(num)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(accentCrimson)
                .frame(width: 20, alignment: .leading)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(artist)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(1)
            }

            Spacer()

            Text(badge)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(badgeColor)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(
                    Capsule(style: .continuous)
                        .fill(badgeColor.opacity(0.16))
                )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(elevatedSurface)
        )
    }

    private func savedMixRow(title: String, subtitle: String, color: Color) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(color.opacity(0.28))
                    .frame(width: 40, height: 40)
                Image(systemName: "waveform")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(elevatedSurface)
        )
    }
}

#Preview {
    OnboardingScreenView(onboarding: .screen1)
        .background(Color(red: 0.075, green: 0.075, blue: 0.082))
}
