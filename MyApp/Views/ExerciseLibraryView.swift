//
//  ExerciseLibraryView.swift
//  MyApp
//
//  Created by Ryann Stock on 10/30/26.
//

import SwiftUI

struct ExerciseLibraryView: View {
    
    @State private var searchExercise = ""
    @State private var exercises: [WgerExercise] = []
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    
    private let quickSearches = ["Shoulder", "Knee", "Stretch", "Back"]
    
    var body: some View{
        NavigationStack{
            List(exercises) { exercise in
                NavigationLink {
                    ExerciseDetailView(exercise: exercise)
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: exercise.category.icon)
                            .font(.title3)
                            .foregroundStyle(.white)
                            .frame(width:44, height: 44)
                            .background(Theme.gradient)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(exercise.englishName)
                                .font(.headline)
                            Text(exercise.category.name)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Exercises")
            .searchable(text: $searchExercise, prompt: "Search exercises")
            .onSubmit(of: .search) {
                Task {
                    await search()
                }
            }
            
            .overlay {
                if isLoading {
                    ProgressView("Searching ...")
                } else if let errorMessage {
                    ContentUnavailableView("Search failed",
                                           systemImage: "wifi.exclamationmark",
                                           description: Text(errorMessage))
                }else if exercises.isEmpty {
                    VStack(spacing: 16) {
                        ContentUnavailableView("Search for an exercise",
                                               systemImage: "magnifyingglass",
                                               description: Text("Or try a common search"))
                        HStack {
                            ForEach(quickSearches, id: \.self) { term in
                                Button(term) {
                                    searchExercise = term
                                    Task {await search() }
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func search() async {
        
        isLoading = true
        errorMessage = nil
        
        do {
            exercises = try await WgerService.searchExercises(term: searchExercise)
        } catch {
            
            errorMessage = "Could not load exercises. Please check your connection and try again."
            print("Error: \(error)")
        }
        
        isLoading = false
    }
    
    
    
}

#Preview {
    ExerciseLibraryView()
}
