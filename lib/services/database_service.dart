import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../models/family_member.dart';
import '../models/constellation_session.dart';

class DatabaseService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'psicotarot.db');
    return openDatabase(path, version: 5, onCreate: (db, v) async {
      await db.execute('CREATE TABLE perfiles (id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT NOT NULL, fechaNacimiento TEXT NOT NULL, arcano1 INTEGER, arcano2 INTEGER, arcano3 INTEGER, arcano4 INTEGER, arcano5 INTEGER, fechaCreacion TEXT NOT NULL)');
      await db.execute('CREATE TABLE tiradas (id INTEGER PRIMARY KEY AUTOINCREMENT, tipo TEXT NOT NULL, fecha TEXT NOT NULL, cartas TEXT NOT NULL, interpretacion TEXT)');
      await db.execute('CREATE TABLE regresiones (id INTEGER PRIMARY KEY AUTOINCREMENT, titulo TEXT NOT NULL, contenido TEXT, fecha TEXT NOT NULL, tipo TEXT NOT NULL)');
      await db.execute('CREATE TABLE daily_cards (id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, arcano_numero INTEGER NOT NULL, arcano_nombre TEXT NOT NULL, arcano_nombre_romano TEXT NOT NULL, ai_interpretation TEXT, has_profile INTEGER NOT NULL DEFAULT 0, fecha_creacion TEXT NOT NULL DEFAULT (datetime(\'now\')))');
      await db.execute('CREATE TABLE constellation_members (id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT NOT NULL, relacion TEXT NOT NULL, generacion INTEGER NOT NULL DEFAULT 0, arcano_numero INTEGER, eventos TEXT, fecha_nacimiento TEXT, fecha_evento TEXT, pos_x REAL NOT NULL DEFAULT 0, pos_y REAL NOT NULL DEFAULT 0)');
      await db.execute('CREATE TABLE constellation_sessions (id INTEGER PRIMARY KEY AUTOINCREMENT, tema TEXT NOT NULL, posiciones TEXT NOT NULL, interpretacion_ia TEXT, frase_aplicada TEXT, fecha_creacion TEXT NOT NULL)');
      await db.execute('CREATE TABLE consultas_numerologia (id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT NOT NULL, fechaNacimiento TEXT NOT NULL, numeroVida INTEGER, anoPersonal INTEGER, fechaConsulta TEXT NOT NULL)');
      await db.execute('CREATE TABLE pinaculos_guardados (id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT, fechaNacimiento TEXT NOT NULL, fechaCreacion TEXT NOT NULL, UNIQUE(nombre, fechaNacimiento))');
    }, onUpgrade: (db, oldV, newV) async {
      if (oldV < 2) {
        await db.execute('CREATE TABLE IF NOT EXISTS daily_cards (id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, arcano_numero INTEGER NOT NULL, arcano_nombre TEXT NOT NULL, arcano_nombre_romano TEXT NOT NULL, ai_interpretation TEXT, has_profile INTEGER NOT NULL DEFAULT 0, fecha_creacion TEXT NOT NULL DEFAULT (datetime(\'now\')))');
      }
      if (oldV < 3) {
        await db.execute('CREATE TABLE IF NOT EXISTS constellation_members (id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT NOT NULL, relacion TEXT NOT NULL, generacion INTEGER NOT NULL DEFAULT 0, arcano_numero INTEGER, eventos TEXT, fecha_nacimiento TEXT, fecha_evento TEXT, pos_x REAL NOT NULL DEFAULT 0, pos_y REAL NOT NULL DEFAULT 0)');
        await db.execute('CREATE TABLE IF NOT EXISTS constellation_sessions (id INTEGER PRIMARY KEY AUTOINCREMENT, tema TEXT NOT NULL, posiciones TEXT NOT NULL, interpretacion_ia TEXT, frase_aplicada TEXT, fecha_creacion TEXT NOT NULL)');
      }
      if (oldV < 4) {
        await db.execute('CREATE TABLE IF NOT EXISTS consultas_numerologia (id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT NOT NULL, fechaNacimiento TEXT NOT NULL, numeroVida INTEGER, anoPersonal INTEGER, fechaConsulta TEXT NOT NULL)');
      }
      if (oldV < 5) {
        await db.execute('CREATE TABLE IF NOT EXISTS pinaculos_guardados (id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT, fechaNacimiento TEXT NOT NULL, fechaCreacion TEXT NOT NULL, UNIQUE(nombre, fechaNacimiento))');
      }
    });
  }

  static Future<int> guardarPerfil(Map<String, dynamic> perfil) async { final db = await database; return db.insert('perfiles', perfil); }
  static Future<List<Map<String, dynamic>>> obtenerPerfiles() async { final db = await database; return db.query('perfiles', orderBy: 'fechaCreacion DESC'); }
  static Future<int> guardarTirada(Map<String, dynamic> tirada) async { final db = await database; return db.insert('tiradas', tirada); }
  static Future<List<Map<String, dynamic>>> obtenerHistorialTiradas() async { final db = await database; return db.query('tiradas', orderBy: 'fecha DESC'); }
  static Future<int> guardarRegresion(Map<String, dynamic> regresion) async { final db = await database; return db.insert('regresiones', regresion); }
  static Future<List<Map<String, dynamic>>> obtenerRegresiones() async { final db = await database; return db.query('regresiones', orderBy: 'fecha DESC'); }
  static Future<List<Map<String, dynamic>>> obtenerHistorialCartas() async { final db = await database; return db.query('daily_cards', orderBy: 'fecha_creacion DESC', limit: 30); }

  static Future<void> eliminarMiembroConstelacion(int id) async { final db = await database; await db.delete('constellation_members', where: 'id = ?', whereArgs: [id]); }

  static Future<int> guardarConsultaNumerologia(Map<String, dynamic> consulta) async { final db = await database; return db.insert('consultas_numerologia', consulta); }
  static Future<List<Map<String, dynamic>>> obtenerConsultasNumerologia() async { final db = await database; return db.query('consultas_numerologia', orderBy: 'fechaConsulta DESC'); }

  // Pináculos guardados: solo nombre y fecha, el cuadro se recalcula al abrirlo.
  static Future<int> guardarPinaculoGuardado(Map<String, dynamic> fila) async {
    final db = await database;
    return db.insert('pinaculos_guardados', fila,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Map<String, dynamic>>> obtenerPinaculosGuardados() async {
    final db = await database;
    return db.query('pinaculos_guardados', orderBy: 'fechaCreacion DESC');
  }

  static Future<int> eliminarPinaculoGuardado(int id) async {
    final db = await database;
    return db.delete('pinaculos_guardados', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> guardarMiembroConstelacion(FamilyMember m) async {
    final db = await database;
    return db.insert('constellation_members', m.toMap());
  }

  static Future<int> actualizarMiembroConstelacion(FamilyMember m) async {
    final db = await database;
    return db.update('constellation_members', m.toMap(), where: 'id = ?', whereArgs: [m.id]);
  }

  static Future<List<FamilyMember>> obtenerMiembrosConstelacion() async {
    final db = await database;
    final maps = await db.query('constellation_members', orderBy: 'generacion ASC, id ASC');
    return maps.map((m) => FamilyMember.fromMap(m)).toList();
  }

  static Future<int> guardarSesionConstelacion(ConstellationSession s) async {
    final db = await database;
    return db.insert('constellation_sessions', s.toMap());
  }

  static Future<List<ConstellationSession>> obtenerSesionesConstelacion() async {
    final db = await database;
    final maps = await db.query('constellation_sessions', orderBy: 'fecha_creacion DESC');
    return maps.map((m) => ConstellationSession.fromMap(m)).toList();
  }

  static Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'psicotarot.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
