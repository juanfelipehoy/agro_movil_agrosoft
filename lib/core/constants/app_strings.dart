/// Strings y mensajes de la aplicación
class AppStrings {
  AppStrings._();

  // ── Navegación ──
  static const String cultivos = 'Cultivos';
  static const String finanzas = 'Finanzas';
  static const String actividades = 'Actividades';
  static const String inventario = 'Inventario';
  static const String mas = 'Más';
  static const String calculadora = 'Calculadora';
  static const String notas = 'Notas';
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
  static const String tipoCultivo = 'Tipo de cultivo';
  static const String variedad = 'Variedad';
  static const String fechaSiembra = 'Fecha de siembra';
  static const String cosechaEstimada = 'Cosecha estimada';
  static const String estado = 'Estado';
  static const String notasParcela = 'Notas';
  static const String observaciones = 'Observaciones';
  static const String sinCultivos = 'Sin cultivos registrados';
  static const String agregarPrimeraParcela = 'Agrega tu primera parcela o cultivo para comenzar a llevar el control de tu campo.';

  // ── Finanzas ──
  static const String balanceTotal = 'Balance total';
  static const String ingresos = 'Ingresos';
  static const String gastos = 'Gastos';
  static const String nuevoMovimiento = 'Nuevo movimiento';
  static const String registrarGasto = 'Registrar gasto';
  static const String registrarIngreso = 'Registrar ingreso';
  static const String monto = 'Monto';
  static const String categoria = 'Categoría';
  static const String descripcion = 'Descripción';
  static const String situacionPositiva = '📈 Situación positiva';
  static const String gastosSuperanIngresos = '📉 Gastos superan ingresos';
  static const String sinMovimientos = 'Sin movimientos';
  static const String presionaParaRegistrar = 'Presiona + para registrar un gasto o ingreso';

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

  // ── Notas ──
  static const String misNotas = 'Notas';
  static const String nuevaNota = 'Nueva nota';
  static const String tituloNota = 'Título';
  static const String contenidoNota = 'Contenido';
  static const String sinNotas = 'Sin notas';
  static const String guardaRecordatorios = 'Guarda recordatorios, ideas o compras pendientes.';

  // ── Galería ──
  static const String galeriaFotos = 'Galería de Fotos';
  static const String tomarFoto = 'Tomar foto';
  static const String seleccionarGaleria = 'Seleccionar de galería';
  static const String sinFotos = 'Sin fotos';
  static const String tomaFotos = 'Toma fotos de tus cultivos o cárgalas desde la galería.';
  static const String eliminarFoto = 'Eliminar foto';
  static const String confirmarEliminarFoto = '¿Eliminar esta foto permanentemente?';

  // ── Calculadora ──
  static const String calculadoraAgricola = 'Calculadora Agrícola';
  static const String semillas = 'Semillas';
  static const String fertilizante = 'Fertilizante';
  static const String rendimiento = 'Rendimiento';
  static const String calcular = 'Calcular';
  static const String semillasNecesarias = 'Semillas necesarias';
  static const String fertilizanteNecesario = 'Fertilizante necesario';
  static const String rendimientoCosecha = 'Rendimiento de cosecha';
  static const String distanciaSurcos = 'Distancia entre surcos (m)';
  static const String distanciaPlantas = 'Distancia entre plantas (m)';
  static const String pesoSemilla = 'Peso por semilla (g)';
  static const String dosisRecomendada = 'Dosis recomendada (kg/ha)';
  static const String produccionTotal = 'Producción total (kg)';
  static const String areaCosechada = 'Área cosechada (ha)';
  static const String precioVenta = 'Precio de venta por kg (\$)';
  static const String gananciaEstimada = 'Ganancia estimada';

  // ── Validaciones ──
  static const String campoRequerido = 'Este campo es requerido';
  static const String nombreRequerido = 'El nombre es requerido';
  static const String montoInvalido = 'Monto inválido';
  static const String cantidadInvalida = 'Cantidad inválida';
  static const String seleccionaCategoria = 'Selecciona una categoría';
  static const String seleccionaTipo = 'Selecciona un tipo';
  static const String ingresaMonto = 'Ingresa el monto';

  // ── Errores ──
  static const String errorGeneral = 'Ocurrió un error inesperado';
  static const String errorCargar = 'Error al cargar datos';
  static const String errorGuardar = 'Error al guardar';
  static const String errorEliminar = 'Error al eliminar';
  static const String errorActualizar = 'Error al actualizar';
  static const String errorConexion = 'Error de conexión';
  static const String errorBaseDatos = 'Error en la base de datos';
}
