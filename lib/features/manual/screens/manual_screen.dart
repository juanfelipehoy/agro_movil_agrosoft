import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ManualScreen extends StatelessWidget {
  const ManualScreen({super.key});

  static const List<_ManualSeccion> _secciones = [
    _ManualSeccion(
      titulo: '🌿 ¿Qué es AgroMóvil?',
      icono: Icons.info_outline,
      contenido: '''
AgroMóvil es tu asistente agrícola digital. Está diseñada para que cualquier persona, sin importar su edad, pueda llevar el control de su campo de forma sencilla y rápida.

✅ Funciona SIN internet
✅ Guarda toda tu información de forma segura
✅ Fácil de usar con botones grandes y claros
✅ Gratis y sin publicidad
''',
    ),
    _ManualSeccion(
      titulo: '🌱 Cultivos — Mis Parcelas',
      icono: Icons.grass,
      contenido: '''
En la sección CULTIVOS puedes:

📌 Registrar tus parcelas o lotes de tierra
📌 Anotar qué cultivo tienes en cada una
📌 Guardar la fecha de siembra y cosecha estimada
📌 Ver el estado actual (activo, cosechado, etc.)

¿CÓMO AGREGAR UNA PARCELA?
1️⃣ Toca el botón verde ➕ en la esquina inferior
2️⃣ Escribe el nombre de tu parcela (ej: "Lote 1 - Maíz")
3️⃣ Selecciona el tipo de cultivo
4️⃣ Agrega el área y las fechas importantes
5️⃣ Toca "Registrar parcela"

¡Listo! Tu parcela quedará guardada.
''',
    ),
    _ManualSeccion(
      titulo: '💰 Finanzas — Gastos e Ingresos',
      icono: Icons.account_balance_wallet_outlined,
      contenido: '''
Aquí llevas la cuenta de todo el dinero de tu campo:

💚 INGRESOS: dinero que entra (venta de cosecha, etc.)
🔴 GASTOS: dinero que sale (semillas, fertilizantes, etc.)

¿CÓMO REGISTRAR UN MOVIMIENTO?
1️⃣ Toca el botón ➕
2️⃣ Elige si es GASTO o INGRESO
3️⃣ Escribe el monto
4️⃣ Selecciona la categoría
5️⃣ Toca "Registrar"

📊 En la parte de arriba verás tu BALANCE total.
Si es verde 📈 = tienes más ingresos que gastos ✅
Si es rojo 📉 = tus gastos superan los ingresos ⚠️

🗑️ Para eliminar: desliza el movimiento hacia la izquierda
''',
    ),
    _ManualSeccion(
      titulo: '📅 Actividades — Diario de Campo',
      icono: Icons.event_note_outlined,
      contenido: '''
Registra todo lo que haces en tu campo:
riego, fumigación, fertilización, siembra, cosecha y más.

¿CÓMO REGISTRAR UNA ACTIVIDAD?
1️⃣ Toca el botón ➕
2️⃣ Elige el tipo de actividad
3️⃣ Agrega una descripción (opcional)
4️⃣ Indica el costo si aplica
5️⃣ Toca "Registrar actividad"

✅ Para marcar como COMPLETADA:
   Toca el círculo al lado de la actividad

🗑️ Para eliminar: desliza hacia la izquierda
''',
    ),
    _ManualSeccion(
      titulo: '📦 Inventario — Mis Materiales',
      icono: Icons.inventory_2_outlined,
      contenido: '''
Controla todo lo que tienes en tu finca:
semillas, fertilizantes, herramientas, pesticidas y más.

ALERTA DE STOCK BAJO ⚠️
Si un ítem llega al mínimo que definiste, 
la app te avisa automáticamente con una alerta naranja.

¿CÓMO AGREGAR UN ÍTEM?
1️⃣ Toca el botón ➕
2️⃣ Escribe el nombre del producto
3️⃣ Selecciona la categoría
4️⃣ Ingresa la cantidad y unidad (kg, litros, unidades...)
5️⃣ Opcionalmente: precio y stock mínimo de alerta
6️⃣ Toca "Agregar al inventario"

🔍 Usa los filtros de arriba para ver por categoría
''',
    ),
    _ManualSeccion(
      titulo: '🧮 Calculadora Agrícola',
      icono: Icons.calculate_outlined,
      contenido: '''
Tres calculadoras útiles para tu campo:

🌱 SEMILLAS
Calcula cuántos kg de semilla necesitas según:
- El área de tu parcela
- La distancia entre surcos y plantas
- El peso de cada semilla

🧪 FERTILIZANTE
Calcula cuánto fertilizante necesitas según:
- El área de tu parcela
- La dosis recomendada por hectárea

📊 RENDIMIENTO
Calcula el rendimiento de tu cosecha:
- Producción por hectárea (kg/ha)
- Ganancia estimada si ingresas el precio de venta

Ingresa los datos y toca CALCULAR 🎯
''',
    ),
    _ManualSeccion(
      titulo: '📝 Notas — Apuntes Rápidos',
      icono: Icons.sticky_note_2_outlined,
      contenido: '''
Guarda apuntes, recordatorios e ideas importantes.

¿CÓMO CREAR UNA NOTA?
1️⃣ Toca el botón ➕
2️⃣ Escribe el título de tu nota
3️⃣ Escribe el contenido
4️⃣ Elige un color de fondo (toca los círculos de colores)
5️⃣ Toca "Guardar"

🎨 Puedes usar colores diferentes para organizar:
   Amarillo = urgente | Verde = tareas | Azul = ideas

✏️ Para editar: toca la nota
🗑️ Para eliminar: toca los 3 puntitos en la nota
''',
    ),
    _ManualSeccion(
      titulo: '📷 Galería — Fotos del Campo',
      icono: Icons.photo_library_outlined,
      contenido: '''
Guarda fotos de tus cultivos, plagas, cosechas y más.

¿CÓMO AGREGAR FOTOS?
📷 Botón grande = Tomar foto con la cámara
🖼️ Botón pequeño = Seleccionar desde tu galería

👆 Toca cualquier foto para verla grande
   Puedes hacer zoom con dos dedos

🗑️ Para eliminar una foto:
   Ábrela y toca el ícono de basura arriba

💡 TIP: Toma fotos del estado de tus cultivos
   cada semana para hacer un seguimiento visual.
''',
    ),
    _ManualSeccion(
      titulo: '❓ Preguntas frecuentes',
      icono: Icons.help_outline,
      contenido: '''
¿Necesito internet para usar la app?
✅ NO. Funciona completamente sin internet.

¿Mis datos se borran si desinstalo la app?
⚠️ SÍ. Los datos se guardan en tu teléfono.
   Haz respaldos tomando capturas de pantalla.

¿Puedo usarla en mi tableta?
✅ SÍ. Funciona en cualquier dispositivo Android.

¿La app consume mucha batería?
✅ NO. Está optimizada para consumir muy poca batería.

¿Cuántas parcelas puedo registrar?
✅ Las que necesites, sin límite.

¿Puedo compartir una foto desde la galería?
❌ Por ahora no, pero puedes usar la función 
   de compartir nativa de Android.

¿La app tiene costo?
✅ Es completamente GRATIS.
''',
    ),
    _ManualSeccion(
      titulo: '💡 Consejos para empezar',
      icono: Icons.lightbulb_outline,
      contenido: '''
PASO 1️⃣ — Registra tus parcelas
Empieza en la sección "Cultivos" y agrega
todas tus parcelas con el cultivo que tienes.

PASO 2️⃣ — Lleva tus gastos al día
Cada vez que compres algo para tu campo,
regístralo en "Finanzas" como gasto.

PASO 3️⃣ — Anota tus actividades
Cada riego, fumigación o cosecha, anótalo
en "Actividades" para tener un historial.

PASO 4️⃣ — Controla tu inventario
Agrega tus semillas, fertilizantes y herramientas
para saber siempre qué tienes disponible.

PASO 5️⃣ — Toma fotos regularmente 📷
Las fotos te ayudan a ver el progreso de tus cultivos
y detectar problemas a tiempo.

¡Mucho éxito en tu campo! 🌾
''',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Manual de Usuario'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Cabecera
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryGreen, AppTheme.lightGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.menu_book, color: Colors.white, size: 40),
                const SizedBox(height: 12),
                const Text(
                  'Guía de AgroMóvil',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Todo lo que necesitas saber para usar la app',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '📖 ${10} secciones disponibles',
                    style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ..._secciones.map((s) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ManualCard(seccion: s),
          )),
          const SizedBox(height: 20),
          // Footer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.08),
              border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.2)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.favorite, color: AppTheme.primaryGreen, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'AgroMóvil v1.0 — Hecho con ❤️ para los agricultores',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMedium),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _ManualSeccion {
  final String titulo;
  final IconData icono;
  final String contenido;
  const _ManualSeccion({required this.titulo, required this.icono, required this.contenido});
}

class _ManualCard extends StatefulWidget {
  final _ManualSeccion seccion;
  const _ManualCard({super.key, required this.seccion});

  @override
  State<_ManualCard> createState() => _ManualCardState();
}

class _ManualCardState extends State<_ManualCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: _expanded ? AppTheme.primaryGreen.withOpacity(0.4) : AppTheme.cardBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(widget.seccion.icono, color: AppTheme.primaryGreen, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(widget.seccion.titulo,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: const Icon(Icons.keyboard_arrow_down, color: AppTheme.textLight),
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    widget.seccion.contenido.trim(),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.7,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
