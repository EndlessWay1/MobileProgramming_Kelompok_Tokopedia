class AppConfig {
  // Bisa di-override saat run, contoh:
  // flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    return 'https://tokopediabackend-xi.vercel.app';
  }
}