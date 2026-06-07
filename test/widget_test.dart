import 'package:flutter_test/flutter_test.dart';
import 'package:veggie_order_app/core/theme/app_theme.dart';

void main() {
  test('App theme is configured', () {
    expect(AppTheme.lightTheme.colorScheme.primary, isNotNull);
  });
}
