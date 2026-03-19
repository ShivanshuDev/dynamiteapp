import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('files.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';

    await db.execute('''
CREATE TABLE files (
  id $idType,
  filePath $textType
  )
''');
  }

  Future<int> insertFile(String filePath) async {
    final db = await instance.database;
    final id = await db.insert('files', {'filePath': filePath});
    return id;
  }

  Future<List<Map<String, dynamic>>> getFiles() async {
    final db = await instance.database;
    return await db.query('files');
  }

  Future<int> deleteFile(int id) async {
    final db = await instance.database;
    return await db.delete('files', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
