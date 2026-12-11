import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/filled_form.dart';

class FormRepository {
  static const _dbName = 'formforge.db';
  static const _version = 1;
  static const _table = 'filled_forms';

  Database? _db;

  Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(path, version: _version, onCreate: _create);
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_table (
        id TEXT PRIMARY KEY,
        originalPath TEXT NOT NULL,
        originalName TEXT NOT NULL,
        savedPath TEXT,
        createdAt TEXT NOT NULL,
        savedAt TEXT,
        pageCount INTEGER NOT NULL DEFAULT 1
      )
    ''');
  }

  Future<void> insert(FilledForm form) async {
    final d = await db;
    await d.insert(_table, form.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> update(FilledForm form) async {
    final d = await db;
    await d.update(_table, form.toMap(), where: 'id = ?', whereArgs: [form.id]);
  }

  Future<void> delete(String id) async {
    final d = await db;
    await d.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<FilledForm>> getAll() async {
    final d = await db;
    final rows = await d.query(_table, orderBy: 'createdAt DESC');
    return rows.map(FilledForm.fromMap).toList();
  }
}
