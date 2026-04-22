//
//  EcholocationApp.swift
//  EcholocationApp
//
//  Created by Ezekiel James Diloy on 12/10/25.
//


import SwiftUI

@main
struct EcholocationApp: App {
    @StateObject var database = Database()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(database)  
        }
    }
}
