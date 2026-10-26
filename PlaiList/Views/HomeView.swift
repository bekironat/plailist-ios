//
//  HomeView.swift
//  PlaiList
//
//  Redesigned for PlaiList v2 — Apple Music Minimalist DJ Studio Mixer.
//

import AppTrackingTransparency
import SwiftUI
import UserNotifications

struct HomeView: View {
    @Environment(\.router) var router
    @Environment(\.aiService) var aiService
    @EnvironmentObject var viewModel: ViewModel

    @State private var showGeneratedPreview: Bool = false
    @State private var showProviderPlaylist: Bool = false
    @State private var showOnboardingGuide: Bool = false
    @State private var alertMessage: AlertMessage?

    private let moodColumns = [
        GridItem(.adaptive(minimum: 108, maximum: 160), spacing: 10)
    ]

    private let genreColumns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

    private let subgenreColumns = [
        GridItem(.adaptive(minimum: 112, maximum: 180), spacing: 8)
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.background.ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    studioHeader()
                    quickVibesSection()
                    moodSection()
                    genreAndSubgenreSection()
                    tempoAndRhythmCard()
                    lyricsThemeSection()
                    discoveryVarianceCard()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 180)
            }

            stickyBottomStudioDock()
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear(perform: onViewAppear)
        .navigationDestination(isPresented: $showGeneratedPreview) {
            if let result = viewModel.generativeResult {
                ScrollView(.vertical, showsIndicators: false) {
                    PlaylistPreviewView(result: result, showPlaylist: $showProviderPlaylist)
                        .environmentObject(viewModel)
                }
                .background(Color.background.ignoresSafeArea())
            }
        }
        .navigationDestination(isPresented: $showProviderPlaylist) {
            if let model = viewModel.playlist {
                router.route(to: .playlist(list: model))
                    .environmentObject(viewModel)
            }
        }
        .alert(item: $alertMessage) { item in
            Alert(
                title: Text(item.name),
                message: Text(item.message),
                dismissButton: .cancel(Text("OK".localized))
            )
        }
        .fullScreenCover(isPresented: $showOnboardingGuide) {
            OnboardingView(show: $showOnboardingGuide)
        }
    }

    // MARK: - 1. Studio Header

    @ViewBuilder
    private func studioHeader() -> some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "waveform.badge.magnifyingglass")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.appPrimary)

                Text("PLAIList")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.appText)
            }

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(red: 0.0, green: 0.86, blue: 0.91))
                Text(aiService.availabilityStatusLabel.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(0.6)
                    .foregroundStyle(Color.appText)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(Color.appSecondary)
                    .overlay(
                        Capsule()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.appPrimary,
                                        Color(red: 0.54, green: 0.31, blue: 1.0),
                                        Color(red: 0.0, green: 0.86, blue: 0.91)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1.2
                            )
                    )
            )

            Button {
                showOnboardingGuide = true
            } label: {
                Image(systemName: "questionmark.circle")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(width: 34, height: 34)
                    .background(
                        Circle()
                            .fill(Color.appSecondary)
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
                            )
                    )
            }
            .accessibilityLabel("How to Use Studio")
        }
    }

    // MARK: - 2. Quick Vibes Preset Carousel

    @ViewBuilder
    private func quickVibesSection() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Quick Vibes")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.appText)
                    Text("Instant Neural Presets")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.55))
                }
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        viewModel.randomizeCriteria()
                    }
                } label: {
                    HStack(spacing: 5) {
                        Text("Auto-Tune")
                            .font(.system(size: 13, weight: .semibold))
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(Color.appPrimary)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(PlaylistPreset.allPresets) { preset in
                        let isSelected = viewModel.selectedPresetId == preset.id
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                viewModel.applyPreset(preset)
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 18) {
                                HStack {
                                    HStack(spacing: 4) {
                                        if isSelected {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 11, weight: .bold))
                                        }
                                        Text(isSelected ? "Active" : "Preset")
                                            .font(.system(size: 11, weight: .bold))
                                    }
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(
                                        Capsule()
                                            .fill(isSelected ? Color.appPrimary : Color.white.opacity(0.14))
                                    )

                                    Spacer()

                                    HStack(spacing: 4) {
                                        Image(systemName: "speedometer")
                                            .font(.system(size: 10))
                                            .foregroundStyle(Color(red: 0.0, green: 0.86, blue: 0.91))
                                        Text("\(preset.bpm) BPM")
                                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                                            .foregroundStyle(.white)
                                    }
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(Color.black.opacity(0.45)))
                                }

                                Spacer(minLength: 4)

                                HStack(alignment: .bottom) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(spacing: 6) {
                                            Image(systemName: preset.icon)
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundStyle(Color.appPrimary)
                                            Text(preset.title)
                                                .font(.system(size: 17, weight: .bold, design: .rounded))
                                                .foregroundStyle(.white)
                                        }
                                        Text(preset.subtitle)
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundStyle(Color.white.opacity(0.68))
                                    }
                                    Spacer()
                                    Image(systemName: "waveform")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [Color.appPrimary, Color(red: 0.0, green: 0.86, blue: 0.91)],
                                                startPoint: .bottom,
                                                endPoint: .top
                                            )
                                        )
                                }
                            }
                            .padding(16)
                            .frame(width: 228, height: 126)
                            .background(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: preset.gradientColors,
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .strokeBorder(
                                        isSelected ? Color.appPrimary : Color.white.opacity(0.1),
                                        lineWidth: isSelected ? 2 : 1
                                    )
                            )
                            .shadow(
                                color: isSelected ? Color.appPrimary.opacity(0.28) : .clear,
                                radius: 12,
                                x: 0,
                                y: 4
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }

    // MARK: - 3. Mood Atmosphere Section

    @ViewBuilder
    private func moodSection() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Mood Atmosphere")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.appText)
                Spacer()
                HStack(spacing: 5) {
                    Circle()
                        .fill(Color(red: 0.0, green: 0.86, blue: 0.91))
                        .frame(width: 6, height: 6)
                    Text("Multi-select enabled")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.55))
                }
            }

            LazyVGrid(columns: moodColumns, spacing: 10) {
                ForEach(PlaylistMood.allCases) { mood in
                    let isSelected = viewModel.criteria.moods.contains(mood)
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            viewModel.selectedPresetId = nil
                            viewModel.criteria.toggleMood(mood)
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: mood.icon)
                                .font(.system(size: 12, weight: .bold))
                            Text(mood.rawValue)
                                .font(.system(size: 14, weight: .semibold))
                                .lineLimit(1)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 10)
                        .background(
                            Capsule()
                                .fill(isSelected ? Color.appPrimary : Color.appSecondary)
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(
                                    isSelected ? Color.appPrimary : Color.white.opacity(0.08),
                                    lineWidth: 1
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 4. Genre & Dynamic Subgenre Section

    @ViewBuilder
    private func genreAndSubgenreSection() -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Genre & Roots")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.appText)
                Spacer()
                Text("\(viewModel.criteria.genres.count) Selected")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(Color(red: 0.54, green: 0.31, blue: 1.0))
            }

            LazyVGrid(columns: genreColumns, spacing: 8) {
                ForEach(PlaylistGenre.allCases) { genre in
                    let isSelected = viewModel.criteria.genres.contains(genre)
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.selectedPresetId = nil
                            viewModel.criteria.toggleGenre(genre)
                        }
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: genre.icon)
                                .font(.system(size: 13, weight: .bold))
                            Text(genre.rawValue)
                                .font(.system(size: 12, weight: .semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(isSelected ? Color.appPrimary : Color.appSecondary)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(
                                    isSelected ? Color.white.opacity(0.35) : Color.white.opacity(0.07),
                                    lineWidth: 1
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            // Dynamic Subgenre Drawer
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "point.3.connected.trianglepath.dotted")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color(red: 0.54, green: 0.31, blue: 1.0))
                    Text("Revealed Subgenres")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.85))
                    Spacer()
                    Text("NEURAL DEPTH: HIGH")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.white.opacity(0.45))
                }

                LazyVGrid(columns: subgenreColumns, spacing: 8) {
                    ForEach(viewModel.criteria.availableSubgenres, id: \.self) { subgenre in
                        let isSubSelected = viewModel.criteria.subgenres.contains(subgenre)
                        Button {
                            withAnimation(.easeInOut(duration: 0.16)) {
                                viewModel.selectedPresetId = nil
                                viewModel.criteria.toggleSubgenre(subgenre)
                            }
                        } label: {
                            HStack(spacing: 5) {
                                if isSubSelected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 10, weight: .bold))
                                }
                                Text(subgenre)
                                    .font(.system(size: 12, weight: .semibold))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(isSubSelected ? Color.black : Color.white.opacity(0.85))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .padding(.horizontal, 10)
                            .background(
                                Capsule()
                                    .fill(isSubSelected ? Color.white : Color.white.opacity(0.07))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.appSecondary)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - 5. Tempo & Rhythm Audio Engine Card

    @ViewBuilder
    private func tempoAndRhythmCard() -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                ZStack {
                    Circle()
                        .fill(Color.appPrimary.opacity(0.18))
                        .frame(width: 38, height: 38)
                    Image(systemName: "slider.vertical.3")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.appPrimary)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Tempo & Rhythm Engine")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.appText)
                    Text("BPM Synchronization")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.55))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(Int(viewModel.criteria.targetBPM)) BPM")
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.appText)
                    Text("\(viewModel.criteria.tempoRange.rawValue) Range")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(red: 0.0, green: 0.86, blue: 0.91))
                }
            }

            // 4-way BPM Range Picker
            HStack(spacing: 6) {
                ForEach(TempoRange.allCases) { range in
                    let isSelected = viewModel.criteria.tempoRange == range
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            viewModel.selectedPresetId = nil
                            viewModel.criteria.selectTempoRange(range)
                        }
                    } label: {
                        VStack(spacing: 2) {
                            Text(range.bpmLabel)
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundStyle(isSelected ? Color.white.opacity(0.9) : Color.white.opacity(0.45))
                            Text(range.rawValue)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(isSelected ? Color.appPrimary : Color.clear)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.black.opacity(0.35))
            )

            // Fine-tune BPM Slider
            VStack(spacing: 6) {
                Slider(
                    value: Binding(
                        get: { viewModel.criteria.targetBPM },
                        set: { newBPM in
                            viewModel.selectedPresetId = nil
                            viewModel.criteria.targetBPM = newBPM
                            viewModel.criteria.tempoRange = TempoRange.from(bpm: newBPM)
                        }
                    ),
                    in: 60...175,
                    step: 1
                )
                .tint(Color.appPrimary)

                HStack {
                    Text("60 BPM")
                    Spacer()
                    Text("Target: \(Int(viewModel.criteria.targetBPM)) BPM")
                        .foregroundStyle(Color.white.opacity(0.75))
                    Spacer()
                    Text("175 BPM")
                }
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.45))
            }

            // Rhythm Signature Pattern
            VStack(alignment: .leading, spacing: 10) {
                Text("Rhythm Signature Pattern")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.75))

                LazyVGrid(columns: subgenreColumns, spacing: 8) {
                    ForEach(RhythmStyle.allCases) { style in
                        let isSelected = viewModel.criteria.rhythm == style
                        Button {
                            withAnimation(.easeInOut(duration: 0.16)) {
                                viewModel.selectedPresetId = nil
                                viewModel.criteria.rhythm = style
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "music.note")
                                    .font(.system(size: 11, weight: .bold))
                                Text(style.rawValue)
                                    .font(.system(size: 12, weight: .semibold))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(isSelected ? Color.black : Color.white.opacity(0.85))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .padding(.horizontal, 10)
                            .background(
                                Capsule()
                                    .fill(isSelected ? Color.white : Color.white.opacity(0.07))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.appSecondary)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }

    // MARK: - 6. Lyrical Direction Section

    @ViewBuilder
    private func lyricsThemeSection() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Lyrical Direction")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.appText)
                Spacer()
                Text("Theme Alignment")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.55))
            }

            LazyVGrid(columns: moodColumns, spacing: 10) {
                ForEach(LyricsTheme.allCases) { theme in
                    let isSelected = viewModel.criteria.lyricsTheme == theme
                    Button {
                        withAnimation(.easeInOut(duration: 0.16)) {
                            viewModel.selectedPresetId = nil
                            viewModel.criteria.lyricsTheme = theme
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: theme.icon)
                                .font(.system(size: 12, weight: .bold))
                            Text(theme.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .padding(.horizontal, 10)
                        .background(
                            Capsule()
                                .fill(isSelected ? Color.appPrimary : Color.appSecondary)
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(
                                    isSelected ? Color.appPrimary : Color.white.opacity(0.08),
                                    lineWidth: 1
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 7. Discovery Variance Slider Card

    @ViewBuilder
    private func discoveryVarianceCard() -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Discovery Variance")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.appText)
                    Text("Familiarity vs. Underground Digging")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.55))
                }
                Spacer()
                Text(viewModel.criteria.varianceTier.rawValue)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color(red: 0.0, green: 0.86, blue: 0.91))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color(red: 0.0, green: 0.86, blue: 0.91).opacity(0.14))
                            .overlay(
                                Capsule()
                                    .strokeBorder(Color(red: 0.0, green: 0.86, blue: 0.91).opacity(0.4), lineWidth: 1)
                            )
                    )
            }

            Slider(
                value: Binding(
                    get: { viewModel.criteria.variance },
                    set: { newValue in
                        viewModel.selectedPresetId = nil
                        viewModel.criteria.variance = newValue
                    }
                ),
                in: 0.0...1.0
            )
            .tint(Color(red: 0.0, green: 0.86, blue: 0.91))

            HStack {
                Text("Chart Hits & Favs")
                Spacer()
                Text("Curated Gems")
                    .foregroundStyle(Color.white.opacity(0.85))
                Spacer()
                Text("Deep Cuts & Rare")
            }
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Color.white.opacity(0.5))
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.appSecondary)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }

    // MARK: - 8. Sticky Bottom Studio Bar

    @ViewBuilder
    private func stickyBottomStudioDock() -> some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "waveform.path")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color(red: 0.0, green: 0.86, blue: 0.91))

                Text(PlaylistPromptBuilder.buildSummaryLine(from: viewModel.criteria))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.85))
                    .lineLimit(1)

                Spacer()

                Text("SYNTH READY")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color(red: 0.0, green: 0.86, blue: 0.91))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.55))
                    .overlay(
                        Capsule()
                            .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )

            Button {
                generatePlaylist()
            } label: {
                HStack(spacing: 10) {
                    if viewModel.loading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "sparkles")
                            .font(.system(size: 18, weight: .bold))
                    }

                    VStack(spacing: 2) {
                        Text(viewModel.loading ? "Synthesizing Mix & Live Charts..." : "Generate Playlist (15 Tracks)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                        Text("On-Device Neural Engine · Live Apple Music & YouTube Trends")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.82))
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.22, blue: 0.30),
                                    Color.appPrimary
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                )
                .shadow(color: Color.appPrimary.opacity(0.45), radius: 16, x: 0, y: 6)
            }
            .disabled(viewModel.loading)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, viewModel.showMiniPlayer ? 76 : 12)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()
        )
    }

    // MARK: - Actions

    private func onViewAppear() {
        viewModel.stopPlaying()
        Task {
            let center = UNUserNotificationCenter.current()
            let status = await center.notificationSettings().authorizationStatus
            if ATTrackingManager.trackingAuthorizationStatus != .notDetermined && status == .notDetermined {
                let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
                _ = try? await center.requestAuthorization(options: authOptions)
            }
        }
    }

    private func generatePlaylist() {
        Task {
            do {
                viewModel.loading = true
                let results = try await aiService.generatePlaylist(for: viewModel.criteria)
                viewModel.generativeResult = results
                FirebaseAnalytics.sendGenerative(result: results)
                viewModel.loading = false
                showGeneratedPreview = true
            } catch {
                viewModel.loading = false
                let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
                FirebaseAnalytics.sendError(
                    text: message,
                    for: PlaylistPromptBuilder.buildSummaryLine(from: viewModel.criteria)
                )
                alertMessage = AlertMessage(
                    name: "Generation Error".localized,
                    message: message
                )
            }
        }
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .environmentObject(ViewModel())
    }
}
