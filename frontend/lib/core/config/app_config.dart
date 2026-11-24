/// Konfigurasi Global Environment NexBill
class AppConfig {
  static const String appName = 'NexBill';
  
  /// Base API URL.
  /// Secara default menggunakan IP 10.0.2.2 untuk Android Emulator.
  /// Dapat di-override menggunakan --dart-define=API_BASE_URL="https://..."
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  static const String defaultCurrency = 'IDR';
  static const String defaultLocale = 'id_ID';
  static const String timezone = 'Asia/Jakarta';
}
