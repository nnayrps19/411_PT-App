//
//  WelcomeView.swift
//  MyApp
//
//  Created by Ryann Stock on 12/11/26.
//

import SwiftUI
import SwiftData

struct WelcomeView: View {
    @Query(sort: \Patient.name) private var patients: [Patient]
    @AppStorage("isSignedIn") private var isSignedIn = false
    @AppStorage("role") private var role: UserRole = .therapist
    @AppStorage("patientName") private var patientName = ""
    
    var body: some View {
        ZStack {
            Theme.gradient
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "figure.walk")
                    .font(.system(size: 56))
                    .foregroundStyle(.white)
                    .frame(width: 110, height: 110)
                    .background(.white.opacity(0.2))
                    .clipShape(Circle())
                
                Text("PT Companion")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                
                Text("Your hoem program, between visits.")
                    .foregroundStyle(.white.opacity(0.9))
                
                Spacer()
                
                VStack(spacing: 16) {
                    Picker("I am a", selection: $role) {
                        ForEach(UserRole.allCases) { role in
                            Text(role.rawValue).tag(role)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    if role == .patient {
                        Picker("Who are you?", selection: $patientName) {
                            Text("Select your name").tag("")
                            ForEach(patients) { patient in
                                Text(patient.name).tag(patient.name)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    Button {
                        withAnimation {
                            isSignedIn = true
                        }
                    } label: {
                        Text("Continue")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(role == .patient && patientName.isEmpty)
                }
                .padding(20)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.horizontal)
            }
        }
    }
}
