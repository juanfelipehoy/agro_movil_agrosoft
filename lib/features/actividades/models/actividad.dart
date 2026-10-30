class Actividad {
  final int? id;
  final int? parcelaId;
  final String tipo;
  final String? descripcion;
  final String fecha;
  final String? hora;
  final bool completada;
  final String? productosUsados;
  final double? costo;
  final String createdAt;

  const Actividad({
    this.id,
    this.parcelaId,
    required this.tipo,
    this.descripcion,
    required this.fecha,
    this.hora,
    this.completada = false,
    this.productosUsados,
    this.costo,
    required this.createdAt,
  });

  factory Actividad.fromMap(Map<String, dynamic> m) => Actividad(
        id: m['id'] as int?,
        parcelaId: m['parcela_id'] as int?,
        tipo: m['tipo'] as String,
        descripcion: m['descripcion'] as String?,
        fecha: m['fecha'] as String,
        hora: m['hora'] as String?,
        completada: (m['completada'] as int? ?? 0) == 1,
        productosUsados: m['productos_usados'] as String?,
        costo: (m['costo'] as num?)?.toDouble(),
        createdAt: m['created_at'] as String,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'parcela_id': parcelaId,
        'tipo': tipo,
        'descripcion': descripcion,
        'fecha': fecha,
        'hora': hora,
        'completada': completada ? 1 : 0,
        'productos_usados': productosUsados,
        'costo': costo,
        'created_at': createdAt,
      };

  Actividad copyWith({bool? completada}) => Actividad(
        id: id,
        parcelaId: parcelaId,
        tipo: tipo,
        descripcion: descripcion,
        fecha: fecha,
        hora: hora,
        completada: completada ?? this.completada,
        productosUsados: productosUsados,
        costo: costo,
        createdAt: createdAt,
      );

  static const tiposActividad = [
    'Riego', 'Fumigación', 'Fertilización', 'Siembra', 'Cosecha',
    'Poda', 'Deshierba', 'Control de plagas', 'Preparación de suelo',
    'Inspección', 'Otro'
  ];

  IconData get icono {
    switch (tipo) {
      case 'Riego': return 0xe3aa; // water_drop
      case 'Fumigación': return 0xf0568; // pest_control
      case 'Fertilización': return 0xe3b6; // science
      case 'Siembra': return 0xe3ab; // grass
      case 'Cosecha': return 0xe24c; // agriculture
      default: return 0xe021; // checklist
    }
  }
}
