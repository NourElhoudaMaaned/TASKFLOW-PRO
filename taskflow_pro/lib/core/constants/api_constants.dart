
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8081/taskflow-rest-recovery/api',
  );

  static const String soapUrl = String.fromEnvironment(
    'SOAP_URL',
    defaultValue: 'http://10.0.2.2:8081/taskflow-rest-recovery/TaskSoapService',
  );

  static const String testEndpoint = '/test';
  static const String postgresTestEndpoint = '/postgresql/test';
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String tasksEndpoint = '/tasks';

  static const Duration connectionTimeout =
      Duration(seconds: 20);

  static const Duration receiveTimeout =
      Duration(seconds: 20);
}
