//
//  Theme.swift
//  MyApp
//
//  Created by Ryann Stock on 12/11/26.
//

import SwiftUI

enum Theme {
    static let primary = Color.teal
    static let gradient = LinearGradient(colors: [.teal, .blue],
                                         startPoint: .topLeading,
                                         endPoint: .bottomTrailing)
}

extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
    }
}
