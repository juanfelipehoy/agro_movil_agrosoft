class ItemInventario {
  final int? id;
  final String nombre;
  final String categoria;
  final double cantidad;
  final String? unidad;
  final double? precioUnitario;
  final double? stockMinimo;
  final String? proveedor;
  final String? fechaVencimiento;
  final String? notas;
  final String? foto;
  final String createdAt;
  final String updatedAt;

  const ItemInventario({
    this.id,
    required this.nombre,
    required this.categoria,
    required this.cantidad,
    this.unidad,
    this.precioUnitario,
    this.stockMinimo,
    this.proveedor,
    this.fechaVencimiento,
    this.notas,
    this.foto,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ItemInventario.fromMap(Map<String, dynamic> m) => ItemInventario(
        id: m['id'] as int?,
        nombre: m['nombre'] as String,
        categoria: m['categoria'] as String,
        cantidad: (m['cantidad'] as num).toDouble(),
        unidad: m['unidad'] as String?,
        precioUnitario: (m['precio_unitario'] as num?)?.toDouble(),
        stockMinimo: (m['stock_minimo'] as num?)?.toDouble(),
        proveedor: m['proveedor'] as String?,
        fechaVencimiento: m['fecha_vencimiento'] as String?,
        notas: m['notas'] as String?,
        foto: m['foto'] as String?,
        createdAt: m['created_at'] as String,
        updatedAt: m['updated_at'] as String,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'nombre': nombre,
        'categoria': categoria,
        'cantidad': cantidad,
        'unidad': unidad,
        'precio_unitario': precioUnitario,
        'stock_minimo': stockMinimo,
        'proveedor': proveedor,
        'fecha_vencimiento': fechaVencimiento,
        'notas': notas,
        'foto': foto,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  ItemInventario copyWith({double? cantidad, String? updatedAt}) => ItemInventario(
        id: id,
        nombre: nombre,
        categoria: categoria,
        cantidad: cantidad ?? this.cantidad,
        unidad: unidad,
        precioUnitario: precioUnitario,
        stockMinimo: stockMinimo,
        proveedor: proveedor,
        fechaVencimiento: fechaVencimiento,
        notas: notas,
        foto: foto,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  bool get stockBajo => stockMinimo != null && cantidad <= stockMinimo!;

  double get valorTotal => (precioUnitario ?? 0) * cantidad;

  static const categorias = [
    'Semillas', 'Fertilizantes', 'Pesticidas', 'Herbicidas',
    'Herramientas', 'Maquinaria', 'Equipos de riego', 'Empaques', 'Otro'
  ];
}
