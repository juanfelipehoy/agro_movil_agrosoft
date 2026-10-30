import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'core/database/database_helper.dart';
import 'features/cultivos/providers/cultivos_provider.dart';
import 'features/finanzas/providers/finanzas_provider.dart';
import 'features/actividades/providers/actividades_provider.dart';
import 'features/inventario/providers/inventario_provider.dart';
import 'features/notas/providers/notas_provider.dart';
import 'features/galeria/providers/galeria_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Orientación portrait únicamente para mejor UX
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Inicializar base de datos
  await DatabaseHelper.instance.database;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CultivosProvider()),
        ChangeNotifierProvider(create: (_) => FinanzasProvider()),
        ChangeNotifierProvider(create: (_) => ActividadesProvider()),
        ChangeNotifierProvider(create: (_) => InventarioProvider()),
        ChangeNotifierProvider(create: (_) => NotasProvider()),
        ChangeNotifierProvider(create: (_) => GaleriaProvider()),
      ],
      child: const AgroMovilApp(),
    ),
  );
}
