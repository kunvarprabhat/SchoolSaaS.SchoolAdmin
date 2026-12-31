/// Centralized SchoolWeb_Api endpoint registry used by this SchoolSaaS app.
/// Every route below has been verified against SchoolWeb_Api controllers.
class ApiEndpoints {
  ApiEndpoints._();

  // Authentication & Account
  static const String login = '/api/Account/Login';
  static const String logout = '/api/Account/Logout';
  static const String refreshToken = '/api/Account/RefreshToken';

  // Localization
  static const String localizationResources = '/api/Localization/GetResources';
  static const String updateUserLanguage = '/api/Localization/UpdateUserLanguage';

  // Super Admin & SaaS
  static const String superAdminDashboard = '/api/SuperAdminDashboard/GetDashboardData';
  static const String schools = '/api/Schools/GetAll';
  static const String schoolSubscriptions = '/api/SchoolSubscriptions/GetAll';
  static const String saasPlans = '/api/SaaSManagement/GetPlans';
  static const String saasRevenue = '/api/SaaSManagement/GetInvoices';
  static const String systemSettings = '/api/SystemSetting/GetAll';
  static const String systemHealth = '/api/SystemHealth/GetMetrics';
  static const String tenantStatusHistory = '/api/TenantStatusHistory/GetAll';

  // School Admin
  static const String dashboard = '/api/Dashboard/GetDashboardData';
  static const String dashboardStats = '/api/Dashboard/GetDashboardStats';
  static const String dashboardFeeStats = '/api/Dashboard/GetFeeCollectionStats';
  static const String dashboardAttendanceStats = '/api/Dashboard/GetAttendanceStats';
  static const String clockInOut = '/api/EmployeeDashboard/ClockInOut';
  static const String schoolProfile = '/api/SchoolProfileSettings/GetMyProfileSettings/my-profile';
  static const String students = '/api/Student/GetAll';
  static const String employees = '/api/Employee';
  static const String departments = '/api/Department';
  static const String classes = '/api/Class/GetAllClasses';
  static const String courses = '/api/Course/GetAllCourses';
  static const String sections = '/api/Section/GetAllSections';
  static const String subjects = '/api/Subject';
  static const String timetable = '/api/Timetable';
  static const String reports = '/api/reporting/dashboard';

  // Teacher
  static const String teacherDashboard = '/api/EmployeeDashboard/GetDashboardData';
  static const String markAttendance = '/api/StudentAttendance/MarkBulk';
  static const String studentAttendance = '/api/StudentAttendance/GetByStudent';
  static const String assignments = '/api/AcademicAssignment/GetClassTeacherAssignments';
  static const String createAssignment = '/api/AcademicAssignment/AssignClassTeacher';
  static const String exams = '/api/Exam';
  static const String marksEntry = '/api/Exam/PublishResult';
  static const String aiLessonPlan = '/api/AiLessonPlan/GetAll';
  static const String studentPerformance = '/api/AiStudentPerformance/class-summary';

  // Student
  static const String studentDashboard = '/api/StudentDashboard/GetDashboardData';
  static const String studentProfile = '/api/Student/GetByStudentId';
  static const String studentTimetable = '/api/Timetable/GetByClass';
  static const String examResults = '/api/ExamResult/GetByExam';
  static const String feeSummary = '/api/FeeCollection/GetSummary';
  static const String onlineQuizzes = '/api/OnlineQuiz/GetQuizzesByClass';

  // Parent
  static const String parentChildren = '/api/Parent/GetMyChildren';
  static const String parentChildDashboard = '/api/Parent/GetChildDashboard';
  static const String parentNotices = '/api/Communication/GetNotices';
  static const String parentNotifications = '/api/Notification/GetNotifications';
  static const String onlineFeePayment = '/api/OnlineFeePayment/InitiatePayment';
  static const String circularAck = '/api/CircularAcknowledgment/GetAll';

  // Accountant & Finance
  static const String feeCollections = '/api/FeeCollection/GetPending';
  static const String feeReceipts = '/api/FeeCollection/GetPaymentsByStudent';
  static const String expenses = '/api/Expense/GetExpenses';
  static const String income = '/api/Income/GetIncomes';
  /// Verified on live API: list of payroll records for one employee.
  static String payrollByEmployee(Object employeeId) => '/api/Payroll/Employee/$employeeId';
  static const String payrollGenerate = '/api/Payroll/Generate';
  static const String budgets = '/api/Budget/GetBudgetPlans';
  static const String accountingLedger = '/api/Accounting/GetJournalEntries';
  static const String feeRecovery = '/api/FeeCollection/GetOverdue';
  static const String feePaymentsByDate = '/api/FeeCollection/GetPaymentsByDate';
  static String feeUpiIntent(int installmentId) => '/api/FeeCollection/GenerateUpiIntent/$installmentId';
  static String feeReceiptPdf(int paymentId) => '/api/FeeCollection/DownloadReceiptPdf/$paymentId';

  // Transport
  static const String transportVehicles = '/api/Transport/Vehicles';
  static const String transportDrivers = '/api/DriverTelemetry/GetDrivers';
  static const String transportRoutes = '/api/Transport/Routes';
  static const String transportRouteDetails = '/api/Transport/Routes';
  static const String gpsTelemetry = '/api/DriverTelemetry/GetGpsLogs';
  static const String pushTelemetry = '/api/DriverTelemetry/RecordTelemetry';
  static const String gpsRfidSwipe = '/api/GpsRfidTracking/swipe';
  static String gpsLiveLocation(int busRouteId) => '/api/GpsRfidTracking/live-location/$busRouteId';
  static const String gpsUpdatePing = '/api/GpsRfidTracking/update-ping';
  static const String gpsGeofenceCheck = '/api/GpsRfidTracking/geofence/proximity-check';

  // Library
  static const String libraryBooks = '/api/Library/Books';
  static const String libraryIssuedBooks = '/api/Library/Issues';
  static const String libraryIssueBook = '/api/Library/Issue';
  static const String libraryReturnBook = '/api/Library/Return';
  static const String libraryFines = '/api/Library/Dashboard';
  static const String libraryKiosk = '/api/Library/Books';

  // Soft-Delete Endpoints (CRM & Admission)
  static String deleteCrmLead(int id) => '/api/Crm/leads/$id';
  static String deleteAdmissionCampus(int id) => '/api/Admission/campuses/$id';
  static String deleteAdmissionEducationLevel(int id) => '/api/Admission/education-levels/$id';
  static String deleteAdmissionProgram(int id) => '/api/Admission/programs/$id';
  static String deleteAdmissionBranch(int id) => '/api/Admission/branches/$id';
  static String deleteAdmissionYearSemester(int id) => '/api/Admission/year-semesters/$id';
  static String deleteAdmissionBatch(int id) => '/api/Admission/batches/$id';
  static String deleteAdmissionFormConfig(int id) => '/api/Admission/form-configs/$id';
  static String deleteAdmissionRule(int id) => '/api/Admission/rules/$id';
  static String deleteAdmissionFeeStructure(int id) => '/api/Admission/fee-structures/$id';

  // Organization Profile & Branding
  static const String organizationProfile = '/api/OrganizationProfile';
  static const String organizationProfileUploadFile = '/api/OrganizationProfile/upload-file';
  static const String organizationProfileReset = '/api/OrganizationProfile/reset';
  static const String organizationProfileExport = '/api/OrganizationProfile/export';
  static const String organizationProfileImport = '/api/OrganizationProfile/import';
  static const String organizationProfilePreview = '/api/OrganizationProfile/preview';
  static const String organizationAuditLogs = '/api/Administration/audit-logs';
  static const String commonUploadDocument = '/api/Common/UploadDocument';

  // Extended Finance & Accounting
  static const String chartOfAccounts = '/api/Accounting/GetChartOfAccounts';
  static const String costCenters = '/api/Accounting/GetCostCenters';
  static const String chequeBooks = '/api/Accounting/GetChequeBooks';
  static const String financialYears = '/api/Accounting/GetFinancialYears';
  static const String taxConfigs = '/api/Accounting/GetTaxConfigs';
  static const String trialBalance = '/api/Accounting/GetTrialBalance';
  static const String ledgerStatement = '/api/Accounting/GetLedgerStatement';
  static const String campusWalletTopup = '/api/CampusWallet/topup';
  static const String campusWalletCanteen = '/api/CampusWallet/canteen-purchase';
  static const String feeRecoveryPlan = '/api/FeeRecovery/GeneratePaymentPlan';
  static const String feeRecoveryEmail = '/api/FeeRecovery/SendFeeReminder';
  static const String feeRecoveryBulkEmail = '/api/FeeRecovery/SendBulkFeeReminders';
  static const String feeRecoveryWhatsApp = '/api/FeeRecovery/SendFeeReminderWhatsApp';
  static const String feeRecoveryBulkWhatsApp = '/api/FeeRecovery/SendBulkFeeRemindersWhatsApp';
  static const String payrollSalarySlips = '/api/PayrollSalarySlip/GetSalarySlips';
  static const String statutoryTaxCompute = '/api/StatutoryTax/compute';
}
