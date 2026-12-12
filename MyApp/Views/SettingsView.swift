//
//  SettingsView.swift
//  MyApp
//
//  Created by Ryann Stock on 10/30/26.
//

import SwiftUI

struct SettingsView: View {
    
    @AppStorage("appearance") private var appearance: AppearanceMode = .system
    @AppStorage("isSignedIn") private var isSignedIn = false
    @AppStorage("role") private var role: UserRole = .therapist
    @AppStorage("patientName") private var patientName = ""
    
    var body: some View{
        NavigationStack{
            Form {
                Section("Account") {
                    LabeledContent("Signed in as", value: role == .therapist ? "Therapist" : patientName)
                    Button("Switch User", role: .destructive) {
                        patientName = ""
                        isSignedIn = false
                    }
                }
                Picker("Appearance", selection: $appearance){
                    ForEach(AppearanceMode.allCases) {
                        mode in Text(mode.rawValue).tag(mode)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Settings")
        }
    }
}


#Preview {
    SettingsView()
}
