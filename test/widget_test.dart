import 'package:flutter_test/flutter_test.dart';
import 'package:schedule_system_plus/core/router/app_router.dart';

void main() {
  test('AppRouter starts at dashboard route', () {
    expect(AppRouter.router.routeInformationProvider.value.uri.path, '/dashboard');
  });
}
