# TASKFLOW PRO

A full-stack academic productivity and task management system combining a **Flutter** mobile frontend (`taskflow_pro/`) with a **Java EE 8** enterprise backend (`TASKFLOW-REST/`) powered by **JAX-RS REST**, **JAX-WS SOAP**, **HS256 JWT**, **PostgreSQL**, and **GlassFish 5.0.1**.

---

## Repository Structure

This root workspace (`To-Do-List/`) contains two independent projects that communicate over HTTP (JSON REST + XML SOAP):

| Folder | Role | Stack |
| :--- | :--- | :--- |
| `taskflow_pro/` | Mobile Frontend | Flutter, Dart, Material 3, Riverpod, Dio, `flutter_secure_storage` |
| `TASKFLOW-REST/` | Backend Server | Java 8, Java EE 8, JAX-RS, JAX-WS SOAP, JJWT, jBCrypt, PostgreSQL, Maven, GlassFish 5.0.1 |

---

## Main Objectives & Key Features

### Backend (`TASKFLOW-REST/`)
- **RESTful API (`/taskflow-rest-recovery/api`):**
  - User registration (`POST /auth/register`) and login (`POST /auth/login`) with BCrypt password hashing (`BCrypt.gensalt(12)`).
  - Stateless HS256 JWT generation (`JwtUtil`) and request filtering (`JwtAuthenticationFilter` via `@JwtProtected`).
  - Full task CRUD (`GET`, `POST`, `PUT`, `DELETE` on `/tasks`) with server-side `owner_id` isolation derived strictly from the verified JWT `SecurityContext`.
  - Health-check endpoints (`/test`, `/postgresql/test`).
- **SOAP Web Services (`/taskflow-rest-recovery/TaskSoapService`):**
  - `calculateDaysRemaining(dueDate)` — Computes signed days remaining from `LocalDate.now()`.
  - `calculateUrgency(dueDate, priority)` — Classifies urgency (`OVERDUE`, `CRITICAL`, `URGENT`, `HIGH`, `MEDIUM`, `LOW`).
- **PostgreSQL Persistence:** Parameterized JDBC `PreparedStatement` repositories (`UserRepository`, `TaskRepository`) with UTC-safe `DATE` binding and retrieval.

### Frontend (`taskflow_pro/`)
- **Authentication & Session Management:** Register (with automatic post-registration login), Login, Logout with confirmation, encrypted JWT persistence (`flutter_secure_storage`), startup `exp` claim verification, and automatic `401` session invalidation.
- **Smart Dashboard (Home):** Animated completion progress, 4-metric overview (`Total`, `To Do`, `In Progress`, `Completed`), Quick Actions (*New Task*, *Open Tasks*, *Focus Mode*), *Today & Overdue*, *Upcoming Deadlines*, and *Priority & Urgency Highlights*.
- **Tasks Workspace (List & Kanban Board):** Material 3 segmented switcher between List View and 3-column Kanban Board (`TODO`, `IN_PROGRESS`, `DONE`) with drag-and-drop and quick-move menus backed by server-confirmed updates, search, and status/priority filters.
- **Calendar:** Interactive monthly calendar with `dueDate` task indicators and selected-day agenda.
- **Analytics:** Custom-painted completion ring, status and priority distributions, schedule insights, and top categories.
- **Focus Mode:** Circular `CustomPaint` countdown timer with 25-minute and 50-minute presets, start/pause/resume/reset, wall-clock `targetEndTime` persistence across navigation, pending task linking, and server-backed completion.
- **SOAP Task Urgency:** Consumes `TaskSoapService` for pending tasks with due dates and caches results in Riverpod by `(yyyy-MM-dd, priority)`.
- **Themes & Profile:** Material 3 **Light**, **Dark**, and **System** themes, plus User Profile (`username`, `email`, `id`).

---

## System Architecture

```mermaid
flowchart LR
    subgraph Frontend["Flutter Mobile App (taskflow_pro/)"]
        UI["UI Screens\n(Auth, Home, Tasks/Kanban,\nCalendar, Analytics, Focus, Profile)"]
        RP["Riverpod Providers\n(authProvider, taskProvider,\ntaskUrgencyProvider, themeModeProvider)"]
        DIO["Dio Client + JwtAuthInterceptor\n+ TokenStorage (Secure Storage)"]
        UI --> RP --> DIO
    end

    subgraph Backend["Java EE 8 Backend (TASKFLOW-REST/ on GlassFish 5.0.1 :8081)"]
        JWT["JwtAuthenticationFilter\n(@JwtProtected)"]
        REST["JAX-RS REST Resources\n(/api/auth/*, /api/tasks/*,\n/api/test, /api/postgresql/test)"]
        SOAP["JAX-WS SOAP Endpoint\n(/TaskSoapService)"]
        SVC["Services & JDBC Repositories\n(AuthService, TaskService,\nUserRepository, TaskRepository)"]
        JWT --> REST --> SVC
    end

    DB[("PostgreSQL (:5432)\nDatabase: taskflow\n(users, tasks)")]

    DIO -- "HTTP JSON\nAuthorization: Bearer <JWT>" --> JWT
    DIO -- "HTTP XML (text/xml)\nSOAP 1.1 Envelope" --> SOAP
    SVC -- "JDBC PreparedStatement" --> DB
```

---

## Complete Folder Structure

```text
To-Do-List/
├── README.md
├── TASKFLOW-REST/
│   ├── pom.xml
│   ├── soap-test.html
│   └── src/main/
│       ├── java/com/taskflow/
│       │   ├── config/
│       │   │   ├── ApplicationConfig.java
│       │   │   └── PostgreSQLConfig.java
│       │   ├── model/
│       │   │   ├── FocusSession.java
│       │   │   ├── Task.java
│       │   │   └── User.java
│       │   ├── repository/
│       │   │   ├── TaskRepository.java
│       │   │   └── UserRepository.java
│       │   ├── resource/
│       │   │   └── PostgreSQLTestResource.java
│       │   ├── rest/
│       │   │   ├── AuthResource.java
│       │   │   ├── TaskResource.java
│       │   │   └── TestResource.java
│       │   ├── security/
│       │   │   ├── JwtAuthenticationFilter.java
│       │   │   ├── JwtProtected.java
│       │   │   ├── JwtUtil.java
│       │   │   └── PasswordUtil.java
│       │   ├── service/
│       │   │   ├── AuthService.java
│       │   │   └── TaskService.java
│       │   └── soap/
│       │       └── TaskSoapService.java
│       └── resources/wsdl/
│           ├── TaskSoapService.wsdl
│           └── TaskSoapService.xsd
└── taskflow_pro/
    ├── README.md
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
    │           ├── domain/
    │           └── presentation/
    └── test/
        ├── core/network/token_storage_test.dart
        ├── features/focus/presentation/providers/focus_timer_provider_test.dart
        └── features/tasks/
            ├── data/datasources/task_soap_data_source_test.dart
            └── data/models/task_model_test.dart
```

---

## Prerequisites (Windows)

- **Java 8 (JDK 1.8)**
- **Apache Maven**
- **GlassFish 5.0.1** (HTTP listener on port `8081`)
- **PostgreSQL** (running on `localhost:5432`, database `taskflow`)
- **Flutter SDK** (`Dart ^3.13.4`)
- **Android Studio / Android Emulator** (tested target: `emulator-5554`, Android 16 / API 36)

---

## Installation & Execution (From Root `To-Do-List/`)

### Step 1 — Configure & Run the Java Backend (`TASKFLOW-REST/`)

1. Ensure PostgreSQL is running on `localhost:5432` and create the `taskflow` database and tables.

   *(No `.sql` initialization script is included in `TASKFLOW-REST/`; the reference schema below is reconstructed directly from the JDBC queries in `UserRepository.java` and `TaskRepository.java`:)*

   ```sql
   CREATE DATABASE taskflow;

   \c taskflow;

   CREATE TABLE users (
       id SERIAL PRIMARY KEY,
       username VARCHAR(100) NOT NULL,
       email VARCHAR(255) UNIQUE NOT NULL,
       password_hash VARCHAR(255) NOT NULL,
       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
       updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
   );

   CREATE TABLE tasks (
       id SERIAL PRIMARY KEY,
       title VARCHAR(150) NOT NULL,
       description TEXT,
       category VARCHAR(100),
       priority VARCHAR(20) NOT NULL,
       status VARCHAR(20) NOT NULL,
       due_date DATE,
       owner_id INTEGER NOT NULL REFERENCES users(id),
       created_at TIMESTAMP NOT NULL,
       updated_at TIMESTAMP NOT NULL
   );
   ```

2. Create `TASKFLOW-REST/.env` (never commit this file to Git):

   ```env
   PG_USER=your_postgres_username
   PG_PASSWORD=your_postgres_password
   JWT_SECRET=your_random_secret_at_least_32_characters_long
   JWT_EXPIRATION=86400000
   ```

   > **Important Portability Note:** Both `TASKFLOW-REST/src/main/java/com/taskflow/config/PostgreSQLConfig.java` and `TASKFLOW-REST/src/main/java/com/taskflow/security/JwtUtil.java` hardcode `.directory("C:/Users/hp/Downloads/To-Do-List/TASKFLOW-REST")` when loading `.env`. If you clone or move this repository to another directory, update `.directory(...)` in **both** files to match your local `TASKFLOW-REST` path before building.

3. Build the WAR artifact:

   ```powershell
   cd TASKFLOW-REST
   mvn clean package
   ```

4. Start GlassFish 5.0.1 on port `8081` and deploy `target/taskflow-rest.war` with the exact context root `taskflow-rest-recovery` (required because `pom.xml` sets `<finalName>taskflow-rest</finalName>`):

   ```powershell
   asadmin --port 4848 deploy --force=true --contextroot taskflow-rest-recovery target\taskflow-rest.war
   ```

   *(Alternatively, deploy `TASKFLOW-REST\target\taskflow-rest.war` via the GlassFish Admin Console on port `4848` and set **Context Root** to `taskflow-rest-recovery`.)*

5. Verify backend endpoints on your host:
   - `GET http://localhost:8081/taskflow-rest-recovery/api/test`
   - `GET http://localhost:8081/taskflow-rest-recovery/api/postgresql/test`
   - `GET http://localhost:8081/taskflow-rest-recovery/TaskSoapService?wsdl`

### Step 2 — Configure & Run the Flutter App (`taskflow_pro/`)

1. Open a terminal in the root `To-Do-List/` directory (or run `cd ..` first if continuing in the same terminal from `TASKFLOW-REST/`), then install Flutter dependencies:

   ```powershell
   cd taskflow_pro
   flutter pub get
   ```

2. `taskflow_pro/lib/core/constants/api_constants.dart` defaults to the Android Emulator host alias (`10.0.2.2`):
   - REST: `http://10.0.2.2:8081/taskflow-rest-recovery/api`
   - SOAP: `http://10.0.2.2:8081/taskflow-rest-recovery/TaskSoapService`

   Override at runtime if needed:

   ```powershell
   flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8081/taskflow-rest-recovery/api --dart-define=SOAP_URL=http://10.0.2.2:8081/taskflow-rest-recovery/TaskSoapService
   ```

3. Launch on the Android Emulator:

   ```powershell
   flutter run -d emulator-5554
   ```

---

## API & Service Documentation

### REST Endpoints (`/taskflow-rest-recovery/api`)

| Method | Endpoint | Auth | Request / Response Summary |
| :--- | :--- | :--- | :--- |
| `GET` | `/test` | Public | Returns REST API health JSON |
| `GET` | `/postgresql/test` | Public | Executes `SELECT version()` against `taskflow` DB |
| `POST` | `/auth/register` | Public | Body: `{username, email, password (≥8)}`; returns `201` + `user` |
| `POST` | `/auth/login` | Public | Body: `{email, password}`; returns `200` + `token` (JWT) + `user` |
| `GET` | `/tasks` | Bearer JWT | Returns all tasks for the authenticated `owner_id` |
| `GET` | `/tasks/{id}` | Bearer JWT | Returns task by ID (or `404` if missing / not owned) |
| `POST` | `/tasks` | Bearer JWT | Creates task (`title` ≤ 150 chars, `HIGH`/`MEDIUM`/`LOW`, `TODO`/`IN_PROGRESS`/`DONE`) |
| `PUT` | `/tasks/{id}` | Bearer JWT | Updates task and returns refreshed record from PostgreSQL |
| `DELETE` | `/tasks/{id}` | Bearer JWT | Deletes task owned by the authenticated user |

### SOAP Operations (`/taskflow-rest-recovery/TaskSoapService`)

- **Target Namespace:** `http://soap.taskflow.com/`
- `calculateDaysRemaining(dueDate: yyyy-MM-dd)` → signed day count (`long`)
- `calculateUrgency(dueDate: yyyy-MM-dd, priority: HIGH|MEDIUM|LOW)` → `OVERDUE`, `CRITICAL`, `URGENT`, `HIGH`, `MEDIUM`, or `LOW`

---

## Testing

From `To-Do-List/taskflow_pro/`:

```powershell
flutter analyze
flutter test
```

Unit tests included in `taskflow_pro/test/`:
- `test/features/tasks/data/models/task_model_test.dart` — JSON parsing, enums, and `[UTC]` date handling.
- `test/core/network/token_storage_test.dart` — JWT `exp` claim expiration checks.
- `test/features/tasks/data/datasources/task_soap_data_source_test.dart` — SOAP XML envelopes, namespace-safe `<return>` parsing, SOAP Faults, and network error handling.
- `test/features/focus/presentation/providers/focus_timer_provider_test.dart` — `FocusTimerNotifier` presets and timer state transitions.

---

## Screenshots

*Screenshots are not yet added. Add emulator captures (Light & Dark modes) here when ready:*

- `[ ] Authentication (Login / Register)`
- `[ ] Smart Dashboard (Light & Dark)`
- `[ ] Tasks List & Kanban Board`
- `[ ] Calendar & Analytics`
- `[ ] Focus Mode & Profile`

---

## Security Notes

- `android:usesCleartextTraffic="true"` is enabled in `taskflow_pro/android/app/src/main/AndroidManifest.xml` for local Android Emulator HTTP development (`http://10.0.2.2:8081`). Use HTTPS before production deployment.
- Dio `LogInterceptor` (`requestBody: true`, `responseBody: true`) is gated behind `kDebugMode` so credentials and JWTs are not logged in release builds.
- Never commit `TASKFLOW-REST/.env` or real secrets to version control.

---

## Project Information

- **Project:** TASKFLOW PRO (Academic Full-Stack Project)
- **Components:** `taskflow_pro/` (Flutter Frontend) & `TASKFLOW-REST/` (Java EE 8 Backend)
