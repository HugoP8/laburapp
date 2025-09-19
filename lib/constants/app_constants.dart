class AppConstants {
  // Category mappings
  static const Map<String, String> categoryNames = {
    'construction': 'Construcción',
    'cleaning': 'Limpieza',
    'gardening': 'Jardinería',
    'delivery': 'Delivery',
    'babysitting': 'Cuidado de niños',
    'eldercare': 'Cuidado de ancianos',
    'petcare': 'Cuidado de mascotas',
    'repairs': 'Reparaciones',
    'cooking': 'Cocina',
    'tutoring': 'Tutoría',
    'photography': 'Fotografía',
    'design': 'Diseño',
    'tech': 'Tecnología',
    'other': 'Otros',
  };

  // Category colors
  static const Map<String, int> categoryColors = {
    'construction': 0xFFFF5722,
    'cleaning': 0xFF2196F3,
    'gardening': 0xFF4CAF50,
    'delivery': 0xFFFF9800,
    'babysitting': 0xFFE91E63,
    'eldercare': 0xFF9C27B0,
    'petcare': 0xFF795548,
    'repairs': 0xFF607D8B,
    'cooking': 0xFFFF5722,
    'tutoring': 0xFF3F51B5,
    'photography': 0xFF9E9E9E,
    'design': 0xFF673AB7,
    'tech': 0xFF009688,
    'other': 0xFF757575,
  };

  // Salary type mappings
  static const Map<String, String> salaryTypeNames = {
    'hourly': 'Por hora',
    'daily': 'Por día',
    'project': 'Por proyecto',
    'monthly': 'Mensual',
    'negotiable': 'A negociar',
  };

  // Job type mappings
  static const Map<String, String> jobTypeNames = {
    'fullTime': 'Tiempo completo',
    'partTime': 'Medio tiempo',
    'project': 'Proyecto',
    'emergency': 'Emergencia',
  };

  // User type mappings
  static const Map<String, String> userTypeNames = {
    'worker': 'Trabajador',
    'employer': 'Empleador',
    'both': 'Ambos',
  };

  // Application status mappings
  static const Map<String, String> applicationStatusNames = {
    'pending': 'Pendiente',
    'accepted': 'Aceptada',
    'rejected': 'Rechazada',
    'completed': 'Completada',
  };

  // Job status mappings
  static const Map<String, String> jobStatusNames = {
    'active': 'Activo',
    'paused': 'Pausado',
    'completed': 'Completado',
    'cancelled': 'Cancelado',
  };

  // App configuration
  static const String appName = 'LaburApp';
  static const String appVersion = '1.0.0';
  static const String apiBaseUrl = 'https://api.laburapp.com';
  static const int defaultPageSize = 20;
  static const double defaultRadius = 50.0; // km for location search
  static const int maxImageSizeKB = 2048;
  static const int sessionTimeoutMinutes = 60;

  // Validation constants
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;
  static const int maxDescriptionLength = 1000;
  static const int maxMessageLength = 500;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double cardRadius = 12.0;
  static const double buttonRadius = 8.0;
  static const double avatarRadius = 60.0;

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Shared Preferences keys
  static const String keyCurrentUser = 'current_user';
  static const String keyAuthToken = 'auth_token';
  static const String keyLastLoginDate = 'last_login_date';
  static const String keyUserType = 'user_type';
  static const String keyLocationPermission = 'location_permission';

  // Error messages
  static const String networkError = 'Error de conexión. Verifica tu internet.';
  static const String unknownError = 'Ha ocurrido un error inesperado.';
  static const String invalidCredentials = 'Credenciales inválidas.';
  static const String userNotFound = 'Usuario no encontrado.';
  static const String emailAlreadyExists = 'Este email ya está registrado.';
  static const String sessionExpired = 'Tu sesión ha expirado. Inicia sesión nuevamente.';

  // Success messages
  static const String loginSuccess = 'Inicio de sesión exitoso';
  static const String registrationSuccess = 'Registro exitoso';
  static const String profileUpdated = 'Perfil actualizado correctamente';
  static const String jobCreated = 'Trabajo publicado exitosamente';
  static const String applicationSent = 'Aplicación enviada correctamente';

  // Demo credentials
  static const String demoEmail = 'demo@laburapp.com';
  static const String demoPassword = 'demo123';
}