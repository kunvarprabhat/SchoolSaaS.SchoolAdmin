# SchoolSaaS Admin

Students, teachers, classes, fees, timetable & reports

- **Package**: `school_saas_school_admin`
- **Allowed Roles**: `Admin, SchoolAdmin, Owner, SchoolOwner, Principal`
- **Shared Core**: inlined under `lib/core/school_core`
- **Backend API**: `SchoolWeb_Api` (configured via `.env` → `API_BASE_URL`)

## Features
- **Login & session** — branded login, JWT token refresh, role check, secure token storage.
- **Splash screen** — shown while the saved session is restored on startup.
- **Dashboard** — live stats from `/api/Dashboard/GetDashboardData` (students, teachers, classes, fees), pull-to-refresh, and module shortcuts.
- **Account menu** — tap the avatar in the app bar to see name, email, role, school, sign out, and choose appearance: Auto, Light, or Dark.
- **Dark mode** — the theme choice is saved and restored on the next launch.
- **Onboarding** — three intro pages show on first launch, then never again.
- **Copy CSV** — tap the copy icon in any list to copy all rows as CSV text. Paste into Excel or Google Sheets.
- **Student shortcuts** — open a student's details and tap Attendance or Fee Receipts for that student.
- **Module search** — search all 19 modules on the Home screen by name or group.
- **Recent modules** — the last 5 opened modules appear on the Home screen.
- **Offline data** — list results are saved locally. If the network fails, the last saved list shows with a banner: "No internet. Showing saved data."
- **Session expiry** — if token refresh fails, the app clears the session and returns to the login screen.
- **Search** — filters the loaded list as you type and also sends `?search=` to the API on submit.
- **Create / edit / delete** — Students, Teachers, and Classes have forms with validation, error messages, and delete confirmation.
- **Read-only lists** — School Profile, Fees, Timetable, and Reports.

## Included Modules (19)

**People**
- **Students** — add, edit, delete (`ApiEndpoints.students`)
- **Teachers** — add, edit, delete (`ApiEndpoints.employees`)
- **Sections** — class sections (`ApiEndpoints.sections`)
- **Attendance** — pick a student first (`ApiEndpoints.studentAttendance`)

**Academics**
- **Classes** — add, edit, delete (`ApiEndpoints.classes`)
- **Subjects** — subjects and codes (`ApiEndpoints.subjects`)
- **Timetable** — class timetable schedule (`ApiEndpoints.timetable`)
- **Exams** — exam schedule and status (`ApiEndpoints.exams`)

**Finance**
- **Fees** — pending fee collections (`ApiEndpoints.feeCollections`)
- **Fee Receipts** — pick a student first (`ApiEndpoints.feeReceipts`)
- **Overdue Fees** — unpaid and late fees (`ApiEndpoints.feeRecovery`)
- **Expenses** — school expenses (`ApiEndpoints.expenses`)
- **Income** — school income records (`ApiEndpoints.income`)
- **Payroll** — pick an employee first (`ApiEndpoints.payrollByEmployee`, `GET /api/Payroll/Employee/{employeeId}`)
- **Budgets** — budget plans (`ApiEndpoints.budgets`)
- **Accounting** — journal entries (`ApiEndpoints.accountingLedger`)

**School**
- **School Profile** — campus profile & settings (`ApiEndpoints.schoolProfile`)
- **Reports** — school reports dashboard (`ApiEndpoints.reports`)
- **Notices** — school notices (`ApiEndpoints.parentNotices`)

The module list lives in `lib/features/dashboard/domain/school_admin_modules.dart`. The home screen and the Finance tab read from this list.

## Bottom Tabs
Home, Students, Teachers, Classes, Finance.

## Known Backend Issues
- `PUT /api/Class/UpdateClass` always returns 400 on the backend: `The property 'Class.ClassTeacher' could not be found`. The stack trace points to `Repository<T>.Attach(entity, updatedProperties)` (`School.Infrastructure/UnitOfWork/Repository.cs`, line 69), which asks EF Core for a `Class.ClassTeacher` property that is not in the EF model. No other class update route exists on the API. The app shows a clear message for this error instead of the raw text.
- `POST /api/Student/Create` fails on the live API. Without a student ID it returns 400 `Student ID: DPSVAR... already exists`. With a student ID it returns 500 `Unable to add data.`
- `POST /api/Employee` fails after an employee is deleted on the live API. The backend auto-generates the next code (for example `EMPDPSVAR0106`) and hits the unique index `IX_Employees_EmployeeCode` because the soft-deleted row still holds that code. The app shows a friendly message for this error.

## Class API Notes
- Create and update need `courseId`. The Classes form has a Course dropdown that loads `/api/Course/GetAllCourses`.
- Delete uses `DELETE /api/Class/DeleteClass?id={id}`.
- List endpoints are paged by default (10 rows). The app asks for `pageSize=500` to show the full list where the API allows it.

## Run Commands
```bash
flutter create --platforms=android,ios .
flutter pub get
flutter test
flutter run
```
