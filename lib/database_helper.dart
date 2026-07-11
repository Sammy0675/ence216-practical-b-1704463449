import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'instrument.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'musicians_corner.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE instruments(
            id      INTEGER PRIMARY KEY AUTOINCREMENT,
            name    TEXT NOT NULL,
            type    TEXT NOT NULL,
            price   REAL NOT NULL
          )
        ''');
      },
    );
  }

  // CREATE
  Future<int> insertInstrument(Instrument i) async {
    final db = await database;
    return db.insert('instruments', i.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // READ
  Future<List<Instrument>> allInstruments() async {
    final db = await database;
    final rows = await db.query('instruments', orderBy: 'name ASC');
    return rows.map(Instrument.fromMap).toList();
  }

  // UPDATE
  Future<int> updateInstrument(Instrument i) async {
    final db = await database;
    return db.update('instruments', i.toMap(),
        where: 'id = ?', whereArgs: [i.id]);
  }

  // DELETE
  Future<int> deleteInstrument(int id) async {
    final db = await database;
    return db.delete('instruments', where: 'id = ?', whereArgs: [id]);
  }
}
