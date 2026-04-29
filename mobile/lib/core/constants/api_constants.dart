class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000/api/v1',
  );

  static const String otpRequest = '/auth/otp/request';
  static const String otpVerify = '/auth/otp/verify';
  static const String me = '/auth/me';

  static const String routes = '/routes';
  static const String routesNearby = '/routes/nearby';
  static const String requests = '/ride-requests';
  static const String trips = '/trips';
  static const String ratings = '/ratings';
  static const String verification = '/verification';
}
