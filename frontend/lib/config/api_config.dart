class ApiConfig {
  static const defaultServerUrl = 'http://192.168.1.20:8080';

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultServerUrl,
  );
}
