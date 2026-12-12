import SwiftUI
import SwiftData


struct ContentView: View {
    
    
    @Environment(\.modelContext) private var modelContext
    @Query private var patients: [Patient]
    @AppStorage("appearance") private var appearance: AppearanceMode = .system
    @AppStorage("isSignedIn") private var isSignedIn = false
    @AppStorage("role") private var role : UserRole = .therapist
    
    var body: some View{
        Group{
            if !isSignedIn {
                WelcomeView()
            }else {
                TabView {
                    TodayView()
                        .tabItem { Label("Today", systemImage: "sun.max")}
                    
                    if role == .therapist {
                        
                        ScheduleView()
                            .tabItem { Label("Schedule", systemImage: "calendar")}
                        
                        ExerciseLibraryView()
                            .tabItem{ Label("Exercise Library", systemImage: "figure.run")}
                        
                    }
                    
                    
                    SettingsView()
                        .tabItem { Label("Settings", systemImage: "gearshape")}
                }
            }
        }
        .preferredColorScheme(appearance.colorScheme)
        .tint(Theme.primary)
        
        .task {
            if patients.isEmpty {
                let first = Patient(name: "Raul Cruz", focusArea: "Shoulder")
                let second = Patient(name: "Victor Mendoza", focusArea: "Hand")
                let third = Patient(name: "Paul Stock", focusArea: "Finger")
                
                let firstExercise = AssignedExercise(wgerID: 01, name: "Squat", sets: 2, reps: 10, holdSeconds: 3, therapistNote: nil, patient: first)
                let secondExercise = AssignedExercise(wgerID: 01, name: "Bench Press", sets: 2, reps: 10, holdSeconds: 3, therapistNote: nil, patient: second)
                let thirdExercise = AssignedExercise(wgerID: 01, name: "Deadlift", sets: 2, reps: 10, holdSeconds: 3, therapistNote: nil, patient: third)
                
                modelContext.insert(first)
                modelContext.insert(firstExercise)
                modelContext.insert(second)
                modelContext.insert(secondExercise)
                modelContext.insert(third)
                modelContext.insert(thirdExercise)
            }
        }
    }
}


#Preview {
    ContentView()
        .modelContainer(for: [Patient.self, Appointment.self, AssignedExercise.self], inMemory: true)
}

