//
//  ExerciseDetailView.swift
//  MyApp
//
//  Created by Ryann Stock on 11/20/26.
import SwiftUI
import SwiftData

struct ExerciseDetailView: View {
    
    @State private var showingAssign = false
    
    let exercise: WgerExercise
    
    var body: some View {
        List {
            Section {
                VStack(spacing: 12) {
                    Image(systemName: exercise.category.icon)
                        .font(.system(size: 44))
                        .foregroundStyle(.white)
                        .frame(width: 96, height: 96)
                        .background(Theme.gradient)
                        .clipShape(Circle())
                    Text(exercise.englishName)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                    Text(exercise.category.name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
            Section("Muscles worked") {
                if exercise.muscles.isEmpty {
                    Text("Not listed")
                        .foregroundStyle(.secondary)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(exercise.muscles) { muscle in
                                Text(muscle.nameEn.isEmpty ? muscle.name : muscle.nameEn)
                                    .font(.subheadline.weight(.medium))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Theme.primary.opacity(0.15))
                                    .foregroundStyle(Theme.primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }
            Section("Instructions"){
                Text(exercise.englishDescription)
            }
        }
        .navigationTitle(exercise.englishName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button("Assign") {
                showingAssign = true
            }
        }
        .sheet(isPresented: $showingAssign) { AssignExerciseView(exercise: exercise)}
    }
}

#Preview{
    NavigationStack {
        ExerciseDetailView(exercise: WgerExercise(
            id: 1,
            category: WgerCategory(name: "Legs"),
            muscles: [WgerMuscle(id: 10, name: "Quadriceps femoris", nameEn: "Quads")],
            translations: [WgerTranslation(name: "Squats", language: 2,
                           descriptionSource: "Stand with your feet shoulder width apart...")]
        ))
    }
}
