//
//  SettingsView.swift
//  MyApp
//
//  Created by Ryann Stock on 10/30/26.
//

import SwiftUI

struct SettingsView: View {
    
    @AppStorage("appearance") private var appearance: AppearanceMode = .system
    
    var body: some View{
        NavigationStack{
            Form {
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
