//
//  TodayView.swift
//  MyApp
//
//  Created by Ryann Stock on 10/30/26.
//

import SwiftUI
import SwiftData

struct TodayView: View {
    @Query(sort: \Patient.name) private var patients: [Patient]
    @State private var selectedPatient: Patient?
    
    var body: some View{
        NavigationStack {
            List {
                Section {
                    Picker("Patient", selection: $selectedPatient){
                        Text("Select a Patient").tag(nil as Patient?)
                        ForEach(patients) {
                            patient in Text(patient.name).tag(patient as Patient?)
                        }
                    }
                }
                if let selectedPatient {
                    
                    let total = selectedPatient.assignedExercises.count
                    
                    if total > 0 {
                        Section("Today's progress") {
                            
                            let done = doneCount(for: selectedPatient)
                            
                            
                            ProgressView(value: Double(done), total: Double(total)){
                                Text("\(done) of \(total) done today")
                            }
                            .tint(.green)
                            
                            if done == total {
                                Label("All done for today!", systemImage: "checkmark.seal.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                    
                    Section("Home Exercises") {
                        ForEach(selectedPatient.assignedExercises){ exercise in
                            ExerciseCheckRow(exercise: exercise)
                        }
                    }
                }
            }
            .navigationTitle("Today")
        }
    }
    private func doneCount(for patient: Patient) -> Int {
        patient.assignedExercises.filter { $0.isDoneToday}.count
    }
}

struct ExerciseCheckRow: View {
    let exercise: AssignedExercise
    
    var body: some View {
        Button {
            withAnimation(.spring) {
                if exercise.isDoneToday {
                    exercise.lastCompleted = nil
                }else {
                    exercise.lastCompleted = Date.now
                }
            }
        }label: {
            HStack(spacing: 12){
                Image(systemName: exercise.isDoneToday ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(exercise.isDoneToday ? .green : .secondary)
                    .contentTransition(.symbolEffect(.replace))
                
                VStack(alignment: .leading){
                    Text(exercise.name)
                        .font(.headline)
                        .strikethrough(exercise.isDoneToday)
                    Text(exercise.prescription)
                        .font(.title2)
                    if let note = exercise.therapistNote {
                        Text(note)
                            .font(.caption)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    TodayView()
        .modelContainer(for: [Patient.self, Appointment.self, AssignedExercise.self], inMemory: true)
}
