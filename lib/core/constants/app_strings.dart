/// Strings y mensajes de la aplicación
class AppStrings {
  AppStrings._();

  // ── Navegación ──
  static const String cultivos = 'Cultivos';
  static const String actividades = 'Actividades';
  static const String inventario = 'Inventario';
  static const String mas = 'Más';
  static const String galeria = 'Galería';
  static const String manual = 'Manual';

  // ── Acciones generales ──
  static const String agregar = 'Agregar';
  static const String guardar = 'Guardar';
  static const String actualizar = 'Actualizar';
  static const String eliminar = 'Eliminar';
  static const String editar = 'Editar';
  static const String cancelar = 'Cancelar';
  static const String confirmar = 'Confirmar';
  static const String buscar = 'Buscar';
  static const String filtrar = 'Filtrar';

  // ── Estados ──
  static const String cargando = 'Cargando...';
  static const String guardando = 'Guardando...';
  static const String vacio = 'Sin datos';
  static const String error = 'Error';
  static const String exito = 'Éxito';

  // ── Cultivos ──
  static const String misCultivos = 'Mis Cultivos';
  static const String nuevaParcela = 'Nueva parcela';
  static const String editarParcela = 'Editar parcela';
  static const String registrarParcela = 'Registrar parcela';
  static const String parcelaRegistrada = 'Parcela registrada';
  static const String parcelaActualizada = 'Parcela actualizada';
  static const String nombreParcela = 'Nombre de la parcela';
  static const String area = 'Área';
  static const String unidad = 'Unidad';
  static const String tipoCultivo = 'Cultivo';
  static const String fechaSiembra = 'Fecha de siembra';
  static const String estado = 'Estado';
  static const String sinCultivos = 'Sin cultivos registrados';
  static const String agregarPrimeraParcela = 'Agrega tu primera parcela o cultivo para comenzar a llevar el control de tu campo.';

  // ── Actividades ──
  static const String diarioCampo = 'Diario de Campo';
  static const String nuevaActividad = 'Nueva actividad';
  static const String registrarActividad = 'Registrar actividad';
  static const String tipoActividad = 'Tipo de actividad';
  static const String pendientes = 'Pendientes';
  static const String completadas = 'Completadas';
  static const String sinActividades = 'Sin actividades';
  static const String registraRiegos = 'Registra riegos, fumigaciones, siembras y más.';

  // ── Inventario ──
  static const String miInventario = 'Inventario';
  static const String nuevoItem = 'Nuevo ítem';
  static const String editarItem = 'Editar ítem';
  static const String agregarInventario = 'Agregar al inventario';
  static const String nombreItem = 'Nombre';
  static const String cantidad = 'Cantidad';
  static const String stockMinimo = 'Stock mínimo';
  static const String precioUnitario = 'Precio/unidad';
  static const String proveedor = 'Proveedor';
  static const String fechaVencimiento = 'Fecha de vencimiento';
  static const String stockBajo = 'Stock bajo';
  static const String alertaStockBajo = 'item(s) con stock bajo. ¡Revisa tu inventario!';
  static const String sinItems = 'Sin ítems en inventario';
  static const String registraMateriales = 'Registra semillas, fertilizantes, herramientas y más.';

  // ── Galería ──
  static const String galeriaFotos = 'Galería de Fotos';
  static const String tomarFoto = 'Tomar foto';
  static const String seleccionarGaleria = 'Seleccionar de galería';
  static const String sinFotos = 'Sin fotos';
  static const String tomaFotos = 'Toma fotos de tus cultivos o cárgalas desde la galería.';
  static const String eliminarFoto = 'Eliminar foto';
  static const String confirmarEliminarFoto = '¿Eliminar esta foto permanentemente?';

  // ── Validaciones ──
  static const String campoRequerido = 'Este campo es requerido';
  static const String nombreRequerido = 'El nombre es requerido';
  static const String cantidadInvalida = 'Cantidad inválida';
  static const String seleccionaCategoria = 'Selecciona una categoría';
  static const String seleccionaTipo = 'Selecciona un tipo';

  // ── Errores ──
  static const String errorGeneral = 'Ocurrió un error inesperado';
  static const String errorCargar = 'Error al cargar datos';
  static const String errorGuardar = 'Error al guardar';
  static const String errorEliminar = 'Error al eliminar';
  static const String errorActualizar = 'Error al actualizar';
  static const String errorConexion = 'Error de conexión';
  static const String errorBaseDatos = 'Error en la base de datos';
}
