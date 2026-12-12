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
                    AppointmentCard(appointment: appointment)
                }
                .onDelete(perform: deleteAppointments)
                
            }
            .overlay {
                if appointments.isEmpty {
                    ContentUnavailableView("No appointments",
                                           systemImage: "calendar.badge.plus",
                                           description: Text("Tap + to book one."))
                }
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

struct AppointmentCard: View {
    let appointment: Appointment
    
    var body: some View {
        //Date badge
        HStack(spacing: 14) {
            VStack(spacing: 2) {
                Text(appointment.date.formatted(.dateTime.month(.abbreviated)))
                    .font(.caption.bold())
                    .textCase(.uppercase)
                Text(appointment.date.formatted(.dateTime.day()))
                    .font(.title2.bold())
            }
            .foregroundStyle(.white)
            .frame(width: 56, height: 56)
            .background(Theme.gradient)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(appointment.patient?.name ?? "No Patient")
                    .font(.headline)
                Label("\(appointment.date.formatted(date: .omitted, time: .shortened)) · \(appointment.durationMinutes) min",
                      systemImage: "clock")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                if let notes = appointment.notes {
                    Text(notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ScheduleView()
        .modelContainer(for: [Patient.self, Appointment.self, AssignedExercise.self], inMemory: true)
}
