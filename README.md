# ⚡ Bolt Workout Planner

A premium, professional-grade Flutter CRUD application built for tracking workouts, organizing exercises, and custom-crafting workout splits. This project strictly adheres to **Clean Architecture**, uses the **latest Bloc state management** standard, and relies on **Dio** for robust network requests. 

It connects to a public Beeceptor API under the base endpoint `https://cab6c79ac438b63f37a5.free.beeceptor.com` supporting full CRUD on two key resources:
1. `exercises`
2. `plans`

---

## 📸 Screenshots & Aesthetics
Designed to impress at first glance, the application leverages an immersive slate-dark aesthetic with royal purple accents and emerald highlights, completely bypassing default browser/device constraints.

*(Add actual screenshots here upon deployment/running on device)*
- **Dashboard / Plans Tab**: Sleek, glassmorphic workout cards displaying statistics, routine tags, difficulty, and quick actions.
- **Exercises / Library Tab**: Beautifully filtered lists with swipe-to-delete support, search inputs, and modern category chips.
- **Detail Split View**: High-fidelity split routine details with custom indicators and total statistics.
- **Interactive Modals**: Polished bottom sheets for Creating/Editing plans with live checklist selections.

---

## 🛠️ Technology Stack
* **Core Framework**: Flutter (Material 3 enabled)
* **State Management**: Latest `flutter_bloc: ^9.1.1` for predictable, unidirectional data flows.
* **Network Client**: `dio: ^5.9.2` for robust REST API interaction, custom timeouts, logs, and unified error handling.
* **Object Comparison**: `equatable: ^2.0.8` for efficient rebuild lifecycle management in Bloc.

---

## 📐 Clean Architecture & Project Structure
The project is decoupled into self-contained layers that strictly separate business logic, data models, and UI, ensuring outstanding scalability:

```
lib/
├── core/
│   ├── network/            # Dio network client and error interceptor
│   └── theme/              # Immersive dark mode design system and tokens
├── data/
│   ├── models/             # Pure models (Exercise & Plan) with JSON parsing
│   └── repositories/       # API call handlers & intelligent local-first caching
├── logic/
│   └── blocs/              # Exercises and Plans BLoCs (State/Event handlers)
├── presentation/
│   ├── screens/            # Home, Exercises, Plans, and Detail Screens
│   └── widgets/            # Custom spinners, custom error widgets
└── main.dart               # Dependency injection root and MultiBlocProvider bootstrap
```

### Unidirectional Data Flow Diagram
```
┌─────────────────────────────────────────────────────────┐
│                    Presentation UI                      │
└───────┬─────────────────────────────────────────▲───────┘
        │ Dispatches Events                       │ Emits States
┌───────▼─────────────────────────────────────────┼───────┐
│                   Bloc Layer                    │
└───────┬─────────────────────────────────────────▲───────┘
        │ Calls Repositories                      │ Resolves Data
┌───────▼─────────────────────────────────────────┼───────┐
│                Repository Layer                 │
└───────┬─────────────────────────────────────────▲───────┘
        │ Sends Requests                          │ Decodes JSON
┌───────▼─────────────────────────────────────────┼───────┐
│               Dio Client Layer                  │
└───────┬─────────────────────────────────────────▲───────┘
        │ HTTP Methods (GET, POST, PUT, DELETE)   │ API Responses
┌───────▼─────────────────────────────────────────┼───────┐
│             Beeceptor Public API                │
└──────────────────────────────────────────────────┘
```

---

## 🚀 Advanced Technical Features

### 1. Robust Network Client & Unified Error Interceptors
The `DioClient` provides an isolated HTTP wrapper configured with:
* Universal headers (`Content-Type`, `Accept`).
* Explicit 10-second connect/receive timeouts.
* **BadResponse / ConnectionError mapping**: Automatically converts raw network failures (timeouts, 500s, offline drops) into user-friendly error dialogues.

### 2. Local-First Caching Fallbacks (Perfect for Presentations!)
Since public free Beeceptor endpoints are stateless and do not save data permanently in the cloud, our repository features a **smart local-first cache layer**:
* On `GET`, it fetches initial mock data from Beeceptor. If the API is offline, it serves beautiful default exercises.
* On `POST` / `PUT` / `DELETE`, it executes real network calls (meeting assignment criteria), while simultaneously updating the in-memory repository list.
* This guarantees that your CRUD operations (create new plans, change sets/reps, delete items) work **flawlessly and instantly** inside the app, even if the public server resets!

### 3. Integrated Cross-Resource Multi-Select Forms
When creating or editing a **Workout Plan**, the application pulls all available exercises from the `ExerciseBloc` and presents them as a dynamic checkable checklist. This beautifully showcases integration between the two endpoints.

---

## 🏃 Getting Started & Running the App

### Prerequisites
Make sure you have the [Flutter SDK installed](https://docs.flutter.dev/get-started/install) on your system.

### 1. Clone the repository
```bash
git clone <your-repository-url>
cd workout_plan
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Run Static Code Analysis
Ensure the codebase satisfies the strict Dart linting rules:
```bash
flutter analyze
```

### 4. Execute Unit & Widget Tests
Run the automated test suites to verify compile-safety:
```bash
flutter test
```

### 5. Launch the application
To launch the app on your connected emulator, browser, or physical device:
```bash
flutter run
```

### 6. Build production bundles
To compile a standalone web version:
```bash
flutter build web
```
This compiled version will be located in the `build/web/` folder.
