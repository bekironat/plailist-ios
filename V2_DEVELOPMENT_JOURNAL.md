# PlaiList v2 — Development Journal, Implementation Plan & Cross-Platform (iOS / Android) Blueprint

> **Purpose**: This document tracks the step-by-step v2 redesign & rewrite of **PlaiList** on iOS (`v2/base` and `v2/step*` branches) and serves as the shared specification and architecture reference for the upcoming **Android** version.

---

## 1. Git Branching & Step Strategy

Base branch: `v2/base` (branched from the final v1 snapshot on `youtube`).
Each milestone is developed on a dedicated `v2/stepN` branch, verified via automated build & unit/verification tests, logged in this journal, and merged back into `v2/base`:

- [x] **Snapshot v1 & Initialize `v2/base`**: Commit v1 state, add `.gitignore`, create `v2/base` and `V2_DEVELOPMENT_JOURNAL.md`.
- [x] **`v2/step1` — Design System, Stitch UI Blueprints, New App Icon & Structured Criteria Model**:
  - Generate UI screens via Google Stitch (`StitchMCP`) in an **Apple Music Inspired Minimalist** aesthetic (clean light/dark adaptive layout with `#FA243C` crimson/coral accents).
  - Generate and install the new minimalist 1024×1024 App Icon (`AppIcon.appiconset`).
  - Implement `PlaylistCriteria.swift` (7 selection dimensions: Mood, Genre, Subgenre, Tempo, Rhythm, Lyrics Theme, Variance Level + Quick Preset Vibes) and `PlaylistPromptBuilder`.
  - Fix `PlaylistItem` equality bug and add track source badges (`Trending`, `Top Chart`, `AI Pick`, `Deep Cut`).
- [x] **`v2/step2` — Live Internet Music Trends Service & On-Device Apple Intelligence Agent (`FoundationModels`)**:
  - Upgrade iOS deployment target to `26.0` and remove `FirebaseAI` / `FirebaseAILogic` / `GeminiService.swift`.
  - Implement `MusicTrendsService.swift` combining:
    1. Apple Music Public RSS & iTunes Search API (Top Charts & New Releases — zero auth required).
    2. MusicKit Catalog Charts (`MusicCatalogChartsRequest`).
    3. YouTube Trending Music (`YouTubeManager` extension for `chart=mostPopular`, `videoCategoryId=10`).
  - Implement `AppleIntelligenceService.swift` using Apple's on-device `FoundationModels` (`SystemLanguageModel`, `LanguageModelSession`, `@Generable`, `@Guide`, and `Tool` definitions `FetchTrendingChartsTool` & `FetchNewReleasesTool`), plus deterministic live-chart fallback when running on a Simulator without Apple Intelligence enabled.
- [x] **`v2/step3` — DJ Studio Mixer UI Rewrite (`HomeView`, `PlaylistPreviewView`, `OnboardingView`)**:
  - Rewrite `HomeView.swift` as a single-screen **DJ Studio / Mixer** dashboard (Preset Vibes carousel, Mood pills, Genre & dynamic Subgenre chips, Tempo & Variance sliders/pickers, Rhythm & Lyrics Theme selectors, live prompt summary bar, and Generate CTA).
  - Redesign `PlaylistPreviewView.swift` and `SavedPromptsView.swift` with Apple Music minimalist styling and criteria badges.
  - Update `OnboardingView.swift` for v2 features.
- [x] **`v2/step4` — Real Provider Playlist Fixes (Apple Music & YouTube), Concurrent Matching & Player Polish**:
  - Fix `PlaylistItem` equality bug (`lhs.id == rhs.id`).
  - Fix `PlaylistView.swift` and `SongView` so YouTube playlists display matched videos, thumbnails, and channel names, and remove legacy Spotify references.
  - Optimize `ViewModel.swift` to match songs concurrently via `withTaskGroup` while preserving track order.
  - Polish `PlayerView.swift` and `MiniPlayer.swift` in the new Apple Music minimalist design.
- [x] **`v2/step5` — Onboarding Screens & Launch Screen Redesign**:
  - Replace legacy v1 screenshot-based onboarding (`OnboardingScreenView.swift` & `OnboardingView.swift`) with interactive-style Dark Studio feature preview cards (`#131315` obsidian canvas, `#1C1C1E` frosted cards, `#FA243C` crimson, `#8A4FFF` violet, `#00DBE9` cyan accents) and 5-step Studio usage instructions.
  - Add a `?` ("How to Use Studio") button in the `HomeView.swift` header so users can reopen the onboarding guide anytime.
  - Redesign `Launch Screen.storyboard` and `Assets.xcassets/logo.imageset` in the Apple Music Minimalist Dark Studio theme (`#131315` obsidian canvas, centered v2 `logo` brand mark, `PLAIList` heavy title, and `AI DJ STUDIO • APPLE INTELLIGENCE` subtitle).
- [x] **`v2/android` — Complete Android Studio Port (`android/`)**:
  - Transform the iOS v2 project into a native Kotlin + Jetpack Compose + Material 3 Android project inside `android/` on branch `v2/android` (AGP `8.7.3`, Kotlin `2.0.21`, `compileSdk 35`, `minSdk 26`).
  - Eliminate the deprecated Apple Music Android SDK (`applemusic-sdk`) and use **YouTube & YouTube Music** for playback (in-app embedded YouTube IFrame WebView player with `Referer` origin header + one-tap `watch_videos?video_ids=...` queue deep link + YouTube Music launcher), while keeping standard public REST APIs (`rss.applemarketingtools.com` & `itunes.apple.com/search`) for live chart trends and 400×400 artwork.
  - Port `PlaylistCriteria`, `PlaylistPromptBuilder`, `MusicTrendsRepository`, `YouTubeRepository`, `OnDeviceAIService` (Google AI Edge / Gemini Nano + Live Trends synthesis fallback), `PlaiListDatabase` (Room local persistence), `StudioViewModel`, and all 5 Jetpack Compose screens (`StudioMixerScreen`, `MixPreviewScreen`, `PlaylistScreen`, `SavedMixesScreen`, `OnboardingDialog`) + `PlayerBottomSheet` and `MiniPlayerBar`.

---

## 2. Shared Cross-Platform Specification (For Android Port)

### 2.1 Core Product Flow (No Chat UI)
1. **Preset or Custom Studio Selection**: User taps a quick **Preset Vibe** or customizes 7 dimensions on the single-screen **DJ Studio Mixer**:
   - **Mood**: `Euphoric`, `Chill`, `Energetic`, `Melancholic`, `Focus`, `Romantic`, `Dark & Moody`, `Nostalgic`, `Workout`, `Feel-Good`
   - **Genre**: `Pop`, `Rock`, `Hip-Hop / Rap`, `Electronic / Dance`, `R&B / Soul`, `Indie / Alternative`, `Metal`, `Jazz`, `Classical`, `Latin`, `Country`, `K-Pop`
   - **Subgenre**: Dynamically filtered list of 4–6 subgenres per chosen Genre.
   - **Tempo**: `Downtempo (60–90 BPM)`, `Mid-Tempo (90–115 BPM)`, `Upbeat (115–135 BPM)`, `High-Octane (135+ BPM)`
   - **Rhythm**: `Four-on-the-Floor`, `Syncopated & Funky`, `Acoustic & Organic`, `Driving Pulse`, `Breakbeat / Trap`, `Laid-Back / Lo-Fi`, `Polyrhythmic`
   - **Lyrics Theme**: `Love & Romance`, `Heartbreak & Healing`, `Ambition & Hustle`, `Nightlife & Party`, `Storytelling & Poetic`, `Wanderlust & Summer`, `Empowerment`, `Instrumental / No Vocals`
   - **Variance Level (`0.0` to `1.0`)**:
     - `0.0–0.33`: *Chart Hits & Crowd Favorites* (heavily grounded in top charts)
     - `0.34–0.66`: *Balanced Mix* (blend of hits, trending releases, and fitting album tracks)
     - `0.67–1.0`: *Deep Cuts & High Discovery* (diverse artists, B-sides, underground & fresh discoveries)
2. **Prompt Synthesis (`PlaylistPromptBuilder`)**:
   - Deterministic prompt generator that converts the 7 parameters into a structured DJ brief.
   - Identical prompt template can be reused verbatim on Android.
3. **Live Music Grounding (`MusicTrendsService`)**:
   - **Public Endpoints (Shared across iOS & Android)**:
     - Apple Music RSS Most Played: `https://rss.applemarketingtools.com/api/v2/us/music/most-played/25/songs.json`
     - iTunes Search API (Genre/New Releases): `https://itunes.apple.com/search?term=<genre+mood>&media=music&entity=song&limit=25`
     - YouTube Data API v3 Most Popular Music: `https://www.googleapis.com/youtube/v3/videos?part=snippet&chart=mostPopular&videoCategoryId=10&maxResults=15`
4. **iOS vs. Android Stack Mapping**:

| Layer | iOS Implementation (v2) | Android Equivalent (Target) |
| :--- | :--- | :--- |
| **UI Framework** | SwiftUI (Apple Music Minimalist, `#FA243C` accent) | Jetpack Compose + Material 3 (Dynamic/Crimson palette) |
| **On-Device AI** | Apple Intelligence (`FoundationModels`, `@Generable`, `Tool`) | Google AI Edge (`AICore` Gemini Nano / MediaPipe LLM with Gemma) |
| **Trends & Tooling** | `MusicTrendsService` + `FoundationModels.Tool` | Retrofit/Ktor `MusicTrendsRepository` + Function Calling / RAG context |
| **Music Providers** | `MusicKit` (`AppleMusicManager`) + `YouTubeManager` | Apple Music API / Spotify App Remote + YouTube Data API v3 (`iFramePlayer`) |
| **Local Storage** | Core Data + CloudKit (`NSPersistentCloudKitContainer`) | Room Database (`PlaylistEntity`, `PlaylistItemEntity`) |

---

## 3. Step-by-Step Execution Log

### Initial Setup (`v2/base`)
- **Date**: 2026-10-26
- **Status**: Completed
- **Notes**: Committed v1 snapshot (`a4fb5d0`), created `v2/base`, initialized `V2_DEVELOPMENT_JOURNAL.md`.

### Step 1 (`v2/step1`) — Stitch UI Design System, New App Icon & Criteria Engine
- **Date**: 2026-10-26
- **Status**: Completed & Tested (`test_step1` passed)
- **Stitch Project**: `projects/7304763896994155897` (Design System: `assets/b2c5d043069b4199bafdd2f0e13db5f9`)
  - **Screen 1**: `DJ Studio Mixer` (`screens/3e06e4ef3d494c66954012ef0609a436`)
  - **Screen 2**: `Curated Mix Preview & Provider Match` (`screens/12712d28e4b84de68dd243e3bb8d001d`)
- **Design Tokens (Shared with Android `Color.kt` / `Theme.kt`)**:
  - Primary Crimson: `#FA243C` (`appPrimary`, `AccentColor`)
  - Canvas Background: `#131315` (`background`)
  - Card Surface: `#1C1C1E` (`appSecondary`)
  - Elevated Container: `#201F21` (`listItemColor`) / `#2A2A2C` (`promptBackground`)
  - Neural Accent Secondary/Tertiary: `#8A4FFF` (Violet), `#00DBE9` (Cyan)
- **Android Port Notes**:
  - Port `PlaylistCriteria`, `PlaylistMood`, `PlaylistGenre` (with `subgenres`), `TempoRange`, `RhythmStyle`, `LyricsTheme`, `VarianceTier`, `PlaylistPreset`, and `PlaylistPromptBuilder` directly as Kotlin `enum class` / `data class` in `com.onat.plailist.model.PlaylistCriteria.kt`.

### Step 2 (`v2/step2`) — Live Music Trends Service & On-Device Apple Intelligence Agent (`FoundationModels`)
- **Date**: 2026-10-26
- **Status**: Completed & Tested (`test_step2` passed)
- **What Changed**:
  - Bumped `IPHONEOS_DEPLOYMENT_TARGET` to `26.0` and removed `FirebaseAI`, `FirebaseAILogic`, and `GeminiService.swift`.
  - Added `MusicTrendsService.swift` (actor) combining Apple Music Public RSS Top Songs, iTunes Search API (genre/subgenre + release date tagging), `MusicCatalogChartsRequest`, and `YouTubeManager.fetchTrendingMusic`.
  - Added `AppleIntelligenceService.swift` using `FoundationModels` (`@Generable` `GeneratedPlaylistSchema` & `GeneratedTrackEntry`, `FetchTrendingChartsTool`, `FetchNewReleasesTool`, `LanguageModelSession`), with deterministic live-trends curation fallback when Apple Intelligence is unavailable on Simulator.
- **Android Port Notes**:
  - On Android, implement `MusicTrendsRepository` using Ktor/Retrofit with the exact same 3 endpoints (`rss.applemarketingtools.com`, `itunes.apple.com/search`, and `googleapis.com/youtube/v3/videos?chart=mostPopular&videoCategoryId=10`).
  - Replace `LanguageModelSession` with Google AI Edge `GenerativeModel` (Gemini Nano via AICore or MediaPipe LLM Inference API with a local quantized Gemma 2B/3B `.task` model) using the identical `systemInstructions` and `PlaylistPromptBuilder` output.

### Step 3 (`v2/step3`) — DJ Studio Mixer UI Rewrite & Removal of Chat UI
- **Date**: 2026-10-26
- **Status**: Completed
- **What Changed**:
  - Removed `ChatContainerView.swift` and `ChatMessage.swift` completely.
  - Rewrote `HomeView.swift` into the single-screen **DJ Studio Mixer** matching Stitch Screen 1 (`3e06e4ef3d494c66954012ef0609a436`): Quick Preset Vibes carousel, Mood grid, Genre chips, dynamically filtered Subgenre pills, Tempo Range + BPM slider, Rhythm & Groove chips, Lyrics Theme chips, Discovery Variance slider, Live Prompt Preview bar, and sticky "Generate AI Mix" CTA bar.
  - Redesigned `PlaylistPreviewView.swift` matching Stitch Screen 2 (`12712d28e4b84de68dd243e3bb8d001d`) with editorial header, criteria badges, side-by-side Apple Music & YouTube conversion buttons, Save Mix to Library button, and numbered tracklist with source badges (`Trending`, `Top Chart`, `New Release`, `Deep Cut`, `AI Pick`).
  - Redesigned `SavedPromptsView.swift` ("Saved Mixes"), `ContentView.swift` ("Studio" & "Library" tabs), and `OnboardingView.swift`.
- **Android Port Notes**:
  - Implement `StudioMixerScreen.kt` and `MixPreviewScreen.kt` in Jetpack Compose using `LazyRow` / `FlowRow` FilterChips, Material 3 `Slider`, and a sticky bottom bar matching the Stitch layouts.

### Step 4 (`v2/step4`) — Real Provider Playlist Fixes (Apple Music & YouTube), Concurrent Matching & Player Polish
- **Date**: 2026-10-26
- **Status**: Completed & Verified (`xcodebuild` succeeded)
- **What Changed**:
  - Updated `ViewModel.swift` (`generateListForAppleMusic` & `generateListForYouTube`) to execute track matching concurrently via `withTaskGroup` while sorting by original index to preserve playlist sequencing.
  - Fixed `PlaylistView.swift` (`foundSongs` & `SongView`) so `.youtube` playlists properly filter `$0.youtubeVideo != nil`, render YouTube thumbnails/titles/channels, and offer both in-app playback and a one-tap **"Open Full Playlist Queue in YouTube"** (`https://www.youtube.com/watch_videos?video_ids=...`) action.
  - Replaced legacy Spotify button in `PlayerView.swift` with **"Watch in YouTube App"**, updated `MiniPlayer.swift` to track both Apple Music and YouTube active songs, and updated `FirebaseAnalytics.swift` for `.youtube` and `"apple_intelligence"`.
- **Android Port Notes**:
  - On Android, use Kotlin Coroutines `coroutineScope { items.mapIndexed { idx, item -> async { idx to matchTrack(item) } }.awaitAll() }` for concurrent provider matching.
  - Use `https://www.youtube.com/watch_videos?video_ids=<comma-separated-ids>` as the universal deep link to launch a multi-track YouTube playlist queue without requiring OAuth write scopes.

### Step 5 (`v2/step5`) — Onboarding Screens Redesign & Studio Usage Guide
- **Date**: 2026-10-26
- **Status**: Completed & Verified on Simulator
- **What Changed**:
  - Redesigned `OnboardingView.swift` and `OnboardingScreenView.swift` in the Apple Music Minimalist Dark Studio theme (`#131315` canvas, `#1C1C1E` cards, `#FA243C` crimson, `#8A4FFF` violet, `#00DBE9` cyan).
  - Replaced legacy v1 chat/Gemini/Spotify screenshot images with 5 native SwiftUI Studio Feature Preview cards and clear step-by-step usage texts covering: (1) Quick Vibes & 7-Dimension DJ Studio, (2) Tempo BPM, Rhythm & Discovery Variance, (3) Private On-Device Apple Intelligence, (4) Live Internet Trends & Apple Music / YouTube Playlists, and (5) Saved Mixes Library & Weekly Drops.
  - Added a `?` guide button in `HomeView.swift` header to reopen `OnboardingView` on demand, and updated `en.lproj/Localizable.strings`.
  - Updated `Launch Screen.storyboard` and `Assets.xcassets/logo.imageset` to match the v2 Dark Studio design (`#131315` background, v2 waveform icon, `PLAIList` title, `AI DJ STUDIO • APPLE INTELLIGENCE` crimson subtitle).
- **Android Port Notes**:
  - Implement `OnboardingPagerScreen.kt` using Jetpack Compose `HorizontalPager` with the same 5 step cards and usage copy, and configure the Android 12+ `SplashScreen` API (`windowSplashScreenBackground = #131315`, `windowSplashScreenAnimatedIcon = @drawable/ic_plailist_v2_logo`).

### Step 6 (`v2/android`) — Native Android Studio Project & Emulator Verification (`android/`)
- **Date**: 2026-10-27
- **Status**: Completed & Verified on Emulator (`Pixel_10a` / `emulator-5554`)
- **What Changed**:
  - Created the complete Android Studio project under `android/` (`com.onat.plailist`) targeting Android SDK 37 (`minSdk 26`, `targetSdk 36`) with Gradle 9.8.2, AGP 9.4.1, Kotlin 2.4.21, Jetpack Compose Material 3, Navigation Compose, Kotlinx Serialization, and Coil.
  - **No Deprecated Apple Music Android SDK**: Because Apple's legacy Android SDK is incompatible with modern Android Studio / AGP, playback and playlist building on Android exclusively target **YouTube & YouTube Music** (`YouTubeRepository.kt`, `YouTubePlayerView.kt`, `PlaylistScreen.kt`), while public Apple Music RSS (`rss.applemarketingtools.com`) and iTunes Search REST API (`itunes.apple.com/search`) remain integrated in `MusicTrendsRepository.kt` for zero-auth live chart trends and high-res album artwork.
  - Implemented `OnDeviceAIService.kt` supporting Google AI Edge (`AICore` / Gemini Nano) with deterministic live-trends + curated studio synthesis fallback (`deduplicateAndFill` & `buildEditorialTitle`).
  - Implemented native `SQLiteOpenHelper` reactive database (`PlaiListDatabase.kt`, `PlaylistDao.kt`, `PlaylistEntities.kt`) with cascade deletes and reactive `Flow` state, ensuring zero KSP / Kotlin compiler friction.
  - Ported all UI screens and components (`StudioMixerScreen.kt`, `MixPreviewScreen.kt`, `PlaylistScreen.kt`, `SavedMixesScreen.kt`, `OnboardingDialog.kt`, `PlayerBottomSheet.kt`, `MiniPlayerBar.kt`) and added JUnit tests in `PlaylistCriteriaTest.kt`.
- **Emulator Verification (`Pixel_10a`)**:
  - **Studio Mixer**: Verified preset vibes ("Late Night Drive", "Cardio Rush", etc.), mood atmosphere selection, dynamic subgenres, BPM tempo slider (122 BPM Upbeat), rhythm styles, lyrics themes, and discovery variance slider.
  - **AI Generation & Trends**: Generated a 15-track mix grounded in live charts ("Euphoric Dream Pop").
  - **YouTube Playback**: Verified in-app embedded YouTube player inside `PlayerBottomSheet.kt` with live audio playback ("Right Down the Line", "Champagne Coast"), animated equalizer waveform, skip/next track controls, and deep links ("Watch in YouTube", "YouTube Music").
  - **MiniPlayer**: Verified persistent bottom bar across screens with pause/resume and one-tap re-expansion.
  - **Local Storage (Library)**: Verified "Save Mix to Library" persists playlists and tracks into `plailist_v2.db` and renders them in `SavedMixesScreen.kt`.
  - **Studio Guide (Onboarding)**: Verified interactive 5-step pager carousel dialog with swipe navigation and smooth dismissal.
  - **YouTube Player Bidirectional Synchronization Fix**:
    - **Issue Identified**: The initial embedded player relied on direct URL loading and `window.postMessage`, which lacked bidirectional state updates, caused error 152 in modern Android WebViews due to origin/referrer validation rules, and caused track-skipping race conditions when intermediate unload events fired.
    - **Fix Applied**: Integrated `com.pierfrancescosoffritti.androidyoutubeplayer:core:13.0.0` (official Android IFrame player wrapper). Created a persistent `YouTubePlayerManager` that encapsulates `YouTubePlayerView` with package-bound `IFramePlayerOptions`, reparents across the active `PlayerBottomSheet` and background 1×1 container without tearing down audio, synchronizes in-app play/pause with player states (`PLAYING`, `PAUSED`, `ENDED`), handles `isLoadingNewVideo` to prevent intermediate transition pauses from stalling autoplay, and automatically advances on track completion (`ENDED`). Verified interactively on `emulator-5554` across all transport controls and miniplayer bar states.
