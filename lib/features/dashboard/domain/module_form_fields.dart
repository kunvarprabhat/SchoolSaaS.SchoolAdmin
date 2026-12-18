import 'package:school_saas_school_admin/core/school_core/school_core.dart';

/// Form fields for the Students module.
const kStudentFormFields = <CrudFieldSpec>[
  CrudFieldSpec(key: 'name', label: 'Full Name'),
  CrudFieldSpec(key: 'fathersName', label: "Father's Name"),
  CrudFieldSpec(key: 'sex', label: 'Gender', type: CrudFieldType.dropdown, options: ['Male', 'Female', 'Other']),
  CrudFieldSpec(key: 'motherName', label: "Mother's Name", required: false),
  CrudFieldSpec(key: 'mobileNo', label: 'Mobile', type: CrudFieldType.phone, required: false),
];

/// Form fields for the Teachers (Employee) module.
const kTeacherFormFields = <CrudFieldSpec>[
  CrudFieldSpec(key: 'firstName', label: 'First Name'),
  CrudFieldSpec(key: 'lastName', label: 'Last Name'),
  CrudFieldSpec(key: 'email', label: 'Email', type: CrudFieldType.email),
  CrudFieldSpec(key: 'mobileNumber', label: 'Mobile', type: CrudFieldType.phone),
  CrudFieldSpec(key: 'gender', label: 'Gender', type: CrudFieldType.dropdown, options: ['Male', 'Female', 'Other']),
  CrudFieldSpec(key: 'dateOfBirth', label: 'Date of Birth', type: CrudFieldType.date),
  CrudFieldSpec(key: 'joiningDate', label: 'Joining Date', type: CrudFieldType.date),
  CrudFieldSpec(
    key: 'departmentId',
    label: 'Department',
    type: CrudFieldType.remoteDropdown,
    optionsEndpoint: ApiEndpoints.departments,
    optionIdKey: 'id',
    optionLabelKey: 'name',
  ),
  CrudFieldSpec(
    key: 'employeeCode',
    label: 'Employee Code',
    required: false,
    hint: 'Leave blank on create (auto-generated)',
  ),
];

/// Form fields for the Classes module.
const kClassFormFields = <CrudFieldSpec>[
  CrudFieldSpec(key: 'name', label: 'Class Name'),
  CrudFieldSpec(
    key: 'courseId',
    label: 'Course',
    type: CrudFieldType.remoteDropdown,
    optionsEndpoint: ApiEndpoints.courses,
    optionIdKey: 'id',
    optionLabelKey: 'name',
  ),
  CrudFieldSpec(key: 'capacity', label: 'Capacity', type: CrudFieldType.number),
  CrudFieldSpec(key: 'academicYear', label: 'Academic Year', hint: '2026-2027'),
  CrudFieldSpec(key: 'section', label: 'Section', required: false, hint: 'A'),
];
