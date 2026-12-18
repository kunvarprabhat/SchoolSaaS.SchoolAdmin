import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

DioException _errorWith(int status, dynamic data) {
  final options = RequestOptions(path: '/api/Class/UpdateClass');
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: data),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  group('AppException.fromDioError', () {
    test('reads the nested data.error.message', () {
      final e = AppException.fromDioError(_errorWith(400, {
        'message': 'Success',
        'success': false,
        'data': {
          'message': 'One or more validation errors occurred.',
          'success': false,
          'error': {'message': "Sex is required, Name is required, Father's name is required"},
        },
      }));
      expect(e.message, "Sex is required, Name is required, Father's name is required");
      expect(e.statusCode, 400);
    });

    test('ignores the outer message "Success" and uses data.message', () {
      final e = AppException.fromDioError(_errorWith(400, {
        'message': 'Success',
        'success': false,
        'data': {'message': 'Unable to delete data.', 'success': false},
      }));
      expect(e.message, 'Unable to delete data.');
    });

    test('shows a friendly message for the Class.ClassTeacher server bug', () {
      final e = AppException.fromDioError(_errorWith(400, {
        'message': 'Success',
        'success': false,
        'data': {
          'error': {
            'message': "The property 'Class.ClassTeacher' could not be found. Ensure that the property exists and has been included in the model.",
          },
        },
      }));
      expect(e.message, contains('Class edit is not available right now'));
    });

    test('shows a friendly message for the student create ID collision', () {
      final e = AppException.fromDioError(_errorWith(400, {
        'message': 'Success',
        'success': false,
        'data': {
          'message': 'Student Student ID: DPSVAR260003 already exists in the selected state.',
          'success': false,
        },
      }));
      expect(e.message, contains('Student could not be added right now'));
    });

    test('shows a friendly message for student create server error', () {
      final options = RequestOptions(path: '/api/Student/Create');
      final e = AppException.fromDioError(DioException(
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: 500, data: {
          'message': 'Success',
          'success': false,
          'data': {'message': 'Unable to add data.', 'success': false},
        }),
        type: DioExceptionType.badResponse,
      ));
      expect(e.message, contains('Student could not be added right now'));
    });

    test('shows a friendly message for a duplicate employee code', () {
      final e = AppException.fromDioError(_errorWith(500, {
        'message': 'Success',
        'success': false,
        'data': {
          'message': 'An error occurred while saving the entity changes. See the inner exception for details. (Cannot insert duplicate key row in object \'dbo.Employees\' with unique index \'IX_Employees_EmployeeCode\'.)',
          'success': false,
        },
      }));
      expect(e.message, 'This employee code already exists. Please use a different code.');
    });

    test('maps timeouts to a network error', () {
      final options = RequestOptions(path: '/api/Dashboard/GetDashboardData');
      final e = AppException.fromDioError(DioException(
        requestOptions: options,
        type: DioExceptionType.connectionTimeout,
      ));
      expect(e.isNetworkError, isTrue);
    });
  });
}
