# SchoolSaaS Admin

Students, teachers, classes, fees, timetable & reports

- **Package**: `school_saas_school_admin`
- **Allowed Roles**: `schoolAdmin, owner, schoolOwner, principal`
- **Shared Core**: `../packages/school_core`
- **Backend API**: `SchoolWeb_Api` (configured via `.env` → `API_BASE_URL`)

## Included Modules
- **School Profile** — Campus profile & settings (`ApiEndpoints.schoolProfile`)
- **Students** — Student management (`ApiEndpoints.students`)
- **Teachers** — Teacher & staff management (`ApiEndpoints.employees`)
- **Classes** — Classes & sections (`ApiEndpoints.classes`)
- **Fees** — Fees management (`ApiEndpoints.feeCollections`)
- **Timetable** — Class timetable schedule (`ApiEndpoints.timetable`)
- **Reports** — School reports dashboard (`ApiEndpoints.reports`)

## Run Commands
```bash
flutter create --platforms=android,ios .
flutter pub get
flutter run
```
