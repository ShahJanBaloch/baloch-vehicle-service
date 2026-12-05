// Logger Utility

import 'package:logger/logger.dart';
import 'package:baloch_vehicle_service/src/config/env.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';

class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      errorMethodCount: 8,
      dateTimeFormat: DateTimeFormat.dateAndTime,
    ),
    level: EnvConfig.enableLogging ? Level.debug : Level.warning,
  );

  static void d(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  static void i(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.i(message, error: error, stackTrace: stackTrace);
  }

  static void w(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  static void e(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  static void wtf(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.wtf(message, error: error, stackTrace: stackTrace);
  }

  // Convenience methods for common scenarios
  static void apiRequest(String method, String endpoint, {Map<String, dynamic>? params}) {
    d('🌐 API Request: $method $endpoint', params);
  }

  static void apiResponse(String method, String endpoint, {dynamic data, int? statusCode}) {
    d('✅ API Response: $method $endpoint (${statusCode ?? 'N/A'})', data);
  }

  static void apiError(String method, String endpoint, Object error, {StackTrace? stackTrace}) {
    e('❌ API Error: $method $endpoint', error, stackTrace);
  }

  static void auth(String action, {String? userId, String? email}) {
    i('🔐 Auth: $action', {'userId': userId, 'email': email});
  }

  static void navigation(String from, String to) {
    d('🧭 Navigation: $from → $to');
  }

  static void ui(String widget, String action) {
    d('🎨 UI: $widget - $action');
  }

  static void database(String operation, String table, [dynamic data]) {
    d('🗄️ DB: $operation on $table', data);
  }

  static void storage(String operation, String path, {String? bucket}) {
    d('📦 Storage: $operation - $path', {'bucket': bucket});
  }

  static void performance(String operation, Duration duration) {
    var ms = duration.inMilliseconds;
    var level = ms > 1000 ? Level.warning : (ms > 500 ? Level.info : Level.debug);
    _logger.log(level, '⚡ Performance: $operation took ${ms}ms');
  }
}

// Performance timer mixin
class PerformanceTimer {

  PerformanceTimer(this._operation) {
    _stopwatch.start();
  }
  final Stopwatch _stopwatch = Stopwatch();
  final String _operation;

  void stop() {
    _stopwatch.stop();
    AppLogger.performance(_operation, _stopwatch.elapsed);
  }

  Duration get elapsed => _stopwatch.elapsed;
}



