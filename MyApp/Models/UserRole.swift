//
//  UserRole.swift
//  MyApp
//
//  Created by Ryann Stock on 12/11/26.
//

import Foundation

enum UserRole: String, CaseIterable, Identifiable {
    case therapist = "Therapist"
    case patient = "Patient"
    
    var id: String { rawValue }
}
