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

- **Role Selection:** a welcome screen allows the user ot continue as a **Therapist**(all tabs present) or as a **Patient** (only the Today view and Settings). The choice is saved using `@AppStorage`, and **Switch User** in Settings returns to the welcome screen.
- **Appointment Scheduling:**  book patients through choosing a patient, date, time, session length, and including optional notes if necessary. Patients are deleted off the schedule through swiping and dragging left. 
- **Exercise library (web API):** search the wger exercise database, with a loading indicator, an error message when network failure occurs, and a prompt before the first search. 
- **Exercise details:** view an exercise's category, the muscles it works, and instructions.
- **Assign to a patient:** add an exercise to a patient's home exercise program with sets, reps, and optional hold times and therapists notes if needed. 
- **Today's screen:** pick a patient to see their home program, check off exercises with an animated checkmark, and track progress using live progress bar. Check-offs automatically reset with each day. 
- **Appearance Setting:** choose System, Light, or Dark modes. The choice save between launches. 
- **Empty states throughout:** every screen explains what to do when there is nothing to show yet.
---
## Setup

1. Clone this repository
2. Open the Project in Xcode 
3. Choose an iPhone simulator running on **iOS 17 or later**.
4. Press **Run**.

---

## Application Demop Screenshots

### 1. Welcome and Today
![result](screenshots/welcome.png)
![result](screenshots/welcomelight.png)
![result](screenshots/welcome2.png)

![result](screenshots/today.png)
![result](screenshots/today-patient.png)
![result](screenshots/todayviewlight.png)

![result](screenshots/therapistview.png)
### 2. Scheduling
![result](screenshots/schedule.png)
![result](screenshots/appointment.png)
### 3. Exercise Library (wgerAPI)
![result](screenshots/exercise-library.png)
![result](screenshots/exercise-library2.png)
### 4. Settings and Dark Mode
![result](screenshots/settingsview2.png)
---

## Screens and Navigation

The app's primary navigation stems from 'TabView' including four tabs. Detail and editing screens are edited thorugh 'NavigationLink' or as sheets.

|Screen| How you get there | Who sees it | Purpose|
| --- | ---| --- | --- |
| Welcome | App launch, or Settings -> **Switch User** | Everyone | Choose Therpaist or Patient |
| Today | Tab | Everyone | Pick a patient, see their progress, check off exercises |
| Schedule | Tab | Therapist | List of appointments |
| New Appointment | Schedule -> **+** (sheet) | Therapist | Book an appointment|
| Exercise Library | Tab |  Therapist | Search the wger API |
| Exercise Detail | Exercise Library -> tap a result | Therapist | Category, muscles, and instructions|
| Assign Exercise | Exercise Detaile -> **Assign** (sheet) | Therapist | Add the exercise to a patient's home program |
| Settings | Tab | Therapist and Patient | Apeearance (System / Light / Dark) |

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
         HTTP 200 OK
                
                    Allow: GET, HEAD, OPTIONS
                
                    Content-Type: application/json
                
                    Vary: Accept
                

            {
    "count": 1,
    "next": null,
    "previous": null,
    "results": [
        {
            "id": 2494,
            "uuid": "3096b34e-1781-4f99-8187-d9acac8e712b",
            "created": "2026-08-10T02:41:35.829708+02:00",
            "last_update": "2026-08-10T02:41:35.829723+02:00",
            "last_update_global": "2026-08-10T02:41:38.939513+02:00",
            "category": {
                "id": 9,
                "name": "Legs"
            },
            "muscles": [
                {
                    "id": 10,
                    "name": "Quadriceps femoris",
                    "name_en": "Quads",
                    "is_front": true,
                    "image_url_main": "https://wger.de/static/images/muscles/main/muscle-10.b1445ea1acf6.svg",
                    "image_url_secondary": "https://wger.de/static/images/muscles/secondary/muscle-10.55e36d852778.svg"
                }
            ],
            "muscles_secondary": [],
            "equipment": [
                {
                    "id": 11,
                    "name": "Resistance band"
                }
            ],
            "license": {
                "id": 2,
                "full_name": "Creative Commons Attribution Share Alike 4",
                "short_name": "CC-BY-SA 4",
                "url": "https://creativecommons.org/licenses/by-sa/4.0/deed.en"
            },
            "license_author": "Rehab Hero",
            "images": [
                {
                    "id": 706,
                    "uuid": "02f1ae86-d374-4b5a-b314-a76c487ea1e9",
                    "exercise": 2494,
                    "exercise_uuid": "3096b34e-1781-4f99-8187-d9acac8e712b",
                    "image": "https://wger.de/media/exercise-images/2494/02f1ae86-d374-4b5a-b314-a76c487ea1e9.png",
                    "thumbnails": {
                        "small": "https://wger.de/media/exercise-images/2494/02f1ae86-d374-4b5a-b314-a76c487ea1e9.png.200x200_q85.png",
                        "medium": "https://wger.de/media/exercise-images/2494/02f1ae86-d374-4b5a-b314-a76c487ea1e9.png.400x400_q85.png"
                    },
                    "is_main": true,
                    "style": "1",
                    "license": 2,
                    "license_title": "",
                    "license_object_url": "",
                    "license_author": "Knickers1833",
                    "license_author_url": "",
                    "license_derivative_source_url": "",
                    "author_history": [
                        "Knickers1833"
                    ],
                    "is_ai_generated": false
                },
                {
                    "id": 707,
                    "uuid": "2213ff47-94e8-4884-919f-5af8a2fe9c0f",
                    "exercise": 2494,
                    "exercise_uuid": "3096b34e-1781-4f99-8187-d9acac8e712b",
                    "image": "https://wger.de/media/exercise-images/2494/2213ff47-94e8-4884-919f-5af8a2fe9c0f.png",
                    "thumbnails": {
                        "small": "https://wger.de/media/exercise-images/2494/2213ff47-94e8-4884-919f-5af8a2fe9c0f.png.200x200_q85.png",
                        "medium": "https://wger.de/media/exercise-images/2494/2213ff47-94e8-4884-919f-5af8a2fe9c0f.png.400x400_q85.png"
                    },
                    "is_main": false,
                    "style": "1",
                    "license": 2,
                    "license_title": "",
                    "license_object_url": "",
                    "license_author": "Knickers1833",
                    "license_author_url": "",
                    "license_derivative_source_url": "",
                    "author_history": [
                        "Knickers1833"
                    ],
                    "is_ai_generated": false
                }
            ],
            "translations": [
                {
                    "id": 4976,
                    "uuid": "c9879eb0-894e-479b-b4c4-a1ad394b9987",
                    "name": "Band Terminal Knee extension",
                    "exercise": 2494,
                    "description": "<p>This is an end range strengthening exercise for the knee extensors. Start by looping a band around the back of one knee and anchoring the other end to a stable surface in front of you. Stand in a split stance with the banded knee bent and placed as the front leg. Straighten the knee to pull against the bands resistance and maintain a contraction in your quadriceps for up to 5 seconds before releasing.</p>\n",
                    "description_source": "This is an end range strengthening exercise for the knee extensors. Start by looping a band around the back of one knee and anchoring the other end to a stable surface in front of you. Stand in a split stance with the banded knee bent and placed as the front leg. Straighten the knee to pull against the bands resistance and maintain a contraction in your quadriceps for up to 5 seconds before releasing.",
                    "created": "2026-08-10T02:41:35.909252+02:00",
                    "language": 2,
                    "aliases": [],
                    "notes": [],
                    "license": 2,
                    "license_title": "",
                    "license_object_url": "",
                    "license_author": "Rehab Hero",
                    "license_author_url": "",
                    "license_derivative_source_url": "",
                    "author_history": [
                        "Rehab Hero"
                    ]
                }
            ],
            "variation_group": null,
            "videos": [],
            "author_history": [
                "Rehab Hero"
            ],
            "total_authors_history": [
                "Rehab Hero",
                "Knickers1833"
            ]
        }
    ]
}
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
        plus quick search buttons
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
.modelContainer(for: [Patient.self, Appointment.self, AssignedExercise.self])
```

Small perferences (appearance, role, signed-in state, and the patient's name) are stored in `UserDefaults` with `@AppStorage`:

```swift
@Appstorage("appearance") private var appearance: AppearanceMode = .system
@AppStroage("role") private var role: UserRole = .therapist
@AppStorage("isSignedIn") private var isSignedIn = false
```

> [!WARNING]
> All data is stored **locally on one device** and is not synced and encrypted. The app is not HIPAA compiant and should be used with sample data. 

---

### 3. Role Selection in `ContentView.swift`

The welcome screen saves the chosen role. `ContentView` then decides which tavs to show, so patients never see scheduling or the exercise library:

```swift
Group {
    if !isSignedIn {
    WelcomeView()
    }else {
        TabView{
            TodayView()
            if role == .therapist {
                ScheduleView()
                ExerciseLibrary()
            }
            SettingsView()
        }
    }
}
```

On the Today screen, a computed property picks whose program to show: the signed-in patient's own record, or whichever patient the therapist selected. 

```swift 
private var activePatient: Patient? {
    role == .patient ? patients.first { $0.name == patientName } : selectedPatient
}
```

---


### 4. Animated Check-Off in `TodayView.swift`

Each exercise stores the data it was last completed. A computed property cheecks whether that date is today, so check-offs reset automatically with each day:

```swift
var isDoneToday: Bool {
    if let lastCompleted {
        return Calendar.current.isDateInToday(lastCompleted)
    }
    
    return False
}
```

Tapping an exercise updates `lastCompleted` inside `withAnimation(.spring)`. The circle morphs into a checkmark, the name gets a strikethrough, and the progress ring in the header sweeps forward, giving the patient clear feeback that the exercise was recorded:

```swift
withAnimation(.spring) {
    if exercise.isDoneToday {
        exercise.lastCompleted = nil
    } else {
        exercise.lastCompleted = Date.now
    }
)
```
The ring is a 'ZStack' of two circles. The top one is trimmed to the fraction of exercises completed:

```swift
ZStack {
    Circle()
        .stroke(.white.opacity(0.3), linewidth: 10)
    Circle()
        .trim(from: 0, to: progress)
        .stroke(.white, style: StrokeStyle(lineWidth: 10, lineCap: .round))
        .rotationEffect(.degree(-90))
    Text("\(Int(progress * 100)%")
}
```

---

### 5. Design System in `Theme.swift`

Shared colors live in one place, and a custom `cardStyle()` modifier gives every card the same look:

```swift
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
            .shadow(color: .black.opacity(0.08), radius: 6, y:2)
    }
}
```

Cards use Apple's adaptive system colors, so they are readable in the Light and Dark modes. `ContentView` applies the appearance setting to the whole app with `.preferredColorScheme(appearance.colorScheme)`.

---

## Swift Types Used

| Type | Where | Why |
| --- | --- | --- |
| Class | `Patient`, `Appointment`, `AssignedExercise` | SwiftData `@Model` classes for saved, changeable data |
| Struct | `WgerResponse`, `WgerExercise`, `WgerCategory`, `WgerMuscle`, `WgerTranslation` | Read-only API data decoded with `Codable` |
| Enum | `AppearanceMode` | A fixed set of appearance choices, saved by raw value; `Theme` groups shared colors |
| Array | Search results, a patient's appointments and exercises, quick-searched terms | Ordered lists shown in `List` and `ForEach` |
| Optional | Appointment notes, hold time, therapist note, selected patient, error message | Values that may be empty |
| Tuple | `let (data, _)` in `WgerService` | `URLSession` returns the data and response together |
| Set | `IndexSet` in the delete function | The unique row positions that were swiped to delete |

## SwiftUI Elements Used 

`TabView`, `NavigationStack`, `NavigationLink`, `List`, `Sections`, `Form`, `ScrollView`, `Picker` (segmented and menu), `DatePicker`, `Stepper`, `Toggle`, `TextField`, `Button`, `Image` (SF Symbols), `Label`, `LabeledContent`, `ProgressView`, `ContentUnavailableView`, and sheets. 

---

## Project Structure

```
MyApp/ 
|-- PTCompanionApp.swift        #App entry point and SwiftData container
|-- Models/
|   |--Patient.swift
|   |--Theme.swift              #Shared colors and cardStyle()
|   |--UserRole.swift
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
    |--WelcomeView.swift
```

## Known Limitations

- Roles are chosen on a welcome screen **without passwords nor personal id**. Real authentication is future work.
- Data is stored on one device only, so a therapist and patient cannot share data with each otheer. 
- Many wger exercises lack imaging, so the app only includes instructions only. 
- Appointments can be created and deleted not edited. 
- A therapist's selected patient on the Today screen is not rememebred between launches.

## Future Work

- Secure accounts with real authentication and a cloud backend
- Upcoming appointment card on Today View
- AI-assisted session notes, helping the therapists transcribe their evaluations
- Secure messaging between therapists, clinicians, and patient
- Appointment and exercise reminders + notifications
- Patient Chart

