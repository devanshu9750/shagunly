import 'package:flutter_test/flutter_test.dart';
import 'package:shagunly/config/app_config.dart';

void main() {
  test('guestWishlistUrl uses production host pattern', () {
    final url = AppConfig.guestWishlistUrl('priya-arjun');
    expect(url.endsWith('/w/priya-arjun'), isTrue);
    expect(url.startsWith('http'), isTrue);
    // In test/VM, Uri.base is typically opaque/file — falls back to production.
    expect(url, contains(AppConfig.productionHost));
  });
}
