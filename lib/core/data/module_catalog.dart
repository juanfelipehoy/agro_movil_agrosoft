import 'package:flutter/material.dart';

enum FieldType { text, number, multiline, date, select, photo, email, phone }

class FieldSpec {
  final String key;
  final String label;
  final FieldType type;
  final bool required;
  final List<String> options;
  final String? hint;

  const FieldSpec(
    this.key,
    this.label,
    this.type, {
    this.required = false,
    this.options = const [],
    this.hint,
  });
}

class SubmoduleSpec {
  final String key;
  final String label;
  final String description;
  final IconData icon;
  final List<FieldSpec> fields;
  final String? titleKey;
  final bool photoEnabled;

  const SubmoduleSpec(
    this.key,
    this.label,
    this.description,
    this.icon,
    this.fields, {
    this.titleKey,
    this.photoEnabled = false,
  });

  String get resolvedTitleKey =>
      titleKey ?? (fields.isEmpty ? 'nombre' : fields.first.key);
}

class ModuleSpec {
  final String key;
  final String label;
  final String description;
  final IconData icon;
  final Color color;
  final List<SubmoduleSpec> submodules;
  final bool custom;

  const ModuleSpec(
    this.key,
    this.label,
    this.description,
    this.icon,
    this.color,
    this.submodules, {
    this.custom = false,
  });
}

class ModuleCatalog {
  ModuleCatalog._();

  static const _estado = FieldSpec(
    'estado',
    'Estado',
    FieldType.select,
    options: ['Activo', 'Inactivo'],
  );
  static const _fecha = FieldSpec('fecha', 'Fecha', FieldType.date);

  static const List<ModuleSpec> modules = [
    ModuleSpec(
      'auth',
      'Auth y Usuarios',
      'Cuentas, roles y permisos del sistema.',
      Icons.shield_outlined,
      Color(0xFF2DD4BF),
      [
        SubmoduleSpec(
          'usuarios',
          'Usuarios',
          'Personas que usan la aplicación y su rol.',
          Icons.person_outline,
          [
            FieldSpec('nombre', 'Nombre completo', FieldType.text, required: true),
            FieldSpec('email', 'Correo electrónico', FieldType.email, required: true),
            FieldSpec('rol', 'Rol', FieldType.select, options: ['Administrador', 'Técnico', 'Operador', 'Invitado']),
            FieldSpec('telefono', 'Teléfono', FieldType.phone),
            _estado,
          ],
        ),
        SubmoduleSpec(
          'roles',
          'Roles',
          'Grupos de acceso con distinto nivel de responsabilidad.',
          Icons.badge_outlined,
          [
            FieldSpec('nombre', 'Nombre del rol', FieldType.text, required: true),
            FieldSpec('nivel', 'Nivel de acceso', FieldType.select, options: ['Administrador', 'Técnico', 'Operador', 'Consulta']),
            FieldSpec('descripcion_rol', 'Alcance del rol', FieldType.multiline),
          ],
        ),
        SubmoduleSpec(
          'permisos',
          'Permisos',
          'Acciones permitidas dentro de AgroMóvil.',
          Icons.key_outlined,
          [
            FieldSpec('nombre', 'Nombre del permiso', FieldType.text, required: true),
            FieldSpec('codigo', 'Código', FieldType.text, required: true, hint: 'ej. cultivos.crear'),
            FieldSpec('modulo', 'Módulo', FieldType.text),
          ],
        ),
        SubmoduleSpec(
          'rol_permisos',
          'Rol - Permisos',
          'Relaciona cada rol con sus permisos.',
          Icons.link_outlined,
          [
            FieldSpec('rol', 'Rol', FieldType.text, required: true),
            FieldSpec('permiso', 'Permiso', FieldType.text, required: true),
            _estado,
          ],
        ),
        SubmoduleSpec(
          'usuarios_permisos',
          'Usuarios - Permisos',
          'Permisos especiales asignados a una persona.',
          Icons.person_add_alt_outlined,
          [
            FieldSpec('usuario', 'Usuario', FieldType.text, required: true),
            FieldSpec('permiso', 'Permiso', FieldType.text, required: true),
            _estado,
          ],
        ),
        SubmoduleSpec(
          'email_codes',
          'Códigos de email',
          'Códigos de verificación enviados por correo.',
          Icons.mark_email_read_outlined,
          [
            FieldSpec('email', 'Correo', FieldType.email, required: true),
            FieldSpec('codigo', 'Código', FieldType.text, required: true),
            FieldSpec('expira', 'Expira', FieldType.date),
            FieldSpec('usado', 'Usado', FieldType.select, options: ['No', 'Sí']),
          ],
        ),
      ],
    ),
    ModuleSpec(
      'cultivos',
      'Cultivos',
      'Tus cultivos, lotes y el historial del campo.',
      Icons.grass_outlined,
      Color(0xFF4ADE80),
      [
        SubmoduleSpec(
          'cultivos',
          'Cultivos',
          'Especies y variedades que produces.',
          Icons.eco_outlined,
          [
            FieldSpec('nombre', 'Cultivo', FieldType.text, required: true, hint: 'ej. Maíz'),
            FieldSpec('variedad', 'Variedad', FieldType.text),
            FieldSpec('ciclo', 'Ciclo', FieldType.select, options: ['Corto', 'Medio', 'Largo', 'Perenne']),
            FieldSpec('estado', 'Estado', FieldType.select, options: ['Activo', 'En cosecha', 'En descanso']),
          ],
        ),
        SubmoduleSpec(
          'lotes',
          'Lotes',
          'Áreas de terreno donde siembras.',
          Icons.landscape_outlined,
          [
            FieldSpec('nombre', 'Nombre del lote', FieldType.text, required: true),
            FieldSpec('area', 'Área', FieldType.number),
            FieldSpec('unidad', 'Unidad', FieldType.select, options: ['hectáreas', 'metros²', 'fanegadas']),
            FieldSpec('ubicacion', 'Ubicación', FieldType.text),
            _estado,
          ],
        ),
        SubmoduleSpec(
          'sublotes',
          'Sublotes',
          'Divisiones internas de un lote.',
          Icons.grid_view_outlined,
          [
            FieldSpec('nombre', 'Nombre del sublote', FieldType.text, required: true),
            FieldSpec('lote', 'Lote al que pertenece', FieldType.text),
            FieldSpec('area', 'Área', FieldType.number),
            FieldSpec('estado', 'Estado', FieldType.select, options: ['Activo', 'En descanso', 'Cosechado']),
          ],
        ),
        SubmoduleSpec(
          'cultivo_historial',
          'Historial de cultivos',
          'Cambios y eventos importantes de cada cultivo.',
          Icons.history_outlined,
          [
            FieldSpec('cultivo', 'Cultivo', FieldType.text, required: true),
            FieldSpec('evento', 'Evento', FieldType.text, required: true),
            FieldSpec('lote', 'Lote', FieldType.text),
            _fecha,
          ],
        ),
      ],
    ),
    ModuleSpec(
      'actividades',
      'Actividades',
      'Responsables, evidencias, servicios y herramientas.',
      Icons.event_note_outlined,
      Color(0xFFA3E635),
      [
        SubmoduleSpec(
          'actividades_responsables',
          'Responsables',
          'Quién está a cargo de cada actividad.',
          Icons.assignment_ind_outlined,
          [
            FieldSpec('actividad', 'Actividad', FieldType.text, required: true),
            FieldSpec('responsable', 'Responsable', FieldType.text, required: true),
            FieldSpec('rol', 'Rol', FieldType.text),
            _fecha,
          ],
        ),
        SubmoduleSpec(
          'actividades_evidencias',
          'Evidencias',
          'Fotos y pruebas del trabajo realizado.',
          Icons.photo_camera_outlined,
          [
            FieldSpec('actividad', 'Actividad', FieldType.text, required: true),
            FieldSpec('tipo', 'Tipo de evidencia', FieldType.select, options: ['Foto', 'Documento', 'Video', 'Nota']),
            FieldSpec('foto', 'Fotografía', FieldType.photo),
            _fecha,
          ],
          photoEnabled: true,
        ),
        SubmoduleSpec(
          'actividades_servicios',
          'Servicios',
          'Servicios contratados para las labores.',
          Icons.handyman_outlined,
          [
            FieldSpec('actividad', 'Actividad', FieldType.text, required: true),
            FieldSpec('servicio', 'Servicio', FieldType.text, required: true),
            FieldSpec('proveedor', 'Proveedor', FieldType.text),
            FieldSpec('costo', 'Costo', FieldType.number),
          ],
        ),
        SubmoduleSpec(
          'actividades_herramientas',
          'Herramientas',
          'Herramientas usadas en cada actividad.',
          Icons.build_outlined,
          [
            FieldSpec('actividad', 'Actividad', FieldType.text, required: true),
            FieldSpec('herramienta', 'Herramienta', FieldType.text, required: true),
            FieldSpec('cantidad', 'Cantidad', FieldType.number),
            _estado,
          ],
        ),
        SubmoduleSpec(
          'actividad_historial',
          'Historial de actividades',
          'Seguimiento y estado de las actividades.',
          Icons.timeline_outlined,
          [
            FieldSpec('actividad', 'Actividad', FieldType.text, required: true),
            FieldSpec('estado', 'Estado', FieldType.select, options: ['Pendiente', 'En proceso', 'Completada', 'Cancelada']),
            _fecha,
          ],
        ),
      ],
    ),
    ModuleSpec(
      'inventario',
      'Inventario',
      'Insumos, almacenes, proveedores y movimientos.',
      Icons.inventory_2_outlined,
      Color(0xFFFBBF24),
      [
        SubmoduleSpec(
          'insumos',
          'Insumos',
          'Semillas, fertilizantes y productos disponibles.',
          Icons.science_outlined,
          [
            FieldSpec('nombre', 'Insumo', FieldType.text, required: true),
            FieldSpec('categoria', 'Categoría', FieldType.text),
            FieldSpec('unidad', 'Unidad', FieldType.select, options: ['kg', 'litros', 'unidades', 'bultos']),
            FieldSpec('stock', 'Stock actual', FieldType.number),
            FieldSpec('stock_minimo', 'Stock mínimo', FieldType.number),
          ],
        ),
        SubmoduleSpec(
          'almacenes',
          'Almacenes',
          'Lugares donde guardas tus insumos.',
          Icons.warehouse_outlined,
          [
            FieldSpec('nombre', 'Nombre del almacén', FieldType.text, required: true),
            FieldSpec('ubicacion', 'Ubicación', FieldType.text),
            FieldSpec('responsable', 'Responsable', FieldType.text),
          ],
        ),
        SubmoduleSpec(
          'categorias',
          'Categorías',
          'Clasificación de los insumos.',
          Icons.category_outlined,
          [
            FieldSpec('nombre', 'Categoría', FieldType.text, required: true),
            FieldSpec('tipo', 'Tipo', FieldType.text),
          ],
        ),
        SubmoduleSpec(
          'proveedores',
          'Proveedores',
          'Contactos de quienes te abastecen.',
          Icons.local_shipping_outlined,
          [
            FieldSpec('nombre', 'Proveedor', FieldType.text, required: true),
            FieldSpec('nit', 'NIT / documento', FieldType.text),
            FieldSpec('telefono', 'Teléfono', FieldType.phone),
            FieldSpec('email', 'Correo', FieldType.email),
          ],
        ),
        SubmoduleSpec(
          'movimientos_insumos',
          'Movimientos de insumos',
          'Entradas y salidas de inventario.',
          Icons.swap_vert_outlined,
          [
            FieldSpec('insumo', 'Insumo', FieldType.text, required: true),
            FieldSpec('tipo', 'Tipo', FieldType.select, options: ['Entrada', 'Salida', 'Ajuste']),
            FieldSpec('cantidad', 'Cantidad', FieldType.number),
            _fecha,
          ],
        ),
        SubmoduleSpec(
          'reservas',
          'Reservas',
          'Insumos apartados para una labor.',
          Icons.bookmark_outline,
          [
            FieldSpec('insumo', 'Insumo', FieldType.text, required: true),
            FieldSpec('cantidad', 'Cantidad', FieldType.number),
            FieldSpec('responsable', 'Responsable', FieldType.text),
            FieldSpec('estado', 'Estado', FieldType.select, options: ['Pendiente', 'Confirmada', 'Usada', 'Cancelada']),
          ],
        ),
        SubmoduleSpec(
          'actividades_insumos_uso',
          'Uso de insumos',
          'Insumos utilizados en cada actividad.',
          Icons.playlist_add_check_outlined,
          [
            FieldSpec('actividad', 'Actividad', FieldType.text, required: true),
            FieldSpec('insumo', 'Insumo', FieldType.text, required: true),
            FieldSpec('cantidad', 'Cantidad', FieldType.number),
          ],
        ),
        SubmoduleSpec(
          'actividades_insumos_reserva',
          'Reserva por actividad',
          'Insumos reservados para una actividad.',
          Icons.event_available_outlined,
          [
            FieldSpec('actividad', 'Actividad', FieldType.text, required: true),
            FieldSpec('insumo', 'Insumo', FieldType.text, required: true),
            FieldSpec('cantidad', 'Cantidad', FieldType.number),
            FieldSpec('estado', 'Estado', FieldType.select, options: ['Pendiente', 'Confirmada', 'Usada', 'Cancelada']),
          ],
        ),
      ],
    ),
    ModuleSpec(
      'produccion',
      'Producción y Ventas',
      'Productos, clientes, ventas, pagos y facturas.',
      Icons.storefront_outlined,
      Color(0xFF34D399),
      [
        SubmoduleSpec(
          'productos_agro',
          'Productos agro',
          'Lo que produces y vendes.',
          Icons.shopping_basket_outlined,
          [
            FieldSpec('nombre', 'Producto', FieldType.text, required: true),
            FieldSpec('categoria', 'Categoría', FieldType.text),
            FieldSpec('unidad', 'Unidad', FieldType.select, options: ['kg', 'litros', 'unidades', 'bultos']),
            FieldSpec('precio', 'Precio', FieldType.number),
          ],
        ),
        SubmoduleSpec(
          'lotes_produccion',
          'Lotes de producción',
          'Cantidades producidas por cosecha.',
          Icons.precision_manufacturing_outlined,
          [
            FieldSpec('producto', 'Producto', FieldType.text, required: true),
            FieldSpec('cantidad', 'Cantidad', FieldType.number),
            _fecha,
            FieldSpec('estado', 'Estado', FieldType.select, options: ['En proceso', 'Listo', 'Vendido']),
          ],
        ),
        SubmoduleSpec(
          'ventas',
          'Ventas',
          'Registro de cada venta realizada.',
          Icons.point_of_sale_outlined,
          [
            FieldSpec('cliente', 'Cliente', FieldType.text, required: true),
            _fecha,
            FieldSpec('total', 'Total', FieldType.number),
            FieldSpec('estado', 'Estado', FieldType.select, options: ['Pendiente', 'Pagada', 'Anulada']),
          ],
        ),
        SubmoduleSpec(
          'ventas_detalles',
          'Detalles de venta',
          'Productos y cantidades de cada venta.',
          Icons.receipt_long_outlined,
          [
            FieldSpec('venta', 'Venta', FieldType.text, required: true),
            FieldSpec('producto', 'Producto', FieldType.text, required: true),
            FieldSpec('cantidad', 'Cantidad', FieldType.number),
            FieldSpec('precio', 'Precio unitario', FieldType.number),
          ],
        ),
        SubmoduleSpec(
          'clientes',
          'Clientes',
          'Personas o empresas que te compran.',
          Icons.groups_outlined,
          [
            FieldSpec('nombre', 'Cliente', FieldType.text, required: true),
            FieldSpec('telefono', 'Teléfono', FieldType.phone),
            FieldSpec('email', 'Correo', FieldType.email),
            FieldSpec('direccion', 'Dirección', FieldType.text),
          ],
        ),
        SubmoduleSpec(
          'pagos',
          'Pagos',
          'Abonos y pagos recibidos.',
          Icons.payments_outlined,
          [
            FieldSpec('venta', 'Venta', FieldType.text, required: true),
            FieldSpec('monto', 'Monto', FieldType.number),
            FieldSpec('metodo', 'Método', FieldType.select, options: ['Efectivo', 'Transferencia', 'Nequi', 'Daviplata', 'Otro']),
            _fecha,
          ],
        ),
        SubmoduleSpec(
          'facturas',
          'Facturas',
          'Documentos de cada venta.',
          Icons.description_outlined,
          [
            FieldSpec('numero', 'Número de factura', FieldType.text, required: true),
            FieldSpec('venta', 'Venta', FieldType.text),
            FieldSpec('total', 'Total', FieldType.number),
            FieldSpec('estado', 'Estado', FieldType.select, options: ['Emitida', 'Pagada', 'Anulada']),
          ],
        ),
        SubmoduleSpec(
          'movimientos_produccion',
          'Movimientos de producción',
          'Entradas y salidas de producto terminado.',
          Icons.inventory_outlined,
          [
            FieldSpec('producto', 'Producto', FieldType.text, required: true),
            FieldSpec('tipo', 'Tipo', FieldType.select, options: ['Entrada', 'Salida', 'Ajuste']),
            FieldSpec('cantidad', 'Cantidad', FieldType.number),
            _fecha,
          ],
        ),
      ],
    ),
    ModuleSpec(
      'iot',
      'IoT',
      'Sensores del campo conectados en tiempo real.',
      Icons.sensors_outlined,
      Color(0xFF22D3EE),
      [
        SubmoduleSpec(
          'sensores',
          'Sensores',
          'Dispositivos instalados en el campo.',
          Icons.settings_input_antenna_outlined,
          [
            FieldSpec('nombre', 'Sensor', FieldType.text, required: true),
            FieldSpec('tipo', 'Tipo', FieldType.select, options: ['Temperatura', 'Humedad', 'Suelo', 'UV', 'Gas', 'Infrarrojo']),
            FieldSpec('ubicacion', 'Ubicación', FieldType.text),
            FieldSpec('estado', 'Estado', FieldType.select, options: ['Activo', 'Inactivo', 'Mantenimiento']),
          ],
        ),
        SubmoduleSpec(
          'tipos_sensores',
          'Tipos de sensores',
          'Modelos y unidades de medición.',
          Icons.memory_outlined,
          [
            FieldSpec('nombre', 'Tipo', FieldType.text, required: true),
            FieldSpec('unidad', 'Unidad', FieldType.text, hint: '°C, %, índice UV…'),
            FieldSpec('rango', 'Rango de medición', FieldType.text),
          ],
        ),
        SubmoduleSpec(
          'sensor_lecturas',
          'Lecturas',
          'Historial de mediciones recibidas.',
          Icons.show_chart_outlined,
          [
            FieldSpec('sensor', 'Sensor', FieldType.text, required: true),
            FieldSpec('valor', 'Valor', FieldType.number),
            FieldSpec('unidad', 'Unidad', FieldType.text),
            _fecha,
          ],
        ),
        SubmoduleSpec(
          'sensor_alertas',
          'Alertas',
          'Avisos generados por los sensores.',
          Icons.warning_amber_outlined,
          [
            FieldSpec('sensor', 'Sensor', FieldType.text, required: true),
            FieldSpec('mensaje', 'Mensaje', FieldType.text, required: true),
            FieldSpec('nivel', 'Nivel', FieldType.select, options: ['Informativa', 'Media', 'Alta', 'Crítica']),
            _fecha,
          ],
        ),
        SubmoduleSpec(
          'iot_global_config',
          'Configuración IoT',
          'Parámetros generales de la red de sensores.',
          Icons.tune_outlined,
          [
            FieldSpec('clave', 'Parámetro', FieldType.text, required: true),
            FieldSpec('valor', 'Valor', FieldType.text),
          ],
        ),
      ],
    ),
    ModuleSpec(
      'epa',
      'EPA y Administración',
      'Escuelas de campo, formación y finanzas.',
      Icons.school_outlined,
      Color(0xFFA78BFA),
      [
        SubmoduleSpec(
          'epas',
          'EPAs',
          'Escuelas de campo y sus participantes.',
          Icons.agriculture_outlined,
          [
            FieldSpec('nombre', 'EPA', FieldType.text, required: true),
            FieldSpec('ubicacion', 'Ubicación', FieldType.text),
            FieldSpec('estado', 'Estado', FieldType.select, options: ['Activa', 'Finalizada', 'Planeada']),
          ],
        ),
        SubmoduleSpec(
          'wiki_tipo_epa',
          'Wiki de tipos de EPA',
          'Guías y conocimiento por tipo de EPA.',
          Icons.menu_book_outlined,
          [
            FieldSpec('titulo', 'Título', FieldType.text, required: true),
            FieldSpec('tipo', 'Tipo de EPA', FieldType.text),
            FieldSpec('contenido', 'Contenido', FieldType.multiline),
          ],
        ),
        SubmoduleSpec(
          'epa_tipos_cultivos_wiki',
          'EPA - Cultivos',
          'Relación entre EPAs y cultivos.',
          Icons.link_outlined,
          [
            FieldSpec('epa', 'EPA', FieldType.text, required: true),
            FieldSpec('cultivo', 'Cultivo', FieldType.text, required: true),
          ],
        ),
        SubmoduleSpec(
          'notificaciones',
          'Notificaciones',
          'Avisos internos para el equipo.',
          Icons.notifications_none_outlined,
          [
            FieldSpec('titulo', 'Título', FieldType.text, required: true),
            FieldSpec('mensaje', 'Mensaje', FieldType.multiline),
            FieldSpec('tipo', 'Tipo', FieldType.select, options: ['General', 'Alerta', 'Recordatorio']),
            _fecha,
          ],
        ),
        SubmoduleSpec(
          'programas_formacion',
          'Programas de formación',
          'Cursos y capacitaciones disponibles.',
          Icons.cast_for_education_outlined,
          [
            FieldSpec('nombre', 'Programa', FieldType.text, required: true),
            FieldSpec('duracion', 'Duración', FieldType.text),
            FieldSpec('estado', 'Estado', FieldType.select, options: ['Activo', 'Finalizado', 'Planeado']),
          ],
        ),
        SubmoduleSpec(
          'tipos_formacion',
          'Tipos de formación',
          'Clasificación de las capacitaciones.',
          Icons.category_outlined,
          [
            FieldSpec('nombre', 'Tipo', FieldType.text, required: true),
          ],
        ),
        SubmoduleSpec(
          'telegram_form_estado',
          'Estado de Telegram',
          'Seguimiento de formularios por Telegram.',
          Icons.send_outlined,
          [
            FieldSpec('usuario', 'Usuario', FieldType.text, required: true),
            FieldSpec('estado', 'Estado', FieldType.select, options: ['Pendiente', 'Enviado', 'Recibido', 'Error']),
            _fecha,
          ],
        ),
        SubmoduleSpec(
          'transacciones_financieras',
          'Transacciones financieras',
          'Ingresos y gastos de la finca.',
          Icons.account_balance_wallet_outlined,
          [
            FieldSpec('tipo', 'Tipo', FieldType.select, options: ['Ingreso', 'Gasto'], required: true),
            FieldSpec('monto', 'Monto', FieldType.number, required: true),
            FieldSpec('concepto', 'Concepto', FieldType.text),
            _fecha,
          ],
        ),
      ],
    ),
    ModuleSpec(
      'fitosanidad',
      'Fitosanidad',
      'Enfermedades, fotografías y tratamientos.',
      Icons.healing_outlined,
      Color(0xFFFB7185),
      [
        SubmoduleSpec(
          'enfermedades',
          'Enfermedades',
          'Identifica y documenta cada enfermedad.',
          Icons.coronavirus_outlined,
          [
            FieldSpec('nombre', 'Enfermedad', FieldType.text, required: true),
            FieldSpec('cultivo', 'Cultivo afectado', FieldType.text),
            FieldSpec('sintomas', 'Síntomas', FieldType.multiline),
            FieldSpec('severidad', 'Severidad', FieldType.select, options: ['Baja', 'Media', 'Alta', 'Crítica']),
            FieldSpec('foto', 'Fotografía', FieldType.photo),
          ],
          photoEnabled: true,
        ),
        SubmoduleSpec(
          'tratamiento',
          'Tratamientos',
          'Plan de manejo para cada enfermedad.',
          Icons.medication_outlined,
          [
            FieldSpec('enfermedad', 'Enfermedad', FieldType.text, required: true),
            FieldSpec('producto', 'Producto', FieldType.text),
            FieldSpec('dosis', 'Dosis', FieldType.text),
            FieldSpec('frecuencia', 'Frecuencia', FieldType.text),
            FieldSpec('foto', 'Fotografía', FieldType.photo),
          ],
          photoEnabled: true,
        ),
      ],
      custom: true,
    ),
  ];

  static ModuleSpec? byKey(String key) {
    for (final module in modules) {
      if (module.key == key) return module;
    }
    return null;
  }

  static SubmoduleSpec? submodule(String moduleKey, String submoduleKey) {
    final module = byKey(moduleKey);
    if (module == null) return null;
    for (final sub in module.submodules) {
      if (sub.key == submoduleKey) return sub;
    }
    return null;
  }
}
