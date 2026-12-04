import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:http/http.dart' as http;

import '../database/database_helper.dart';
import '../utils/app_utils.dart';

enum IotConnection { none, wifi, bluetooth, demo }

class SensorSpec {
  final String key;
  final String label;
  final String unit;
  final IconData icon;
  final double min;
  final double max;
  final double idealMin;
  final double idealMax;

  const SensorSpec({
    required this.key,
    required this.label,
    required this.unit,
    required this.icon,
    required this.min,
    required this.max,
    required this.idealMin,
    required this.idealMax,
  });

  double get range => max - min;

  bool isHealthy(double? value) {
    if (value == null) return false;
    return value >= idealMin && value <= idealMax;
  }
}

class IotAlert {
  final int id;
  final String sensor;
  final String message;
  final String level;
  final DateTime createdAt;
  final bool leida;

  const IotAlert({
    required this.id,
    required this.sensor,
    required this.message,
    required this.level,
    required this.createdAt,
    required this.leida,
  });

  factory IotAlert.fromMap(Map<String, dynamic> map) => IotAlert(
        id: map['id'] as int,
        sensor: map['sensor'] as String,
        message: map['mensaje'] as String,
        level: map['nivel'] as String? ?? 'Informativa',
        createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
            DateTime.now(),
        leida: (map['leida'] as num?)?.toInt() == 1,
      );
}

class IotService extends ChangeNotifier {
  IotService() {
    loadAlerts();
  }

  static const List<SensorSpec> sensors = [
    SensorSpec(
      key: 'temperatura',
      label: 'Temperatura',
      unit: '°C',
      icon: Icons.thermostat_rounded,
      min: 0,
      max: 50,
      idealMin: 16,
      idealMax: 32,
    ),
    SensorSpec(
      key: 'humedad_aire',
      label: 'Humedad aire',
      unit: '%',
      icon: Icons.water_drop_outlined,
      min: 0,
      max: 100,
      idealMin: 35,
      idealMax: 85,
    ),
    SensorSpec(
      key: 'humedad_suelo',
      label: 'Humedad suelo',
      unit: '%',
      icon: Icons.grass_rounded,
      min: 0,
      max: 100,
      idealMin: 30,
      idealMax: 75,
    ),
    SensorSpec(
      key: 'uv',
      label: 'Radiación UV',
      unit: 'UV',
      icon: Icons.wb_sunny_outlined,
      min: 0,
      max: 12,
      idealMin: 0,
      idealMax: 7,
    ),
    SensorSpec(
      key: 'gas',
      label: 'Calidad del aire',
      unit: 'ppm',
      icon: Icons.air_rounded,
      min: 0,
      max: 4095,
      idealMin: 0,
      idealMax: 1400,
    ),
    SensorSpec(
      key: 'infrarrojo',
      label: 'Infrarrojo',
      unit: 'raw',
      icon: Icons.sensors_rounded,
      min: 0,
      max: 4095,
      idealMin: 0,
      idealMax: 2600,
    ),
  ];

  IotConnection _connection = IotConnection.none;
  bool _connecting = false;
  String _status = 'Sin conexión';
  String? _deviceName;
  DateTime? _lastUpdate;
  String _wifiIp = '192.168.4.1';
  String _wifiPath = '/data';
  final Map<String, double> _values = {};
  final Map<String, List<double>> _history = {};
  final List<IotAlert> _alerts = [];
  List<ScanResult> _scanResults = [];
  bool _scanning = false;
  int _saveTick = 0;
  final Map<String, DateTime> _lastAlertAt = {};

  Timer? _pollTimer;
  Timer? _demoTimer;
  StreamSubscription<List<ScanResult>>? _scanSub;
  StreamSubscription<List<int>>? _bleSub;
  BluetoothDevice? _bleDevice;
  DateTime? _lastPersistAt;

  IotConnection get connection => _connection;
  bool get connecting => _connecting;
  bool get isConnected => _connection != IotConnection.none;
  String get status => _status;
  String? get deviceName => _deviceName;
  DateTime? get lastUpdate => _lastUpdate;
  String get wifiIp => _wifiIp;
  String get wifiPath => _wifiPath;
  Map<String, double> get values => _values;
  List<IotAlert> get alerts => List.unmodifiable(_alerts);
  List<ScanResult> get scanResults => List.unmodifiable(_scanResults);
  bool get scanning => _scanning;

  List<double> historyFor(String key) => _history[key] ?? const [];

  String get connectionLabel {
    switch (_connection) {
      case IotConnection.wifi:
        return 'WiFi';
      case IotConnection.bluetooth:
        return 'Bluetooth';
      case IotConnection.demo:
        return 'Demostración';
      case IotConnection.none:
        return 'Sin conexión';
    }
  }

  void configure({required String ip, required String path}) {
    _wifiIp = ip.trim().isEmpty ? '192.168.4.1' : ip.trim();
    _wifiPath = path.trim().isEmpty ? '/data' : path.trim();
    notifyListeners();
  }

  Future<String?> connectWifi(String ip, String path) async {
    await _stopAll(clearStatus: false);
    _wifiIp = ip.trim().isEmpty ? '192.168.4.1' : ip.trim();
    _wifiPath = path.trim().isEmpty ? '/data' : path.trim();
    _connecting = true;
    _status = 'Conectando al gateway WiFi…';
    notifyListeners();
    try {
      final response = await http
          .get(Uri.parse('http://$_wifiIp$_wifiPath'))
          .timeout(const Duration(seconds: 6));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('El gateway respondió ${response.statusCode}');
      }
      final decoded = jsonDecode(response.body);
      _applyPayload(decoded);
      _connection = IotConnection.wifi;
      _deviceName = 'Gateway $_wifiIp';
      _status = 'Recibiendo datos por WiFi';
      _lastUpdate = DateTime.now();
      _connecting = false;
      _pollTimer = Timer.periodic(
        const Duration(seconds: 4),
        (_) => _pollWifi(),
      );
      notifyListeners();
      return null;
    } catch (e) {
      _connecting = false;
      _connection = IotConnection.none;
      _status = 'No se pudo conectar. Verifica que el gateway esté en la red.';
      notifyListeners();
      return 'No se pudo conectar con http://$_wifiIp$_wifiPath. Revisa la IP y que el ESP32 esté encendido.';
    }
  }

  Future<void> _pollWifi() async {
    try {
      final response = await http
          .get(Uri.parse('http://$_wifiIp$_wifiPath'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        _applyPayload(jsonDecode(response.body));
        _status = 'Recibiendo datos por WiFi';
        _lastUpdate = DateTime.now();
        notifyListeners();
      }
    } catch (_) {
      _status = 'Sin respuesta del gateway. Reintentando…';
      notifyListeners();
    }
  }

  Future<String?> startScan() async {
    if (_scanning) return null;
    try {
      final adapter = await FlutterBluePlus.adapterState.first;
      if (adapter != BluetoothAdapterState.on) {
        return 'Activa el Bluetooth del teléfono para buscar sensores.';
      }
      _scanResults = [];
      _scanning = true;
      _status = 'Buscando dispositivos Bluetooth…';
      notifyListeners();
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
      _scanSub ??= FlutterBluePlus.scanResults.listen((results) {
        _scanResults = results
            .where((r) =>
                r.device.platformName.isNotEmpty ||
                r.advertisementData.advName.isNotEmpty)
            .toList();
        notifyListeners();
      });
      Timer(const Duration(seconds: 9), () {
        _scanning = false;
        FlutterBluePlus.stopScan();
        unawaited(_scanSub?.cancel());
        _scanSub = null;
        notifyListeners();
      });
      return null;
    } catch (e) {
      _scanning = false;
      _status = 'No se pudo iniciar la búsqueda Bluetooth.';
      notifyListeners();
      return 'No se pudo buscar dispositivos: $e';
    }
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    _scanning = false;
    unawaited(_scanSub?.cancel());
    _scanSub = null;
    notifyListeners();
  }

  Future<String?> connectBle(BluetoothDevice device) async {
    await _stopAll(clearStatus: false);
    await FlutterBluePlus.stopScan();
    _scanning = false;
    _connecting = true;
    _status = 'Conectando por Bluetooth…';
    notifyListeners();
    try {
      await device.connect(timeout: const Duration(seconds: 15));
      _bleDevice = device;
      final services = await device.discoverServices();
      BluetoothCharacteristic? target;
      for (final service in services) {
        for (final characteristic in service.characteristics) {
          final uuid = characteristic.uuid.toString().toLowerCase();
          if (uuid == '6e400003-b5a3-f393-e0a9-e50e24dcca9e') {
            target = characteristic;
            break;
          }
          if (target == null &&
              (characteristic.properties.notify ||
                  characteristic.properties.indicate)) {
            target = characteristic;
          }
        }
        if (target != null) break;
      }
      if (target != null) {
        await target.setNotifyValue(true);
        _bleSub = target.onValueReceived.listen((bytes) {
          _applyText(utf8.decode(bytes, allowMalformed: true));
        });
        try {
          final initial = await target.read();
          _applyText(utf8.decode(initial, allowMalformed: true));
        } catch (_) {}
      }
      _connection = IotConnection.bluetooth;
      _deviceName = device.platformName.isEmpty
          ? 'Dispositivo BLE'
          : device.platformName;
      _status = target == null
          ? 'Conectado. El dispositivo no envía notificaciones.'
          : 'Recibiendo datos por Bluetooth';
      _lastUpdate = DateTime.now();
      _connecting = false;
      notifyListeners();
      return null;
    } catch (e) {
      _connecting = false;
      _connection = IotConnection.none;
      _status = 'No se pudo conectar por Bluetooth.';
      notifyListeners();
      return 'No se pudo conectar: $e';
    }
  }

  Future<void> startDemo() async {
    await _stopAll(clearStatus: false);
    _connection = IotConnection.demo;
    _deviceName = 'Sensores de demostración';
    _status = 'Datos en vivo de demostración';
    _lastUpdate = DateTime.now();
    _saveTick = 0;
    final seed = <String, double>{
      'temperatura': 24.5,
      'humedad_aire': 62,
      'humedad_suelo': 48,
      'uv': 4,
      'gas': 520,
      'infrarrojo': 1450,
    };
    seed.forEach(_updateValue);
    _demoTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      for (final spec in sensors) {
        final current = _values[spec.key] ?? seed[spec.key] ?? spec.idealMin;
        final delta = (DateTime.now().microsecond % 100) / 100 - 0.5;
        final next = current + delta * (spec.range * 0.012);
        _updateValue(spec.key, next.clamp(spec.min, spec.max).toDouble());
      }
      _lastUpdate = DateTime.now();
      _evaluateAlerts();
      _saveTick++;
      if (_saveTick % 10 == 0) _persistReadings();
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> disconnect() async {
    await _stopAll(clearStatus: true);
    notifyListeners();
  }

  Future<void> _stopAll({required bool clearStatus}) async {
    _pollTimer?.cancel();
    _demoTimer?.cancel();
    _pollTimer = null;
    _demoTimer = null;
    await _bleSub?.cancel();
    _bleSub = null;
    try {
      if (_bleDevice != null) await _bleDevice!.disconnect();
    } catch (_) {}
    _bleDevice = null;
    _values.clear();
    _history.clear();
    _lastAlertAt.clear();
    _lastPersistAt = null;
    _connection = IotConnection.none;
    _connecting = false;
    if (clearStatus) {
      _status = 'Sin conexión';
      _deviceName = null;
    }
  }

  void _updateValue(String key, double value) {
    _values[key] = value;
    final history = _history.putIfAbsent(key, () => []);
    history.add(value);
    if (history.length > 24) history.removeAt(0);
  }

  void _applyPayload(dynamic payload) {
    if (payload is! Map) return;
    Map<String, dynamic> map = {};
    for (final entry in payload.entries) {
      map[entry.key.toString().toLowerCase()] = entry.value;
    }
    for (final nested in ['sensores', 'data', 'readings', 'datos']) {
      final value = map[nested];
      if (value is Map) {
        for (final entry in value.entries) {
          map[entry.key.toString().toLowerCase()] = entry.value;
        }
      }
    }
    for (final spec in sensors) {
      final value = _findNumber(map, _aliases[spec.key] ?? [spec.key]);
      if (value != null) _updateValue(spec.key, value);
    }
    _lastUpdate = DateTime.now();
    _evaluateAlerts();
    _maybePersistReadings();
  }

  void _maybePersistReadings() {
    final now = DateTime.now();
    final last = _lastPersistAt;
    if (last != null && now.difference(last) < const Duration(seconds: 20)) {
      return;
    }
    _lastPersistAt = now;
    unawaited(_persistReadings());
  }

  static const Map<String, List<String>> _aliases = {
    'temperatura': ['temperatura', 'temp', 'temperature', 't'],
    'humedad_aire': [
      'humedad_aire',
      'humedad aire',
      'humedad',
      'humidity',
      'hum',
      'h',
    ],
    'humedad_suelo': [
      'humedad_suelo',
      'humedad suelo',
      'humedad de suelo',
      'suelo',
      'soil',
      'soil_moisture',
    ],
    'uv': ['uv', 'indice_uv', 'ultravioleta', 'radiacion_uv'],
    'gas': ['gas', 'mq2', 'mq_2', 'co2', 'humo'],
    'infrarrojo': ['infrarrojo', 'ir', 'infrared'],
  };

  double? _findNumber(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final raw = map[key];
      if (raw is num) return raw.toDouble();
      if (raw is String) {
        final parsed = double.tryParse(
          raw.replaceAll(',', '.').replaceAll(RegExp(r'[^0-9.\-]'), ''),
        );
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static final RegExp _pairPattern = RegExp(
    r'([^\n:=>]{1,40}?)\s*[:=]\s*(-?\d+(?:[.,]\d+)?)',
  );

  static String _canonKey(String raw) => raw
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  String? _matchSensorKey(String canonKey) {
    for (final spec in sensors) {
      if (_canonKey(spec.key) == canonKey) return spec.key;
      for (final alias in _aliases[spec.key] ?? const <String>[]) {
        if (_canonKey(alias) == canonKey) return spec.key;
      }
    }
    String? best;
    var bestLength = 0;
    for (final spec in sensors) {
      final aliases = <String>[
        _canonKey(spec.key),
        ...(_aliases[spec.key] ?? const <String>[]).map(_canonKey),
      ];
      for (final alias in aliases) {
        if (alias.length >= 3 &&
            canonKey.contains(alias) &&
            alias.length > bestLength) {
          best = spec.key;
          bestLength = alias.length;
        }
      }
    }
    return best;
  }

  void _applyText(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    try {
      _applyPayload(jsonDecode(trimmed));
      notifyListeners();
      return;
    } catch (_) {}
    final candidates = <String, List<({double value, bool percent})>>{};
    for (final match in _pairPattern.allMatches(trimmed)) {
      final key = _canonKey(match.group(1) ?? '');
      if (key.isEmpty) continue;
      final sensorKey = _matchSensorKey(key);
      if (sensorKey == null) continue;
      final value =
          double.tryParse((match.group(2) ?? '').replaceAll(',', '.'));
      if (value == null) continue;
      final rest = trimmed.substring(match.end);
      final eol = rest.indexOf('\n');
      final segment = eol == -1 ? rest : rest.substring(0, eol);
      final percent = RegExp(r'^\s*%').hasMatch(segment);
      candidates
          .putIfAbsent(sensorKey, () => [])
          .add((value: value, percent: percent));
    }
    if (candidates.isEmpty) return;
    for (final entry in candidates.entries) {
      final list = entry.value;
      final chosen =
          list.lastWhere((c) => c.percent, orElse: () => list.last);
      _updateValue(entry.key, chosen.value);
    }
    _lastUpdate = DateTime.now();
    _evaluateAlerts();
    _maybePersistReadings();
    notifyListeners();
  }

  void _evaluateAlerts() {
    for (final spec in sensors) {
      final value = _values[spec.key];
      if (value == null || spec.isHealthy(value)) continue;
      final last = _lastAlertAt[spec.key];
      if (last != null &&
          DateTime.now().difference(last) < const Duration(minutes: 2)) {
        continue;
      }
      _lastAlertAt[spec.key] = DateTime.now();
      final high = value > spec.idealMax;
      _addAlert(
        sensor: spec.label,
        message: high
            ? '${spec.label} por encima de lo ideal (${value.toStringAsFixed(1)} ${spec.unit}).'
            : '${spec.label} por debajo de lo ideal (${value.toStringAsFixed(1)} ${spec.unit}).',
        level: high && spec.key == 'gas' ? 'Alta' : 'Media',
      );
    }
  }

  Future<void> _addAlert({
    required String sensor,
    required String message,
    required String level,
  }) async {
    final now = AppUtils.nowIso();
    final id = await DatabaseHelper.instance.insert('sensor_alertas', {
      'sensor': sensor,
      'mensaje': message,
      'nivel': level,
      'leida': 0,
      'created_at': now,
    });
    _alerts.insert(
      0,
      IotAlert(
        id: id,
        sensor: sensor,
        message: message,
        level: level,
        createdAt: DateTime.now(),
        leida: false,
      ),
    );
    if (_alerts.length > 30) _alerts.removeLast();
    notifyListeners();
  }

  Future<void> loadAlerts() async {
    final rows = await DatabaseHelper.instance.query(
      'sensor_alertas',
      orderBy: 'created_at DESC',
      limit: 25,
    );
    _alerts
      ..clear()
      ..addAll(rows.map(IotAlert.fromMap));
    notifyListeners();
  }

  Future<void> markAlertsRead() async {
    await DatabaseHelper.instance.rawUpdate(
      'UPDATE sensor_alertas SET leida = 1 WHERE leida = 0',
    );
    await loadAlerts();
  }

  Future<void> _persistReadings() async {
    final now = AppUtils.nowIso();
    for (final spec in sensors) {
      final value = _values[spec.key];
      if (value == null) continue;
      await DatabaseHelper.instance.insert('sensor_lecturas', {
        'sensor': spec.label,
        'valor': value,
        'unidad': spec.unit,
        'estado': spec.isHealthy(value) ? 'Normal' : 'Alerta',
        'created_at': now,
      });
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _demoTimer?.cancel();
    _scanSub?.cancel();
    _bleSub?.cancel();
    try {
      _bleDevice?.disconnect();
    } catch (_) {}
    super.dispose();
  }
}
