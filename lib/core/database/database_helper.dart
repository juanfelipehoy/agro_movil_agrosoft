import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../constants/app_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.databaseName);
    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabla de Parcelas / Cultivos
    await db.execute('''
      CREATE TABLE parcelas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        area REAL,
        unidad_area TEXT DEFAULT 'hectáreas',
        cultivo TEXT,
        variedad TEXT,
        fecha_siembra TEXT,
        fecha_cosecha_estimada TEXT,
        estado TEXT DEFAULT 'activo',
        notas TEXT,
        lat REAL,
        lng REAL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Tabla de Cosechas
    await db.execute('''
      CREATE TABLE cosechas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        parcela_id INTEGER,
        fecha TEXT NOT NULL,
        cantidad REAL,
        unidad TEXT DEFAULT 'kg',
        calidad TEXT,
        precio_venta REAL,
        notas TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (parcela_id) REFERENCES parcelas(id) ON DELETE CASCADE
      )
    ''');

    // Tabla de Finanzas
    await db.execute('''
      CREATE TABLE transacciones (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tipo TEXT NOT NULL,
        categoria TEXT NOT NULL,
        monto REAL NOT NULL,
        descripcion TEXT,
        fecha TEXT NOT NULL,
        parcela_id INTEGER,
        comprobante TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (parcela_id) REFERENCES parcelas(id) ON DELETE SET NULL
      )
    ''');

    // Tabla de Actividades de campo
    await db.execute('''
      CREATE TABLE actividades (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        parcela_id INTEGER,
        tipo TEXT NOT NULL,
        descripcion TEXT,
        fecha TEXT NOT NULL,
        hora TEXT,
        completada INTEGER DEFAULT 0,
        productos_usados TEXT,
        costo REAL,
        fotos TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (parcela_id) REFERENCES parcelas(id) ON DELETE SET NULL
      )
    ''');

    // Tabla de Inventario
    await db.execute('''
      CREATE TABLE inventario (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        categoria TEXT NOT NULL,
        cantidad REAL NOT NULL,
        unidad TEXT,
        precio_unitario REAL,
        stock_minimo REAL,
        proveedor TEXT,
        fecha_vencimiento TEXT,
        notas TEXT,
        foto TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Tabla de Notas
    await db.execute('''
      CREATE TABLE notas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        contenido TEXT,
        categoria TEXT DEFAULT 'general',
        color INTEGER DEFAULT 4294967295,
        recordatorio TEXT,
        parcela_id INTEGER,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (parcela_id) REFERENCES parcelas(id) ON DELETE SET NULL
      )
    ''');

    // Tabla de Galería
    await db.execute('''
      CREATE TABLE fotos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ruta TEXT NOT NULL,
        titulo TEXT,
        descripcion TEXT,
        parcela_id INTEGER,
        fecha TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (parcela_id) REFERENCES parcelas(id) ON DELETE SET NULL
      )
    ''');
  }

  // ── CRUD genérico ──
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    final db = await database;
    return db.query(table, where: where, whereArgs: whereArgs, orderBy: orderBy, limit: limit);
  }

  Future<int> update(String table, Map<String, dynamic> data, int id) async {
    final db = await database;
    return db.update(table, data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(String table, int id) async {
    final db = await database;
    return db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List<dynamic>? args]) async {
    final db = await database;
    return db.rawQuery(sql, args);
  }
}
