/// Public app configuration (no secrets).
class AppConfig {
  /// Production Hosting host used for share links / QR when running locally.
  static const String productionHost = 'shagunly-19ad5.web.app';

  static const String productionOrigin = 'https://$productionHost';

  /// Absolute guest wishlist URL suitable for QR codes and copy-link.
  ///
  /// On localhost/dev, returns the production URL so phones can open the link.
  /// On the deployed host, uses the current origin.
  static String guestWishlistUrl(String slug) {
    final origin = _shareOrigin();
    return '$origin/w/$slug';
  }

  static String _shareOrigin() {
    final base = Uri.base;
    if (!base.hasScheme || base.host.isEmpty || base.host == 'null') {
      return productionOrigin;
    }
    final host = base.host;
    final isLocal = host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '0.0.0.0' ||
        host.endsWith('.local');
    if (isLocal) {
      return productionOrigin;
    }
    final port = base.hasPort && base.port != 80 && base.port != 443
        ? ':${base.port}'
        : '';
    return '${base.scheme}://$host$port';
  }
}
