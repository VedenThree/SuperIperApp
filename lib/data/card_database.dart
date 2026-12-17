import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:superiper_app/data/stores.dart';

class CardDatabase {
  CardDatabase._();

  static final CardDatabase instance = CardDatabase._();

  static const String _databaseName = 'ards.db';
  static const int _databaseVersion = 4;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final directory = await getDatabasesPath();
    final databasePath = p.join(directory, _databaseName);

    _database = await openDatabase(
      databasePath,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
      CREATE TABLE cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        barcode TEXT NOT NULL,
        barcode_format TEXT NOT NULL,
        created_at TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'Spesa',
        holder TEXT NOT NULL DEFAULT '',
        is_favorite INTEGER NOT NULL DEFAULT 0,
        color INTEGER NOT NULL DEFAULT 4278942309,
        store_id TEXT,
        UNIQUE(barcode, barcode_format)
      )
    ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE cards ADD COLUMN holder TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            'ALTER TABLE cards ADD COLUMN is_favorite INTEGER NOT NULL DEFAULT 0',
          );
        }
        if (oldVersion < 3) {
          // colore della carta (default: verde del brand 0xFF0B7A65)
          await db.execute(
            'ALTER TABLE cards ADD COLUMN color INTEGER NOT NULL DEFAULT 4278942309',
          );
        }
        if (oldVersion < 4) {
          // negozio della carta (null = "Altro negozio")
          await db.execute('ALTER TABLE cards ADD COLUMN store_id TEXT');
          await _linkStores(db);
        }
      },
    );

    return _database!;
  }

  // collega le carte salvate prima dell'elenco dei negozi, in base al nome
  static Future<void> _linkStores(Database db) async {
    final rows = await db.query('cards', columns: ['id', 'name']);
    for (final r in rows) {
      final store = matchStoreByName(r['name'] as String);
      if (store == null) continue;
      await db.update(
        'cards',
        {'store_id': store.id, 'name': store.name},
        where: 'id = ?',
        whereArgs: [r['id']],
      );
    }
  }
}
