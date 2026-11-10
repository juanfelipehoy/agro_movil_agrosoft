/// Constantes globales de la aplicación
class AppConstants {
  AppConstants._();

  // ── Información de la app ──
  static const String appName = 'AgroMóvil';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Gestión Agrícola Integral';

  // ── Configuración de base de datos ──
  static const String databaseName = 'agro_movil.db';
  static const int databaseVersion = 1;

  // ── Configuración de almacenamiento ──
  static const String fotosDirectoryName = 'fotos';
  static const int maxImageQuality = 80;

  // ── Configuración de UI ──
  static const double defaultBorderRadius = 16.0;
  static const double smallBorderRadius = 12.0;
  static const double cardElevation = 0.0;
  static const int maxTransaccionesDisplay = 30;

  // ── Valores por defecto ──
  static const String defaultUnidadArea = 'hectáreas';
  static const String defaultEstadoParcela = 'activo';
  static const String defaultCategoriaNota = 'general';
  static const int defaultColorNota = 4294967295;

  // ── Locale ──
  static const String locale = 'es_CO';
  static const String currencySymbol = '\$';
}
