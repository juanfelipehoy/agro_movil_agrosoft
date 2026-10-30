class Parcela {
  final int? id;
  final String nombre;
  final double? area;
  final String unidadArea;
  final String? cultivo;
  final String? variedad;
  final String? fechaSiembra;
  final String? fechaCosechaEstimada;
  final String estado;
  final String? notas;
  final String createdAt;
  final String updatedAt;

  const Parcela({
    this.id,
    required this.nombre,
    this.area,
    this.unidadArea = 'hectáreas',
    this.cultivo,
    this.variedad,
    this.fechaSiembra,
    this.fechaCosechaEstimada,
    this.estado = 'activo',
    this.notas,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Parcela.fromMap(Map<String, dynamic> map) => Parcela(
        id: map['id'] as int?,
        nombre: map['nombre'] as String,
        area: (map['area'] as num?)?.toDouble(),
        unidadArea: map['unidad_area'] as String? ?? 'hectáreas',
        cultivo: map['cultivo'] as String?,
        variedad: map['variedad'] as String?,
        fechaSiembra: map['fecha_siembra'] as String?,
        fechaCosechaEstimada: map['fecha_cosecha_estimada'] as String?,
        estado: map['estado'] as String? ?? 'activo',
        notas: map['notas'] as String?,
        createdAt: map['created_at'] as String,
        updatedAt: map['updated_at'] as String,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'nombre': nombre,
        'area': area,
        'unidad_area': unidadArea,
        'cultivo': cultivo,
        'variedad': variedad,
        'fecha_siembra': fechaSiembra,
        'fecha_cosecha_estimada': fechaCosechaEstimada,
        'estado': estado,
        'notas': notas,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  Parcela copyWith({
    int? id,
    String? nombre,
    double? area,
    String? unidadArea,
    String? cultivo,
    String? variedad,
    String? fechaSiembra,
    String? fechaCosechaEstimada,
    String? estado,
    String? notas,
    String? updatedAt,
  }) =>
      Parcela(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        area: area ?? this.area,
        unidadArea: unidadArea ?? this.unidadArea,
        cultivo: cultivo ?? this.cultivo,
        variedad: variedad ?? this.variedad,
        fechaSiembra: fechaSiembra ?? this.fechaSiembra,
        fechaCosechaEstimada: fechaCosechaEstimada ?? this.fechaCosechaEstimada,
        estado: estado ?? this.estado,
        notas: notas ?? this.notas,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  static const List<String> cultivosComunes = [
    'Maíz', 'Papa', 'Tomate', 'Cebolla', 'Café', 'Caña de azúcar',
    'Arroz', 'Frijol', 'Yuca', 'Plátano', 'Aguacate', 'Mora',
    'Fresas', 'Lechuga', 'Zanahoria', 'Remolacha', 'Otro'
  ];

  static const List<String> estados = ['activo', 'cosechado', 'en_barbecho', 'abandonado'];

  String get estadoLabel {
    switch (estado) {
      case 'activo': return 'Activo';
      case 'cosechado': return 'Cosechado';
      case 'en_barbecho': return 'En barbecho';
      case 'abandonado': return 'Abandonado';
      default: return estado;
    }
  }
}
