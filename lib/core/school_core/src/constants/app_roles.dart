/// Normalized role identifiers matching SchoolWeb_Api JWT roles.
class AppRoles {
  AppRoles._();

  static const String superAdmin = 'SuperAdmin';
  static const String admin = 'Admin';
  static const String schoolAdmin = 'SchoolAdmin';
  static const String owner = 'Owner';
  static const String schoolOwner = 'SchoolOwner';
  static const String principal = 'Principal';
  static const String teacher = 'Teacher';
  static const String employee = 'Employee';
  static const String staff = 'Staff';
  static const String student = 'Student';
  static const String parent = 'Parent';
  static const String accountant = 'Accountant';
  static const String transportManager = 'TransportManager';
  static const String driver = 'Driver';
  static const String librarian = 'Librarian';

  static bool matchesAny(String? userRole, List<String> allowed) {
    if (allowed.isEmpty) return true;
    if (userRole == null || userRole.trim().isEmpty) return false;
    final normalized = userRole.trim().toLowerCase();
    return allowed.any((r) => r.trim().toLowerCase() == normalized);
  }
}
