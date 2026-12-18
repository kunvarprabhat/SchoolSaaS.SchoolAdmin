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
