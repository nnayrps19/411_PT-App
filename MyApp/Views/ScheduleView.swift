//
//  ScheduleView.swift
//  MyApp
//
//  Created by Ryann Stock on 10/30/26.
//

import SwiftUI
import SwiftData

struct ScheduleView: View {
    
    @Query(sort: \Appointment.date) private var appointments: [Appointment]
    @Environment(\.modelContext) private var modelContext
    @State private var addAppointment = false
    
    var body: some View{
        NavigationStack {
            List {
                ForEach(appointments) {appointment in
                    VStack(alignment: .leading){
                        Text(appointment.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.headline)
                        Text(appointment.patient?.name ?? "No Patient")
                            .foregroundStyle(.secondary)
                    }
                }
                .onDelete(perform: deleteAppointments)
            }
            .navigationTitle("Appointments")
            .toolbar {
                Button("Add", systemImage: "plus") {
                    addAppointment = true
                }
            }
            .sheet(isPresented: $addAppointment){
                AppointmentFormView()
            }
        }
    }
    private func deleteAppointments(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(appointments[index])
        }
    }
}



#Preview {
    ScheduleView()
        .modelContainer(for: [Patient.self, Appointment.self, AssignedExercise.self], inMemory: true)
}
