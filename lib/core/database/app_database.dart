import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'vault_gallery.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE media (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            file_path TEXT NOT NULL,
            is_video INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE tags (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT UNIQUE NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE media_tags (
            media_id INTEGER NOT NULL,
            tag_id INTEGER NOT NULL,
            PRIMARY KEY (media_id, tag_id)
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE tags (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT UNIQUE NOT NULL
            )
          ''');

          await db.execute('''
            CREATE TABLE media_tags (
              media_id INTEGER NOT NULL,
              tag_id INTEGER NOT NULL,
              PRIMARY KEY (media_id, tag_id)
            )
          ''');
        }
      },
    );
  }

  // Insert media
  static Future<void> insertMedia(String path, bool isVideo) async {
    final db = await database;
    await db.insert(
      'media',
      {
        'file_path': path,
        'is_video': isVideo ? 1 : 0,
      },
    );
  }

  // Get all media
  static Future<List<Map<String, dynamic>>> getAllMedia() async {
    final db = await database;
    return await db.query('media', orderBy: 'id DESC');
  }

  // Insert tag (ignore if exists)
  static Future<int> insertTag(String name) async {
    final db = await database;
    return await db.insert(
      'tags',
      {'name': name},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // Get tag id
  static Future<int?> getTagId(String name) async {
    final db = await database;
    final res =
        await db.query('tags', where: 'name = ?', whereArgs: [name]);
    if (res.isEmpty) return null;
    return res.first['id'] as int;
  }

  // Assign tag to media
  static Future<void> tagMedia(int mediaId, int tagId) async {
    final db = await database;
    await db.insert(
      'media_tags',
      {
        'media_id': mediaId,
        'tag_id': tagId,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // Get tags for a media item
  static Future<List<String>> getTagsForMedia(int mediaId) async {
    final db = await database;
    final res = await db.rawQuery('''
      SELECT tags.name FROM tags
      INNER JOIN media_tags ON tags.id = media_tags.tag_id
      WHERE media_tags.media_id = ?
    ''', [mediaId]);

    return res.map((e) => e['name'] as String).toList();
  }

  static Future<List<Map<String, dynamic>>> getTagsWithCover() async {
    final db = await database;

    return await db.rawQuery('''
      SELECT 
        tags.id,
        tags.name,
        COUNT(media_tags.media_id) as count,
        (
          SELECT media.file_path
          FROM media
          INNER JOIN media_tags mt ON media.id = mt.media_id
          WHERE mt.tag_id = tags.id
          ORDER BY media.id DESC
          LIMIT 1
        ) as cover
      FROM tags
      INNER JOIN media_tags ON tags.id = media_tags.tag_id
      GROUP BY tags.id
    ''');
  }


  // Get media by tag
  static Future<List<Map<String, dynamic>>> getMediaByTag(int tagId) async {
    final db = await database;

    return await db.rawQuery('''
      SELECT media.id, media.file_path, media.is_video
      FROM media
      INNER JOIN media_tags ON media.id = media_tags.media_id
      WHERE media_tags.tag_id = ?
      ORDER BY media.id DESC
    ''', [tagId]);
  }

  static Future<void> removeTagFromMedia(int mediaId, int tagId) async {
    final db = await database;
    await db.delete(
      'media_tags',
      where: 'media_id = ? AND tag_id = ?',
      whereArgs: [mediaId, tagId],
    );
  }

  static Future<List<Map<String, dynamic>>> getTagIdsForMedia(int mediaId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT tags.id, tags.name
      FROM tags
      INNER JOIN media_tags ON tags.id = media_tags.tag_id
      WHERE media_tags.media_id = ?
    ''', [mediaId]);
  }

  static Future<void> deleteMedia(int mediaId) async {
    final db = await database;

    // Remove tag links first
    await db.delete(
      'media_tags',
      where: 'media_id = ?',
      whereArgs: [mediaId],
    );

    // Remove media entry
    await db.delete(
      'media',
      where: 'id = ?',
      whereArgs: [mediaId],
    );
  }


  static Future<void> renameTag(int tagId, String newName) async {
    final db = await database;
    
    await db.update(
      'tags',
      {'name': newName},
      where: 'id = ?',
      whereArgs: [tagId],
    );
    }

}
