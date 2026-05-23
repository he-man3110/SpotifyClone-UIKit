//
//  PlayerViewModel.swift
//  SpotifyClone
//
//  Created by Hemanth M B on 23/05/26.
//
import Combine
import Foundation

@MainActor
class PlayerViewModel {
    
    private let authStore = AuthStore.shared
    
    @Published var isLoading: Bool =  true
    @Published var isPlaying: Bool = false
    
    @Published var currentMS: Int = 0
    @Published var totalMS: Int = 0

    @Published var isShuffled: Bool = false
    @Published var isRepeatEnabled: Bool = false
    @Published var volume: Float = 0.5
    
    @Published var currentTrack: Track?
    @Published var activeDevice: Device?
    @Published var availableDevices: [Device] = []
    
    var hasActiveTrack: AnyPublisher<Bool, Never> {
        $currentTrack
            .map { $0 != nil }
            .removeDuplicates()  // ← only fires when it actually changes (nil → track, track → nil)
            .eraseToAnyPublisher()
    }
    
    
    private let spotifyService = SpotifySDK.shared
    private var cancellables = Set<AnyCancellable>()
    
    private var progressTimerCancellable: AnyCancellable?
    private var pollingCancellable: AnyCancellable?
    
    
    init() {
        isLoading = true
        print("[PVM] Initialzing...")
        Task {
            await self.loadCurrentlyPlayingTrack()
            isLoading = false
        }
    }
    
    func monitorCurrentlyPlayingTrack() {
        pollingCancellable?.cancel()

        pollingCancellable = Timer
                .publish(every: 15, on: .main, in: .common)
                .autoconnect()
                .sink { [weak self] _ in
                    guard let self else { return }
                    Task {
                        await self.loadCurrentlyPlayingTrack()
                    }
                }
    }
    
    func cancelMonitoringCurrentlyPlayingTrack() {
        pollingCancellable?.cancel()
    }

    func loadCurrentlyPlayingTrack(refreshCache: Bool = true) async {
        do {
            // Parallely call APIs to load the info needed for currently playing.
            async let cpTask = spotifyService.getCurrentlyPlayingTrack(ignoreCache: refreshCache)
            async let devicesTask = spotifyService.getUserDevices(refreshCache: false)
            
            print("[PVM] Fetching currently playing track...")
            
            let (currentlyPlayingResponse, devices) = try await (cpTask, devicesTask)
            print("[PVM] Fetched currently playing track.")
            
            let activeDevice = currentlyPlayingResponse?.device ?? devices.first {
                $0.isActive
            }
            
            self.activeDevice = activeDevice
            self.availableDevices = devices
            
            if let currentlyPlayingResponse {
                self.currentTrack = currentlyPlayingResponse.item
                self.isPlaying = currentlyPlayingResponse.isPlaying
                
                self.updateProgress(for: currentlyPlayingResponse)
            }
        } catch let error as SDKError {
            // Your own typed errors
            switch error {
            case .httpError(let statusCode):
                if (statusCode == 204) {
                    print("[PVM] No track is playing currently.")
                } else {
                    print("[PVM] HTTP Error:", statusCode)
                }
            case .sessionExpired:
                print("[PVM] Session expired — redirect to login")
            case .invalidResponse:
                print("[PVM] Invalid response from server")
            default:
                print("[PVM] SDK Error:", error.localizedDescription)
            }
        } catch let error as DecodingError {
            // JSON shape mismatch — already handled in perform() but caught here too
            print("[PVM] Decoding failed:", error.localizedDescription)
        } catch {
            // Catch-all for anything else (URLError, etc.)
            print("[PVM] Unexpected error:", error.localizedDescription)
        }
        
    }
    
    private func updateProgress(for currentlyPlaying: CurrentlyPlayingTrackResponse) {
        progressTimerCancellable?.cancel()
        
        self.currentMS = currentlyPlaying.progressMs ?? 0
        self.totalMS = currentlyPlaying.item?.durationMs ?? 0
    
        progressTimerCancellable = Timer
                .publish(every: 0.5, on: .main, in: .common)
                .autoconnect()
                .sink { [weak self] _ in
                    guard let self else { return }
                    guard self.isPlaying else {
                        self.progressTimerCancellable?.cancel()
                        return
                    }

                    let nextValue = self.currentMS + 500

                    self.currentMS = min(
                        nextValue,
                        self.totalMS
                    )
                }
    }
    
}
