import 'package:flutter_test/flutter_test.dart';
import 'package:hayaa_main/core/Utils/app_routes.dart';
import 'package:hayaa_main/features/splash/views/splash_view.dart';

void main() {
  test('Hayaa route table includes the splash screen and app routes', () {
    expect(appRoutes.containsKey(SplashView.id), isTrue);
    expect(appRoutes.length, greaterThan(10));
  });
}
