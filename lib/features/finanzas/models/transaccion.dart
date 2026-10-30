class Transaccion {
  final int? id;
  final String tipo; // 'ingreso' | 'gasto'
  final String categoria;
  final double monto;
  final String? descripcion;
  final String fecha;
  final int? parcelaId;
  final String createdAt;

  const Transaccion({
    this.id,
    required this.tipo,
    required this.categoria,
    required this.monto,
    this.descripcion,
    required this.fecha,
    this.parcelaId,
    required this.createdAt,
  });

  factory Transaccion.fromMap(Map<String, dynamic> m) => Transaccion(
        id: m['id'] as int?,
        tipo: m['tipo'] as String,
        categoria: m['categoria'] as String,
        monto: (m['monto'] as num).toDouble(),
        descripcion: m['descripcion'] as String?,
        fecha: m['fecha'] as String,
        parcelaId: m['parcela_id'] as int?,
        createdAt: m['created_at'] as String,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'tipo': tipo,
        'categoria': categoria,
        'monto': monto,
        'descripcion': descripcion,
        'fecha': fecha,
        'parcela_id': parcelaId,
        'created_at': createdAt,
      };

  bool get esIngreso => tipo == 'ingreso';

  static const categoriasIngreso = [
    'Venta de cosecha', 'Venta de animales', 'Subsidio', 'Otro ingreso'
  ];

  static const categoriasGasto = [
    'Semillas', 'Fertilizantes', 'Pesticidas', 'Mano de obra',
    'Maquinaria', 'Combustible', 'Transporte', 'Herramientas',
    'Agua / Riego', 'Otro gasto'
  ];
}
