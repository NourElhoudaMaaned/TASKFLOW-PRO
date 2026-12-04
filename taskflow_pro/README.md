# TASKFLOW PRO

A full-stack academic productivity and task management application built with **Flutter** (Clean Architecture + Riverpod + Dio) and integrated with a **Java EE 8** backend (**JAX-RS REST API**, **JAX-WS SOAP Web Services**, **HS256 JWT** authentication, **PostgreSQL**, and **GlassFish 5.0.1**).

---

## Project Overview

**TASKFLOW PRO** separates client presentation from enterprise-style backend services:

- **Mobile Frontend (`taskflow_pro/`):** A Material 3 Flutter application supporting Light, Dark, and System themes, persistent JWT sessions, full REST task CRUD, Kanban board workflows, a deadline calendar, productivity analytics, a Pomodoro-style Focus Mode, and SOAP-driven urgency enrichment.
- **Java Backend (`TASKFLOW-REST/`):** A separate Maven WAR project running on GlassFish 5.0.1 (Java 8 / Java EE 8) that exposes JWT-protected REST endpoints, JAX-WS SOAP operations, BCrypt password hashing, and PostgreSQL persistence.

---

## Main Objectives & Key Features

### Authentication & Security
- **User Registration & Login:** Account creation (`username`, `email`, `password` ≥ 8 characters) with automatic post-registration login, plus email/password sign-in.
- **JWT Security:** Stateless HS256 JWT authentication (`Authorization: Bearer <token>`) with 24-hour expiration (`86400000` ms default), encrypted client-side storage via `flutter_secure_storage`, startup `exp` validation, and automatic `401 Unauthorized` session invalidation via `JwtAuthInterceptor`.
- **User Data Isolation:** Server-side `owner_id` enforcement extracted strictly from the verified JWT `SecurityContext` on every task operation.

### Productivity & Task Management
- **Smart Dashboard (Home):** Animated completion progress card, 4-metric overview (`Total`, `To Do`, `In Progress`, `Completed`), Quick Actions (*New Task*, *Open Tasks*, *Focus Mode*), *Today & Overdue*, *Upcoming Deadlines*, and *Priority & Urgency Highlights*.
- **Tasks Workspace (List & Kanban):**
  - Material 3 segmented switcher between **List View** and **3-Column Kanban Board** (`TODO`, `IN_PROGRESS`, `DONE`).
  - Drag-and-drop (`LongPressDraggable` / `DragTarget`) and quick-move status menus backed by server-confirmed `PUT /api/tasks/{id}` updates.
  - Real-time search across title, description, and category, plus status and priority (`HIGH`, `MEDIUM`, `LOW`) filters.
  - Create, edit, and delete modal (`TaskFormSheet`) with title validation (≤ 150 characters), optional `dueDate` picker, and delete confirmation.
- **Calendar:** Interactive monthly grid with task indicator dots by `dueDate` and a selected-day agenda supporting inline completion and editing.
- **Analytics:** Custom-painted completion ring, overview statistics, status and priority distribution bars, schedule insights (*Overdue*, *Due Today*, *Upcoming 7 days*, *Without Due Date*), and top categories.
- **Focus Mode:** Circular `CustomPaint` countdown timer with 25-minute and 50-minute presets, start/pause/resume/reset controls, wall-clock `targetEndTime` tracking that persists across in-app navigation, pending task linking, and server-backed task completion.
- **SOAP Task Urgency:** Consumes `TaskSoapService` (`calculateDaysRemaining` and `calculateUrgency`) for pending tasks with due dates, displaying `OVERDUE`, `CRITICAL`, `URGENT`, `HIGH`, `MEDIUM`, or `LOW` badges and remaining-day labels cached in Riverpod.
- **User Profile & Themes:** Displays authenticated user details (`username`, `email`, `id`), **Light / Dark / System** theme switcher, and logout with confirmation.

---

## Technology Stack

| Layer | Technologies |
| :--- | :--- |
| **Mobile Frontend** | Flutter, Dart (`sdk: ^3.13.4`), Material 3 |
| **State Management** | `flutter_riverpod` (`^3.5.0`) |
| **Networking & Storage** | `dio` (`^5.11.1`), `flutter_secure_storage` (`^9.2.4`) |
| **Backend Runtime** | Java 8 (`1.8`), Java EE 8 (`javax:javaee-api:8.0`), GlassFish 5.0.1 |
| **REST & SOAP** | JAX-RS (`@ApplicationPath("/api")`), JSON-B (Yasson), JAX-WS (`@WebService`) |
| **Security** | JJWT (`0.11.5`, HS256), jBCrypt (`0.4`, cost factor 12) |
| **Database** | PostgreSQL (`org.postgresql:postgresql:42.7.7`) |
| **Build Tools** | Maven (`war` packaging), Gradle (Android) |

---

## System Architecture

```mermaid
flowchart LR
    subgraph Flutter["Flutter App (taskflow_pro)"]
        UI["UI Screens\n(Home, Tasks/Kanban, Calendar,\nAnalytics, Focus, Profile)"]
        RP["Riverpod Providers\n(authProvider, taskProvider,\ntaskUrgencyProvider, themeModeProvider)"]
        DIO["Dio + JwtAuthInterceptor\n+ TokenStorage (Secure Storage)"]
        UI --> RP --> DIO
    end

    subgraph Backend["Java EE 8 Backend (TASKFLOW-REST on GlassFish 5.0.1 :8081)"]
        JWT["JwtAuthenticationFilter\n(@JwtProtected)"]
        REST["JAX-RS REST API\n(/api/auth/*, /api/tasks/*)"]
        SOAP["JAX-WS SOAP Service\n(/TaskSoapService)"]
        SVC["Services & Repositories\n(AuthService, TaskService, JDBC)"]
        JWT --> REST --> SVC
    end

    DB[("PostgreSQL\nDatabase: taskflow")]

    DIO -- "HTTPS/HTTP JSON\nAuthorization: Bearer <JWT>" --> JWT
    DIO -- "HTTP XML (text/xml)\nSOAP 1.1 Envelope" --> SOAP
    SVC -- "JDBC (PreparedStatement)\nlocalhost:5432" --> DB
```

---

## Project Folder Structure

### Workspace Layout

```text
To-Do-List/
├── TASKFLOW-REST/          # Separate Java 8 / Java EE 8 Maven backend
│   ├── pom.xml
│   ├── soap-test.html
│   └── src/main/
│       ├── java/com/taskflow/
│       │   ├── config/     # ApplicationConfig, PostgreSQLConfig
│       │   ├── model/      # Task, User, FocusSession
│       │   ├── repository/ # TaskRepository, UserRepository
│       │   ├── resource/   # PostgreSQLTestResource
│       │   ├── rest/       # AuthResource, TaskResource, TestResource
│       │   ├── security/   # JwtAuthenticationFilter, JwtProtected, JwtUtil, PasswordUtil
│       │   ├── service/    # AuthService, TaskService
│       │   └── soap/       # TaskSoapService
│       └── resources/wsdl/ # TaskSoapService.wsdl, TaskSoapService.xsd
│
└── taskflow_pro/           # Flutter mobile frontend (this project)
    ├── pubspec.yaml
    ├── android/
    ├── lib/
    │   ├── main.dart
    │   ├── app/
    │   │   ├── auth_gate.dart
    │   │   ├── main_shell.dart
    │   │   └── taskflow_app.dart
    │   ├── core/
    │   │   ├── constants/api_constants.dart
    │   │   ├── network/
    │   │   │   ├── dio_client.dart
    │   │   │   ├── injection_container.dart
    │   │   │   ├── jwt_auth_interceptor.dart
    │   │   │   └── token_storage.dart
    │   │   └── theme/
    │   │       ├── app_theme.dart
    │   │       └── theme_provider.dart
    │   └── features/
    │       ├── analytics/presentation/pages/analytics_page.dart
    │       ├── auth/
    │       │   ├── data/
    │       │   ├── domain/
    │       │   └── presentation/
    │       ├── calendar/presentation/pages/calendar_page.dart
    │       ├── dashboard/presentation/
    │       │   ├── pages/dashboard_page.dart
    │       │   ├── providers/task_statistics_provider.dart
    │       │   └── widgets/
    │       ├── focus/presentation/
    │       │   ├── pages/focus_page.dart
    │       │   └── providers/focus_timer_provider.dart
    │       ├── profile/presentation/pages/profile_page.dart
    │       └── tasks/
    │           ├── data/
    │           │   ├── datasources/
    │           │   │   ├── task_remote_data_source.dart
    │           │   │   └── task_soap_data_source.dart
    │           │   ├── models/task_model.dart
    │           │   └── repositories/task_repository_impl.dart
    │           ├── domain/
    │           │   ├── entities/
    │           │   │   ├── task.dart
    │           │   │   └── task_urgency_info.dart
    │           │   ├── repositories/task_repository.dart
    │           │   └── usecases/
    │           └── presentation/
    │               ├── pages/tasks_page.dart
    │               ├── providers/
    │               │   ├── task_filter_provider.dart
    │               │   ├── task_provider.dart
    │               │   └── task_soap_provider.dart
    │               └── widgets/
    │                   ├── kanban_board_view.dart
    │                   ├── task_card.dart
    │                   └── task_form_sheet.dart
    └── test/
        ├── core/network/token_storage_test.dart
        ├── features/focus/presentation/providers/focus_timer_provider_test.dart
        └── features/tasks/
            ├── data/datasources/task_soap_data_source_test.dart
            └── data/models/task_model_test.dart
```

---

## Prerequisites & Required Software (Windows)

- **Flutter SDK** with Dart `^3.13.4`
- **Android Studio / Android Emulator** (tested target: Android Emulator `emulator-5554`, Android 16 / API 36)
- **Java 8 (JDK 1.8)**
- **Apache Maven**
- **GlassFish 5.0.1** (configured on HTTP port `8081`)
- **PostgreSQL** (running on `localhost:5432` with database `taskflow`)

---

## Installation & Configuration

### 1. Backend & Database Setup (`TASKFLOW-REST`)

1. Ensure PostgreSQL is running on `localhost:5432` with a database named `taskflow` containing the `users` and `tasks` tables.
2. Create a `.env` file in `TASKFLOW-REST/` containing your local configuration (do **not** commit `.env` to version control):

   ```env
   PG_USER=your_postgres_username
   PG_PASSWORD=your_postgres_password
   JWT_SECRET=your_random_secret_at_least_32_characters_long
   JWT_EXPIRATION=86400000
   ```

   > **Note:** `PostgreSQLConfig.java` and `JwtUtil.java` load `.env` from `C:/Users/hp/Downloads/To-Do-List/TASKFLOW-REST`. If you clone the repository to a different path, update the `.directory(...)` argument in those two files before building.

3. Build the WAR package using Maven:

   ```powershell
   cd C:\Users\hp\Downloads\To-Do-List\TASKFLOW-REST
   mvn clean package
   ```

4. Start GlassFish 5.0.1 on port `8081` and deploy `target/taskflow-rest.war` with context root `/taskflow-rest-recovery` (matching `ApiConstants` in Flutter).
5. Verify the backend endpoints from your host machine:
   - REST health: `GET http://localhost:8081/taskflow-rest-recovery/api/test`
   - PostgreSQL health: `GET http://localhost:8081/taskflow-rest-recovery/api/postgresql/test`
   - SOAP WSDL: `GET http://localhost:8081/taskflow-rest-recovery/TaskSoapService?wsdl`

### 2. Flutter Application Setup (`taskflow_pro`)

1. Install dependencies:

   ```powershell
   cd C:\Users\hp\Downloads\To-Do-List\taskflow_pro
   flutter pub get
   ```

2. Verify the default backend URLs in `lib/core/constants/api_constants.dart`:
   - `baseUrl`: `http://10.0.2.2:8081/taskflow-rest-recovery/api`
   - `soapUrl`: `http://10.0.2.2:8081/taskflow-rest-recovery/TaskSoapService`

   (`10.0.2.2` maps to the host machine's `localhost` from the Android Emulator. You can override both at runtime using `--dart-define=API_BASE_URL=...` and `--dart-define=SOAP_URL=...`.)

3. Run the app on your Android Emulator (`emulator-5554`):

   ```powershell
   flutter run -d emulator-5554
   ```

---

## API Integration & Endpoints

### REST API (`/taskflow-rest-recovery/api`)

| Method | Endpoint | Auth Required | Description |
| :--- | :--- | :--- | :--- |
| `GET` | `/test` | No | REST API health check |
| `GET` | `/postgresql/test` | No | PostgreSQL connectivity check |
| `POST` | `/auth/register` | No | Register user (`username`, `email`, `password` ≥ 8 chars) |
| `POST` | `/auth/login` | No | Authenticate and receive HS256 JWT + `user` object |
| `GET` | `/tasks` | Bearer JWT | List all tasks belonging to the authenticated user |
| `GET` | `/tasks/{id}` | Bearer JWT | Retrieve a single task by ID |
| `POST` | `/tasks` | Bearer JWT | Create a new task (`title` ≤ 150 chars) |
| `PUT` | `/tasks/{id}` | Bearer JWT | Update an existing task |
| `DELETE` | `/tasks/{id}` | Bearer JWT | Delete a task |

### SOAP Web Service (`/taskflow-rest-recovery/TaskSoapService`)

- **Target Namespace:** `http://soap.taskflow.com/`
- **Operations:**
  - `calculateDaysRemaining(dueDate: yyyy-MM-dd)` → returns signed day difference (`long`).
  - `calculateUrgency(dueDate: yyyy-MM-dd, priority: HIGH|MEDIUM|LOW)` → returns `OVERDUE`, `CRITICAL`, `URGENT`, `HIGH`, `MEDIUM`, or `LOW`.

---

## Testing

The Flutter test suite includes unit tests in `test/`:

- `test/features/tasks/data/models/task_model_test.dart` — JSON serialization/deserialization, enums, and `[UTC]` date parsing.
- `test/core/network/token_storage_test.dart` — JWT `exp` claim expiration and malformed-token checks.
- `test/features/tasks/data/datasources/task_soap_data_source_test.dart` — SOAP XML envelope generation, namespace-safe `<return>` parsing, SOAP Faults, and network error handling.
- `test/features/focus/presentation/providers/focus_timer_provider_test.dart` — `FocusTimerNotifier` presets and `start` / `pause` / `resume` / `reset` / `selectTask` state transitions.

Run static analysis and unit tests locally:

```powershell
cd C:\Users\hp\Downloads\To-Do-List\taskflow_pro
flutter analyze
flutter test
```

*(Note: Run these commands in your local terminal with `pub.dev` access to refresh `pubspec.lock` and execute the full test suite.)*

---

## Screenshots

*Screenshots are not yet included. Add captures from the Android Emulator (`Light` and `Dark` modes) below when available:*

- `[ ] Auth Screen (Login / Register)`
- `[ ] Smart Dashboard (Light & Dark)`
- `[ ] Tasks List & Kanban Board`
- `[ ] Calendar & Analytics`
- `[ ] Focus Mode & Profile`

---

## Security Notes & Configuration Warnings

- **Cleartext HTTP (`AndroidManifest.xml`):** `android:usesCleartextTraffic="true"` is enabled for local Android Emulator development against `http://10.0.2.2:8081`. Before any production release, disable global cleartext traffic and serve the backend over HTTPS.
- **Debug HTTP Logging (`DioClient`):** `LogInterceptor` (with `requestBody: true`, `responseBody: true`) is strictly gated behind `if (kDebugMode)` so passwords and JWT tokens are not logged in release builds.
- **Secrets Management:** Never commit `.env` files, `JWT_SECRET`, or database credentials to Git.
- **Hardcoded `.env` Path in Backend:** `PostgreSQLConfig.java` and `JwtUtil.java` reference an absolute local directory path for `.env`; externalize or update this path when deploying to another environment.

---

## Future Improvements

- Persist `ThemeMode` preference locally across app restarts.
- Add widget and integration tests for `AuthPage`, `DashboardPage`, `TasksPage`, `CalendarPage`, `AnalyticsPage`, and `FocusPage`.
- Support editing/creating tasks directly for a pre-selected date from `CalendarPage`.
- Externalize Java backend `.env` / JNDI configuration and enable HTTPS for production deployment.

---

## Project Information

- **Project:** TASKFLOW PRO (Academic Full-Stack Project)
- **Frontend:** `taskflow_pro` (Flutter / Dart / Riverpod / Dio)
- **Backend:** `TASKFLOW-REST` (Java 8 / Java EE 8 / GlassFish 5.0.1 / PostgreSQL)
