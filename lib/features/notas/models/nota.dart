class Nota {
  final int? id;
  final String titulo;
  final String? contenido;
  final String categoria;
  final int color;
  final String? recordatorio;
  final String createdAt;
  final String updatedAt;

  const Nota({
    this.id,
    required this.titulo,
    this.contenido,
    this.categoria = 'general',
    this.color = 0xFFFFFFFF,
    this.recordatorio,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Nota.fromMap(Map<String, dynamic> m) => Nota(
        id: m['id'] as int?,
        titulo: m['titulo'] as String,
        contenido: m['contenido'] as String?,
        categoria: m['categoria'] as String? ?? 'general',
        color: m['color'] as int? ?? 0xFFFFFFFF,
        recordatorio: m['recordatorio'] as String?,
        createdAt: m['created_at'] as String,
        updatedAt: m['updated_at'] as String,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'titulo': titulo,
        'contenido': contenido,
        'categoria': categoria,
        'color': color,
        'recordatorio': recordatorio,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  static const List<int> coloresDisponibles = [
    0xFFFFFFFF, // Blanco
    0xFFFEF9C3, // Amarillo pastel
    0xFFDCFCE7, // Verde pastel
    0xFFDBEAFE, // Azul pastel
    0xFFFCE7F3, // Rosa pastel
    0xFFEDE9FE, // Lavanda
    0xFFFFEDD5, // Naranja pastel
  ];

  static const categorias = ['general', 'urgente', 'idea', 'recordatorio', 'compras'];
}
