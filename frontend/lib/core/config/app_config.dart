/// Konfigurasi Global Environment NexBill
class AppConfig {
  static const String appName = 'NexBill';

  /// Base API URL (tanpa trailing slash dan tanpa suffix `/v1`, karena setiap
  /// endpoint provider menggunakan path `/v1/...`).
  ///
  /// Default: `http://10.0.2.2:8000/api` untuk Android Emulator lokal.
  /// Production build:
  /// `flutter build apk --release --dart-define=API_BASE_URL=https://<domain>.up.railway.app/api`
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  /// Defensive normalization: menghapus trailing slash dan mencegah duplikasi `/v1/v1`.
  static String get normalizedApiBaseUrl {
    var url = apiBaseUrl.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (url.endsWith('/api/v1')) {
      url = url.substring(0, url.length - 3);
    }
    return url;
  }

  static bool get isHttps => normalizedApiBaseUrl.startsWith('https://');

  static const String defaultCurrency = 'IDR';
  static const String defaultLocale = 'id_ID';
  static const String timezone = 'Asia/Jakarta';
}
