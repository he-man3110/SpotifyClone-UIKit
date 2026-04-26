//
//  AuthViewModel.swift
//  SampleApp
//
//  Created by Hemanth M B on 19/04/26.
//
import Combine
import Foundation

class AuthViewModel {
    private let authStore = AuthStore.shared
    private let profileStore = UserStore.shared
    
    private let spotifyService = SpotifySDK.shared
    private var cancellables = Set<AnyCancellable>()
    
    
    func initialize() {
        authStore.authState = .loading
        
        print("Initialize called")
        
        do {
            let result = try self.spotifyService.isAuthenticated()
            let isAuthenticated = result
            
            print("isAuthenticated : \(isAuthenticated)")
            
            if (isAuthenticated) {
                self.authStore.authState = .authenticated
            } else {
                self.authStore.authState = .unknown
            }
        } catch {
            self.authStore.authState = .error(error.localizedDescription)
        }
    }
    
    
    func login(using authCode: String, codeVerifier: String) {
        authStore.authState = .loading
        
        Task { [weak self] in
            do {
                let token = try await self?.spotifyService.login(authorizationCode: authCode, codeVerifier: codeVerifier)
                print("Login complete, token: \(token ?? "nil")")
                if (token != nil) {
                    self?.authStore.authState = .authenticated
                } else {
                    self?.authStore.authState = .unknown
                }
            } catch {
                self?.authStore.authState = .error(error.localizedDescription)
                print("Some error occured while logging in : \(error.localizedDescription)")
            }
        }
    }
    
    
    func getAuthURL() throws -> AuthURLResult {
        return try spotifyService.getAuthURL()
    }
    
    
    func fetchUserDetails() {
        
        Task { [weak self] in
            do {
                let user = try await self?.spotifyService.getUserProfile()
                self?.profileStore.profileDetails = user
                self?.profileStore.profileDetailsState = .available(user!)
            } catch {
                self?.profileStore.profileDetailsState = .error(error.localizedDescription)
            }
        }
    }
    
    
    
}

