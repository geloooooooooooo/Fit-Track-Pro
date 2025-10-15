//
//  FitTrack_pro_IOS_applicationApp.swift
//  FitTrack pro IOS application
//

import SwiftUI
import FirebaseCore

@main
struct FitTrack_pro_IOS_applicationApp: App {
    
    init() {
        // Configure Firebase on app launch
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
