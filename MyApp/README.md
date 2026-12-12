# CPSC 411 - PT Companion

## Overview

The PT Companion App is an iOS app connecting physical therapists to their patients. Therapists schedule appointments and create the patients workout chart form a searchable exercise library. Patients are able to see their exercises, read their description, and check them off as they perform these tasks at home. 

This app was built using Swift and its libraries. These libraries include SwiftUI, SwiftData and @AppStorage to achieve persistence in storage, and wger RESTAPI to pull exercise data for workouts. 

Author: Ryann Stock (individual project)

>[!NOTE] 
> The wger exercise endpoints are public and require **no API key**, so there is no need for the 'Config.xcconfig' file. You are able to clone the project and run it!

---
## The Problem

I have recently started working in a physical therapy office and noticed how much recovery time depends on patients doing their exercises at home. Unfortunately most of these exercises are handed out on paper creating the issue of paitents possible losing their workout plans, forget how the exercise was performed, or never around to performing them at all. Likewise the scheduling aspect is usually handeled by the front desk staff and PT-Technicians through phone calls and reminder cards, therapists have little controll or visibility into what happens with patients between visits. 

PT Companion is an attempt to solve this issue by putting scheduling and home programs into one place.

---
## Features

- **Appointment Scheduling:**  book patients through choosing a patient, date, time, session length, and including optional notes if necessary. Patients are deleted off the schedule through swiping and dragging left. 
- **Exercise library (web API):** search the wger exercise database, with a loading indicator, an error message when network failure occurs, and a prompt before the first search. 
- **Exercise details:** view an exercise's category, the muscles it works, and instructions.
- **Assign to a patient:** add an exercise to a patient's home exercise program with sets, reps, and optional hold times and therapists notes if needed. 
- **Today's screen:** pick a patient to see their home program, check off exercises with an animated checkmark, and track progress using live progress bar. Check-offs automatically reset with each day. 
- **Appearance Setting:** choose System, Light, or Dark modes. The choice save between launches. 

---
## Setup

1. Clone this repository
2. Open the Project in Xcode 
3. Choose an iPhone simulator running on **iOS 17 or later**.
4. Press **Run**.

---
## Screens and Navigation

The app's primary viewmodel stems from 'TabView' including four tabs. Detail and editing screens are edited thorugh 'NavigationLink' or as sheets.

|Screen| How you get there | Purpose|
|- - - | - - -| - - -|
| Today | Tab | Pick a patient, see their progress, check off exercises |
| Schedule | Tab | List of appointments | New Appointment | Schedule -> **+** (sheet) | Book an appointment|
| Exercise Library | Tab | Search the wger API |
| Exercise Detail | Exercise Library -> tap a result | Category, muscles, and instructions|
| Assign Exercise | Exercise Detaile -> **Assign** (sheet) | Add the exercise to a patient's home program |
| Settings | Tab | Apeearance (System / Light / Dark) |

**Main Flow:** search an exercise -> view its details -> assign to patient -> pateint check off using today screen. 

---

## Core Concepts and Snippets

### 1. Web API Integration in 'WgerService.swift'

The app calls the **wger Workout Mangaer REST API** (https://wger.de/api/v2/). The request is built with 'URLQueryItem's sent with 'URLSession' using 'async'/'await', and decoded with 'JSONDecoder' into 'Codable' structs.

**Request:**
```
GET https://wger.de/api/v2/exerciseinfo/?name__search={term}&language__code=en&limit=20
```

```swift
struct WgerService {
    static func searchExercises(term: String) async throws -> [WgerExercises] {
    var url = URL(string: "https://wger.de/api/v2/exerciseinfo/")!
    url.append(queryItems: [
    URLQueryItem(name: "name__search", value: term), 
    URLQueryItem(name: "language__code", value: "en"),
    URLQueryItem(name: "limit", value: "20")
    ])
    
    let (data, _) = try await URLSession.shared.data(from: url)
    
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let response = try decoder.decode(WgerResponse.self, from: data)
    
    return response.results
    }
}
```

**Sample Response** (trimmed to the fields the app uses):

```json
```

> [!NOTE]
> The API returns every translation of an exercises (Chinese, German, French, Spanish and more ), even when filtered to English. The app picks out the English translation (language ID `2`) with a computed property:

```swift
var englishName: String {
    translations.first { $0.language == 2 }?.name ?? "Unamed Exercise"
}
```

### Loading, Success, and Error States in `ExerciseLibraryView.swift`

```swift
.overlay {
    if isLoading {
    ProgressView("Searching...")
    } else if let errorMessage {
    ContentUnavailableView("Search failed",
                            systemImage: "wifi.exclamationmark",
                            description: Text(errorMessage))
    } else if exercises.isEmpty {
        ContentUnavilableView("Search for an exercise",
                                systemImage: "magnifyingglass")
    }
}
```

---

### 2. Persistent Data with SwfitData

Patients, appointments, and assigned exercises are SwiftData `@Model` classes. A patient links to their appointments and exercises with `@Relationship`, and deleting a patient also deletes their related data (`.cascade`).

```swift
@Model 
class Patient {
    var name: String
    var focusArea: String
    
    @Relationship(deleteRule: .cascade, inverse: \Appointment.patient)
    var appointments: [Appointment] = []
    
    @Relationship(deleteRule: .cascade, inverse: \AssignedExercise.patient)
    var assignedExercises: [AssignedExercise] = []

}
```

The container is set up once in `PTCompanionApp.swift`, and screens read data with `@Query`, so the interface updates automatically when data changes: 

```swift
@Appstorage("appearance") private var appearance: AppearanceMode = .system
```

> [!WARNING]
> All data is stored **locally on one device** and is not synced and encrypted. The app is not HIPAA compiant and should be used with sample data. 

---

### 3. Animated Check-Off in `TodayView.swift`

Each exercise stores the data it was last completed. A computed property cheecks whether that date is today, so check-offs reset automatically with each day:

```swift
var isDoneToday: Bool {
    if let lastCompleted {
        return Calendar.current.isDateInToday(lastCompleted)
    }
    
    return False
}
```

Tapping an exercise updates `lastCompleted` inside `withAnimation(.spring)`. The circle morphs into a checkmark, the name gets a strikethrough, and the progress bar slides forward, giving the patient clear feeback that the exercise was recorded:

```swift
Button {
    withAnimation(.spring) {
    if exercise.isDoneToday {
        exercise.lastCompleted = nil
    } else {
        exercise.lastCopmleted = Date.now
        }
    }
} label: {
    Image(systemName: exercise.isDoneToday ? "checkmark.circle.fill" : "circle")
        .foregroundStyle(exercise.isDoneToday ? .green : .secondary)
        .contentTransition(.symbolEffect(.replace))
}
```

---

### 4. Appearance Setting with an Enum

```swift
enum AppearanceMode: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    
    var id: String { rawValue }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark return .dark
        }
    }
}
```
`ContentView` applies the choice to the whoel app with `.preferredColorScheme(appearance.colorScheme)`, The app uses only system colors (`.primary`, `.secondary`, `.green`), so every screen stays readable in both Light and Dark Mode. 

---

## Swift Types Used

| Type | Where | Why |
| Class | `Patient`, `Appointment`, `AssignedExercise` | SwiftData `@Model` classes for saved, changeable data |
| Struct | `WgerResponse`, `WgerExercise`, `WgerCategory`, `WgerMuscle`, `WgerTranslation` | Read-only API data decoded with `Codable` |
| Enum | `AppearanceMode` | A fixed set of appearance choices, saved by raw value |
| Array | Search results, a patient's appointments and exercises | Ordered lists shown in `List` and `ForEach` |
| Optional | Appointment notes, hold time, therapist note, selected patient, error message | Values that may be empty |
| Tuple | `let (data, _)` in `WgerService` | `URLSession` returns the data and response together |
| Set | `IndexSet` in the delete function | The unique row positions that were swiped |

## SwiftUI Elements Used 

`TabView`, `NavigationStack`, `NavigationLink`, `List`, `Sections`, `Form`, `Picker`, `DatePicker`, `Stepper`, `Toggle`, `TextField`, `Button`, `Image` (SF Symbols), `ProgressView`, `ContentUnavailableView`, and sheets. 

---

## Project Structure

```
MyApp/ 
|-- PTCompanionApp.swift        #App entry point and SwiftData container
|-- Models/
|   |--Patient.swift
|   |--Appointment.swift
|   |--AssignedExercise.swift
|   |--AppearanceMode.swift
|   |--WgerModels.swift         # Codable structs for API data
|-- Services/ 
|   |--WgerService.swift        # Network request and decoding
|-- Views/
    |--ContentView.swift        # TabView and sample data
    |--TodayView.swift
    |--ScheduleView.swift
    |--AppointmentFormView.swift
    |--ExerciseLibraryView.swift
    |--ExerciseDetailView.swift
    |--AssignExerciseView.swift
    |--SettingsView.swift
```

## Known Limitations

