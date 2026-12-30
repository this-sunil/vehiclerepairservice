import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import '../models/assistant_message_model.dart';

/// Stores text-only conversation history on the device.
///
/// Raw audio, generated audio, and credentials are never persisted.
class ConversationLocalDataSource {
  ConversationLocalDataSource({
    sqflite.DatabaseFactory? databaseFactory,
    Future<String> Function()? databasePath,
  }) : _factory = databaseFactory ?? sqflite.databaseFactory,
       _databasePath = databasePath ?? _defaultDatabasePath;

  final sqflite.DatabaseFactory _factory;
  final Future<String> Function() _databasePath;
  sqflite.Database? _db;

  static const _databaseName = 'voice_assistant.db';
  static const _table = 'assistant_messages';

  static Future<String> _defaultDatabasePath() async {
    final directory = await getApplicationDocumentsDirectory();
    return p.join(directory.path, _databaseName);
  }

  Future<sqflite.Database> get _database async {
    final existing = _db;
    if (existing != null) return existing;

    final opened = await _factory.openDatabase(
      await _databasePath(),
      options: sqflite.OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE $_table (
              id TEXT PRIMARY KEY,
              role TEXT NOT NULL,
              content TEXT NOT NULL,
              language_code TEXT NOT NULL,
              created_at INTEGER NOT NULL
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_assistant_messages_created_at '
            'ON $_table(created_at)',
          );
        },
      ),
    );
    _db = opened;
    return opened;
  }

  Future<List<AssistantMessageModel>> loadMessages() async {
    final db = await _database;
    final rows = await db.query(_table, orderBy: 'created_at ASC');
    return rows.map(AssistantMessageModel.fromMap).toList();
  }

  Future<void> saveMessage(AssistantMessageModel message) async {
    final db = await _database;
    await db.insert(
      _table,
      message.toMap(),
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMessage(String id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: <Object?>[id]);
  }

  Future<void> clearMessages() async {
    final db = await _database;
    await db.delete(_table);
  }

  Future<void> close() async {
    final db = _db;
    if (db == null) return;
    await db.close();
    _db = null;
  }
}
