import 'package:apporium_shared/apporium_shared.dart';
import 'package:test/test.dart';

void main() {
  test('API paths carry the version', () {
    expect(apiPrefix, '/api/v1');
  });

  group('ApiError', () {
    const error = ApiError(code: 'not-found', message: 'No such app.');

    test('has a code for programs and a message for people', () {
      expect(error.toJson(), {'code': 'not-found', 'message': 'No such app.'});
    });

    test('reads what it writes', () {
      expect(ApiError.fromJson(error.toJson()), error);
    });

    test('refuses JSON without a code', () {
      expect(
        () => ApiError.fromJson({'message': 'No such app.'}),
        throwsFormatException,
      );
    });
  });
}
