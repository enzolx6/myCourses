//
//  MyApp.swift
//  CoursesRayons
//
//  Created by Enzo Laurioux on 29/12/2025.
//

import SwiftUI

@main
struct MyApp: App {
    @State private var isActive = false
    
    var body: some Scene {
        WindowGroup {
            if isActive {
                ContentView() // Ton ContentView final
            } else {
                SplashView(isActive: $isActive)
            }
        }
    }
}
