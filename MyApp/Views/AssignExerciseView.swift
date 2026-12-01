//
//  AssignExerciseView.swift
//  MyApp
//
//  Created by Ryann Stock on 12/1/26.
//

import SwiftUI
import SwiftData

struct AssignExerciseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Patient.name) private var patients: [Patient]
    
    let exercise: WgerExercise
    
    @State private var selectedPatient: Patient?
    @State private var sets = 3
    @State private var reps = 10
    @State private var isHold = false
    @State private var holdSeconds = 30
    @State private var note = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Picker("Patient", selection: $selectedPatient){
                    Text("Select a Patient").tag(nil as Patient?)
                    ForEach(patients) {
                        patient in Text(patient.name).tag(patient as Patient?)
                    }
                }
                Stepper("Sets: \(sets)", value: $sets, in: 1...10, step: 1)
                Stepper("Reps: \(reps)", value: $reps, in: 1...50, step: 1)
                Toggle("Hold exercise", isOn: $isHold)
                if isHold {
                    Stepper("Hold seconds: \(holdSeconds)", value: $holdSeconds, in: 5...120, step: 5)
                }
                TextField("Notes", text: $note)
            }
            .navigationTitle("Assign Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                        dismiss()
                    }
                    .disabled(selectedPatient == nil)
                }
            }
        }
    }
    private func save() {
        let saveExercise = AssignedExercise(
            wgerID: exercise.id,
            name: exercise.englishName,
            sets: sets,
            reps: reps,
            holdSeconds: isHold ? holdSeconds: nil,
            therapistNote: note.isEmpty ? nil: note,
            patient: selectedPatient
        )
        modelContext.insert(saveExercise)
    }
}

#Preview {
    AssignExerciseView(exercise: WgerExercise(
        id: 1,
        category: WgerCategory(name: "Legs"),
        muscles: [WgerMuscle(id: 10, name: "Quadraceps femoris", nameEn: "Quads")],
        translations:  [WgerTranslation(name: "Squats", language: 2, descriptionSource: "Stand with feet shoulder width-apart")]
    ))
    
    .modelContainer(for: [Patient.self, Appointment.self, AssignedExercise.self], inMemory: true)
}
