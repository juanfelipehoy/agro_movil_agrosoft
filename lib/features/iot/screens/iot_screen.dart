import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/data/module_catalog.dart';
import '../../../core/services/iot_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../../modules/screens/module_detail_screen.dart';

class IotScreen extends StatelessWidget {
  const IotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final iot = context.watch<IotService>();
    final appState = context.watch<AppState>();
    final dark = AppTheme.isDark(context);
    final accent = dark ? AppTheme.mint : AppTheme.primary;
    final iotModule = ModuleCatalog.byKey('iot')!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('IoT en tiempo real'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: (iot.isConnected ? accent : Colors.grey)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: iot.isConnected ? accent : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      iot.connectionLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: iot.isConnected ? accent : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
            children: [
              GlassCard(
                padding: const EdgeInsets.all(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    (iot.isConnected ? accent : Colors.grey).withValues(alpha: dark ? 0.18 : 0.1),
                    Colors.transparent,
                  ],
                ),
                borderColor: (iot.isConnected ? accent : Colors.grey).withValues(alpha: 0.22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: (iot.isConnected ? accent : Colors.grey).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            iot.connection == IotConnection.bluetooth
                                ? Icons.bluetooth_rounded
                                : iot.connection == IotConnection.wifi
                                    ? Icons.wifi_rounded
                                    : iot.connection == IotConnection.demo
                                        ? Icons.play_circle_outline_rounded
                                        : Icons.sensors_off_rounded,
                            color: iot.isConnected ? accent : Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                iot.status,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                iot.isConnected
                                    ? '${iot.deviceName ?? ''} · ${_relative(iot.lastUpdate)}'
                                    : 'Gateway ${appState.iotIp}${appState.iotPath}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (iot.connecting)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MiniAction(
                          icon: Icons.wifi_rounded,
                          label: 'WiFi',
                          color: const Color(0xFF38BDF8),
                          onTap: () => _openWifiDialog(context, iot, appState),
                        ),
                        _MiniAction(
                          icon: Icons.bluetooth_rounded,
                          label: 'Bluetooth',
                          color: const Color(0xFF818CF8),
                          onTap: () => _openBluetoothSheet(context, iot),
                        ),
                        _MiniAction(
                          icon: Icons.play_circle_outline_rounded,
                          label: 'Demo',
                          color: AppTheme.lime,
                          onTap: () async {
                            await iot.startDemo();
                            if (context.mounted) {
                              _snack(context, 'Modo demostración activado');
                            }
                          },
                        ),
                        if (iot.isConnected)
                          _MiniAction(
                            icon: Icons.power_settings_new_rounded,
                            label: 'Desconectar',
                            color: AppTheme.danger,
                            onTap: () => iot.disconnect(),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Sensores',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    iot.isConnected ? 'En vivo' : 'Sin conexión',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: iot.isConnected ? accent : Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: IotService.sensors.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.96,
                ),
                itemBuilder: (context, index) {
                  final spec = IotService.sensors[index];
                  return _SensorCard(
                    spec: spec,
                    value: iot.values[spec.key],
                    history: iot.historyFor(spec.key),
                  );
                },
              ),
              const SizedBox(height: 20),
              SectionHeader(
                title: 'Alertas recientes',
                actionLabel: iot.alerts.any((a) => !a.leida) ? 'Marcar leídas' : null,
                onAction: () => iot.markAlertsRead(),
              ),
              if (iot.alerts.isEmpty)
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline_rounded, color: accent, size: 20),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Todo en orden. Aún no hay alertas de sensores.',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...iot.alerts.take(5).map(
                      (alert) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GlassCard(
                          padding: const EdgeInsets.all(13),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _levelColor(alert.level),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      alert.message,
                                      style: const TextStyle(fontSize: 12.5, height: 1.35),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${alert.sensor} · ${DateFormat('HH:mm').format(alert.createdAt)}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _levelColor(alert.level).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  alert.level,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: _levelColor(alert.level),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Gestionar sensores y configuración',
                icon: Icons.tune_rounded,
                outline: true,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ModuleDetailScreen(module: iotModule),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Color _levelColor(String level) {
    switch (level.toLowerCase()) {
      case 'crítica':
        return AppTheme.danger;
      case 'alta':
        return const Color(0xFFF97316);
      case 'media':
        return AppTheme.warning;
      default:
        return const Color(0xFF38BDF8);
    }
  }

  static String _relative(DateTime? date) {
    if (date == null) return 'sin datos';
    final diff = DateTime.now().difference(date);
    if (diff.inSeconds < 10) return 'ahora';
    if (diff.inSeconds < 60) return 'hace ${diff.inSeconds} s';
    if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
    return 'hace ${diff.inHours} h';
  }

  static void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  static Future<void> _openWifiDialog(
    BuildContext context,
    IotService iot,
    AppState appState,
  ) async {
    final ipCtrl = TextEditingController(text: appState.iotIp);
    final pathCtrl = TextEditingController(text: appState.iotPath);
    final connect = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Conectar por WiFi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ipCtrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'IP del gateway',
                hintText: '192.168.4.1',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pathCtrl,
              decoration: const InputDecoration(
                labelText: 'Ruta',
                hintText: '/data',
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'El gateway debe responder un JSON con los valores de los sensores.',
              style: TextStyle(fontSize: 11.5, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Conectar'),
          ),
        ],
      ),
    );
    if (connect == true) {
      await appState.setIotConfig(ipCtrl.text, pathCtrl.text);
      iot.configure(ip: ipCtrl.text, path: pathCtrl.text);
      final error = await iot.connectWifi(ipCtrl.text, pathCtrl.text);
      if (context.mounted) {
        _snack(context, error ?? 'Conectado por WiFi');
      }
    }
    ipCtrl.dispose();
    pathCtrl.dispose();
  }

  static Future<void> _openBluetoothSheet(
    BuildContext context,
    IotService iot,
  ) async {
    final pageContext = context;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.62,
            child: Consumer<IotService>(
              builder: (context, service, _) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Conectar por Bluetooth',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Activa el Bluetooth y busca tu ESP32 o Arduino BLE.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              label: service.scanning ? 'Buscando…' : 'Buscar dispositivos',
                              icon: Icons.bluetooth_searching_rounded,
                              loading: service.scanning,
                              onPressed: service.scanning
                                  ? null
                                  : () async {
                                      final error = await service.startScan();
                                      if (error != null && pageContext.mounted) {
                                        _snack(pageContext, error);
                                      }
                                    },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: service.scanResults.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.bluetooth_disabled_rounded,
                                      size: 38,
                                      color: Theme.of(context).textTheme.bodySmall?.color,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      service.scanning
                                          ? 'Buscando dispositivos…'
                                          : 'Aún no hay dispositivos. Pulsa Buscar.',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                itemCount: service.scanResults.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 6),
                                itemBuilder: (context, index) {
                                  final result = service.scanResults[index];
                                  final name = result.device.platformName.isNotEmpty
                                      ? result.device.platformName
                                      : result.advertisementData.advName.isNotEmpty
                                          ? result.advertisementData.advName
                                          : 'Dispositivo BLE';
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).inputDecorationTheme.fillColor,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: ListTile(
                                      leading: const Icon(Icons.bluetooth_rounded),
                                      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      subtitle: Text(
                                        '${result.device.remoteId} · RSSI ${result.rssi}',
                                        style: const TextStyle(fontSize: 10.5),
                                      ),
                                      trailing: TextButton(
                                        onPressed: () async {
                                          final error = await service.connectBle(result.device);
                                          if (sheetContext.mounted) {
                                            Navigator.pop(sheetContext);
                                          }
                                          if (pageContext.mounted) {
                                            _snack(pageContext, error ?? 'Conectado por Bluetooth');
                                          }
                                        },
                                        child: const Text('Conectar'),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _MiniAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MiniAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.24)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  final SensorSpec spec;
  final double? value;
  final List<double> history;

  const _SensorCard({
    required this.spec,
    required this.value,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final healthy = spec.isHealthy(value);
    final statusColor = value == null
        ? Colors.grey
        : healthy
            ? (dark ? AppTheme.mint : AppTheme.primary)
            : AppTheme.warning;

    return GlassCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(spec.icon, size: 17, color: statusColor),
              ),
              const Spacer(),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            spec.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value == null ? '--' : _format(value!),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.1),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  spec.unit,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            height: 26,
            width: double.infinity,
            child: CustomPaint(
              painter: _SparklinePainter(
                values: history,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _format(double value) {
    if (spec.key == 'uv' || spec.key == 'infrarrojo') {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(1);
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> values;
  final Color color;

  _SparklinePainter({required this.values, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    if (values.length < 2) {
      final y = size.height / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint..color = color.withValues(alpha: 0.18));
      return;
    }
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
    final range = (max - min).abs() < 0.001 ? 1.0 : (max - min);
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * (i / (values.length - 1));
      final y = size.height - ((values[i] - min) / range) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.color != color || !listEquals(oldDelegate.values, values);
}
