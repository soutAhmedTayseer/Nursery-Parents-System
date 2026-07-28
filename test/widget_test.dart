import 'package:flutter_test/flutter_test.dart';
import 'package:nursery_parents_system/bootstrap.dart';
import 'package:nursery_parents_system/core/routes/app_router.dart';

void main() {
  test('MyApp widget compiles and is constructible', () {
    // Verify the app widget can be instantiated with required AppRouter
    final router = AppRouter();
    final app = MyApp(appRouter: router);
    expect(app, isNotNull);
    expect(app.appRouter, isNotNull);
  });
}
