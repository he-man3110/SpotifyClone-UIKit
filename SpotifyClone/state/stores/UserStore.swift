//
//  UserStore.swift
//  SampleApp
//
//  Created by Hemanth M B on 19/04/26.
//
import Combine

enum DataState<T> {
    case unavailable
    case loading
    case available(T)
    case error(String)
}

@MainActor
class UserStore {
    
    static let shared = UserStore()
    
    @Published var profileDetails: UserProfile? = nil
    @Published var profileDetailsState: DataState<UserProfile> = .unavailable
    
    private init() {}
    
    
}
