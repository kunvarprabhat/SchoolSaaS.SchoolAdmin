/// Endpoints used only by SchoolAdmin module CRUD actions.
/// Shared list endpoints live in [ApiEndpoints].
class ModuleEndpoints {
  ModuleEndpoints._();

  static const String studentCreate = '/api/Student/Create';
  static const String studentUpdate = '/api/Student/Update';
  static const String studentDelete = '/api/Student/Delete';

  static const String classCreate = '/api/Class/CreateClass';
  static const String classUpdate = '/api/Class/UpdateClass';
  static const String classDelete = '/api/Class/DeleteClass';

  /// Template used by the Payroll module before an employee is picked.
  static const String payrollByEmployeeTemplate = '/api/Payroll/Employee/{employeeId}';
}
