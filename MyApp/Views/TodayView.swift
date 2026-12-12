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
    @AppStorage("role") private var role: UserRole = .therapist
    @AppStorage("patientName") private var patientName = ""
    
    private var activePatient: Patient? {
        role == .patient ? patients.first { $0.name == patientName } : selectedPatient
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Patient picker card
                    if role == .therapist{
                        HStack {
                            Label("Patient", systemImage: "person.fill")
                                .font(.headline)
                            Spacer()
                            Picker("Patient", selection: $selectedPatient) {
                                Text("Select a Patient").tag(nil as Patient?)
                                ForEach(patients) { patient in
                                    Text(patient.name).tag(patient as Patient?)
                                }
                            }
                            .pickerStyle(.menu)
                        }
                        .cardStyle()
                    }
                    
                    
                    if let selectedPatient = activePatient {
                        let total = selectedPatient.assignedExercises.count
                        
                        ProgressHeader(patient: selectedPatient,
                                       done: doneCount(for: selectedPatient),
                                       total: total)
                        
                        Text("Home Exercises")
                            .font(.title3.bold())
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        if total == 0 {
                            Text("No exercises assigned yet. Find one in the Exercise Library.")
                                .foregroundStyle(.secondary)
                                .cardStyle()
                        }
                        
                        ForEach(selectedPatient.assignedExercises) { exercise in
                            ExerciseCheckRow(exercise: exercise)
                        }
                    } else {
                        ContentUnavailableView("Choose a patient",
                                               systemImage: "person.crop.circle",
                                               description: Text("Select a patient above to see their home exercises."))
                        .padding(.top, 40)
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Today")
    }
    private func doneCount(for patient: Patient) -> Int {
        patient.assignedExercises.filter { $0.isDoneToday }.count
    }
}

//Gradient header with a circular progress ring
struct ProgressHeader: View {
    let patient: Patient
    let done: Int
    let total: Int
    
    private var progress: Double {
        total == 0 ? 0: Double(done) / Double(total)
    }
    
    private var firstName: String {
        patient.name.components(separatedBy: " ").first ?? patient.name
    }
    
    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Hi, \(firstName)")
                    .font(.headline)
                Text("Focus: \(patient.focusArea)")
                    .font(.subheadline)
                    .opacity(0.9)
                Text(total > 0 && done == total ? "All done for today!" : "\(done) of \(total) exercises done")
                    .font(.subheadline.weight(.semibold))
            }
            
            Spacer()
            
            ZStack {
                Circle()
                    .stroke(.white.opacity(0.3), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(.white, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(Int(progress * 100))%")
                    .font(.headline)
            }
            .frame(width: 80, height: 80)
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(Theme.gradient)
        .clipShape(RoundedRectangle(cornerRadius: 20))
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
                        .foregroundStyle(.secondary)
                    if let note = exercise.therapistNote {
                        Text(note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }
            .cardStyle()
            .contentShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}


#Preview {
    TodayView()
        .modelContainer(for: [Patient.self, Appointment.self, AssignedExercise.self], inMemory: true)
}
