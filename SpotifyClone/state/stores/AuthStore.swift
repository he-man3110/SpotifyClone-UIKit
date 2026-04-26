//
//  AppState.swift
//  SampleApp
//
//  Created by Hemanth M B on 19/04/26.
//
import Combine

enum AuthState {
    case unknown
    case loading
    case authenticated
    case error(String)
}

@MainActor
class AuthStore {
    
    static let shared = AuthStore()
    
    @Published var authState: AuthState = .unknown
    @Published var userId: String?
    @Published var userName: String?
    
    private init() {}
    
}
