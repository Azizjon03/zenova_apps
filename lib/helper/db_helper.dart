import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../screens/SpecialEvent/model/form_model.dart';
import '../screens/SpecialEvent/model/special_event.dart';
import '../screens/tree_actions/model/tree_action_selection.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('districts.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE districts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        code TEXT,
        region_code TEXT
      )
    ''');
  }

  Future<void> insertDistrict(Map<String, dynamic> district) async {
    final db = await instance.database;
    await db.insert('districts', district);
  }

  Future<List<Map<String, dynamic>>> fetchDistricts() async {
    final db = await instance.database;
    return await db.query('districts');
  }

  Future<List<Map<String, dynamic>>> fetchCommit() async {
    final db = await instance.database;
    return await db.query("comments");
  }
}

class DatabaseHelperTwo {
  static final DatabaseHelperTwo instance = DatabaseHelperTwo._init();
  static Database? _database;

  DatabaseHelperTwo._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('special_event.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE districts (
        my_id INTEGER PRIMARY KEY,
        id INTEGER,
        client_id INTEGER,
        agent_id INTEGER,
        contract_id INTEGER,
        is_accepted INTEGER,
        is_photo INTEGER,
        is_comment INTEGER,
        is_date INTEGER,
        is_location INTEGER,
        region_id TEXT,
        district_id TEXT,
        created_at TEXT,
        updated_at TEXT,
        company_id INTEGER,
        contract_number TEXT,
        start_date TEXT,
        end_date TEXT,
        contract_term TEXT,
        monthly_debt TEXT,
        contract_amount TEXT,
        pre_pay TEXT,
        total_paid_amount TEXT,
        payment_date INTEGER,
        balance_amount TEXT,
        current_balance_amount TEXT,
        overdue_amount TEXT,
        partner TEXT,
        partner_branch_id INTEGER,
        partner_branch TEXT,
        underwriter TEXT,
        overdue_stage TEXT,
        overdue_time INTEGER,
        last_payment_time TEXT,
        is_debtor INTEGER,
        is_ended INTEGER,
        contract_status TEXT,
        pinfl TEXT,
        passport_seria TEXT,
        full_name TEXT,
        first_name TEXT,
        last_name TEXT,
        middle_name TEXT,
        sex INTEGER,
        birth_date TEXT,
        work_place TEXT,
        city_code INTEGER,
        address TEXT,
        type TEXT
      )
    ''');
  }

  Future<void> insertDataModel(DataModel model, String type) async {
    final db = await instance.database;
    final data = model.toJson();
    data['type'] = type;

    int newMyId = model.id! + 1;
    if (type == "is_accepted") {
      newMyId = model.id! + 2;
    } else if (type == "is_no_accepted") {
      newMyId = model.id! + 3;
    }
    data["my_id"] = newMyId;

    await db.insert(
      'districts',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearDataModels(String type) async {
    final db = await instance.database;
    await db.delete('districts', where: 'type = ?', whereArgs: [type]);
  }

  Future<List<DataModel>> fetchDataModels(String type) async {
    final db = await instance.database;
    final result = await db.query(
      'districts',
      where: 'type = ?',
      whereArgs: [type],
    );

    return result.map((json) => DataModel.fromJson(json)).toList();
  }
}

class DatabaseHelperThree {
  static final DatabaseHelperThree instance = DatabaseHelperThree._init();
  static Database? _database;

  DatabaseHelperThree._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('form_local.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  void checkDatabase() async {
    final allData = await fetchAllForms();
    for (var form in allData) {
      print('ID: ${form.id}, Images: ${form.images.join(", ")}');
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE form_local (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        images TEXT, 
        commentary TEXT,
        latitude REAL,
        longitude REAL,
        eventDate TEXT,
        submittedAt TEXT,
        isFailed INTEGER DEFAULT 0 ,
        phone TEXT ,
        name TEXT ,
        user_name TEXT 

      )
    ''');
  }

  Future<int> insertForm(FormlocalModel form) async {
    final db = await instance.database;
    return await db.insert(
      'form_local',
      form.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FormlocalModel>> fetchAllForms() async {
    final db = await instance.database;
    final result = await db.query('form_local');

    return result.map((json) => FormlocalModel.fromJson(json)).toList();
  }

  Future<List<FormlocalModel>> fetchFormsOffline() async {
    final db = await instance.database;
    final result = await db.query(
      'form_local',
      where: 'isfailed = ?',
      whereArgs: [0],
    );

    return result.map((json) => FormlocalModel.fromJson(json)).toList();
  }

  Future<int> getFormCount() async {
    final db = await instance.database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM form_local');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<FormlocalModel?> getFormById(int id) async {
    final db = await instance.database;
    final result = await db.query(
      'form_local',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return FormlocalModel.fromJson(result.first);
    }
    return null;
  }

  Future<int> deleteForm(int id) async {
    final db = await instance.database;
    return await db.delete('form_local', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllForms() async {
    final db = await instance.database;
    await db.delete('form_local');
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<int> updateForm(FormlocalModel form) async {
    final db = await instance.database;
    return await db.update(
      'form_local',
      form.toJson(),
      where: 'id = ?',
      whereArgs: [form.id],
    );
  }

  // Get forms that haven't been sent yet (isFailed = 0)
  Future<List<FormlocalModel>> queryNotSentFormsLocal() async {
    final db = await instance.database;
    final result = await db.query(
      'form_local',
      where: 'isFailed = ?',
      whereArgs: [0],
    );

    return result.map((json) => FormlocalModel.fromJson(json)).toList();
  }
}

class TaskTranslation {
  final String taskTypeName;
  final String locale;
  final String description;

  TaskTranslation({
    required this.taskTypeName,
    required this.locale,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'task_type_name': taskTypeName,
      'locale': locale,
      'description': description,
    };
  }

  factory TaskTranslation.fromMap(Map<String, dynamic> map) {
    return TaskTranslation(
      taskTypeName: map['task_type_name'] ?? '',
      locale: map['locale'] ?? '',
      description: map['description'] ?? '',
    );
  }
}

class DatabaseStatusHelper {
  static final DatabaseStatusHelper instance = DatabaseStatusHelper._init();
  static Database? _database;

  DatabaseStatusHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('task_translations.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Create table
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE task_translations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_type_name TEXT,
        locale TEXT,
        description TEXT
      )
    ''');
  }

  Future<void> insertTaskTranslationsFromApi(List<dynamic> results) async {
    final db = await instance.database;

    await clearTranslations();

    for (final task in results) {
      final name = task['name'];
      final translations = task['translations'] as List<dynamic>;

      for (final translation in translations) {
        final locale = translation['locale'];
        final description = translation['description'];

        await db.insert('task_translations', {
          'task_type_name': name,
          'locale': locale,
          'description': description,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
  }

  // Insert all translations from API result
  // Future<void> insertTaskTranslationsFromApi(List<dynamic> results) async {
  //   final db = await instance.database;
  //
  //   for (final task in results) {
  //     final name = task['name'];
  //     final translations = task['translations'] as List<dynamic>;
  //
  //     for (final translation in translations) {
  //       final locale = translation['locale'];
  //       final description = translation['description'];
  //
  //       await db.insert(
  //         'task_translations',
  //         {
  //           'task_type_name': name,
  //           'locale': locale,
  //           'description': description,
  //         },
  //         conflictAlgorithm: ConflictAlgorithm.replace,
  //       );
  //     }
  //   }
  // }

  // Fetch all translations
  Future<List<TaskTranslation>> fetchTranslations() async {
    final db = await instance.database;
    final result = await db.query('task_translations');

    return result.map((e) => TaskTranslation.fromMap(e)).toList();
  }

  // Fetch translations filtered by locale
  Future<List<TaskTranslation>> fetchTranslationsByLocale(String locale) async {
    final db = await instance.database;
    final result = await db.query(
      'task_translations',
      where: 'locale = ?',
      whereArgs: [locale],
    );

    return result.map((e) => TaskTranslation.fromMap(e)).toList();
  }

  // Clear all data
  Future<void> clearTranslations() async {
    final db = await instance.database;
    await db.delete('task_translations');
  }

  // Close database
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}

// Check files database helper
class DatabaseHelperCheckFiles {
  static final DatabaseHelperCheckFiles instance =
      DatabaseHelperCheckFiles._init();
  static Database? _database;

  DatabaseHelperCheckFiles._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('check_files.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE check_files (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_id INTEGER NOT NULL,
        contract_id INTEGER NOT NULL,
        payment_date TEXT NOT NULL,
        image_path TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_synced INTEGER DEFAULT 0
      )
    ''');
  }

  Future<int> insertCheckFile(Map<String, dynamic> checkFile) async {
    final db = await instance.database;
    return await db.insert(
      'check_files',
      checkFile,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> fetchUnsyncedCheckFiles() async {
    final db = await instance.database;
    return await db.query(
      'check_files',
      where: 'is_synced = ?',
      whereArgs: [0],
    );
  }

  Future<int> markAsSynced(int id) async {
    final db = await instance.database;
    return await db.update(
      'check_files',
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteCheckFile(int id) async {
    final db = await instance.database;
    return await db.delete('check_files', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}

// Database helper for saved audio files
class DatabaseHelperFour {
  static final DatabaseHelperFour instance = DatabaseHelperFour._init();
  static Database? _database;

  DatabaseHelperFour._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('saved_audios.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE saved_audios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        file_path TEXT NOT NULL,
        file_name TEXT NOT NULL,
        client_id INTEGER NOT NULL,
        client_name TEXT NOT NULL,
        file_size INTEGER NOT NULL,
        file_extension TEXT NOT NULL,
        created_at TEXT NOT NULL,
        status INTEGER DEFAULT 0,
        uploaded_at TEXT
      )
    ''');
  }

  // Insert new audio file
  Future<int> insertAudio(Map<String, dynamic> audio) async {
    final db = await instance.database;
    return await db.insert('saved_audios', audio);
  }

  // Get all saved audio files
  Future<List<Map<String, dynamic>>> fetchAllAudios() async {
    final db = await instance.database;
    return await db.query('saved_audios', orderBy: 'created_at DESC');
  }

  // Get audio files by status (0 = not uploaded, 1 = uploaded)
  Future<List<Map<String, dynamic>>> fetchAudiosByStatus(int status) async {
    final db = await instance.database;
    return await db.query(
      'saved_audios',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'created_at DESC',
    );
  }

  // Get audio files by client ID
  Future<List<Map<String, dynamic>>> fetchAudiosByClientId(int clientId) async {
    final db = await instance.database;
    return await db.query(
      'saved_audios',
      where: 'client_id = ?',
      whereArgs: [clientId],
      orderBy: 'created_at DESC',
    );
  }

  // Update audio status after upload
  Future<int> updateAudioStatus(int id, int status) async {
    final db = await instance.database;
    return await db.update(
      'saved_audios',
      {'status': status, 'uploaded_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete audio record
  Future<int> deleteAudio(int id) async {
    final db = await instance.database;
    return await db.delete('saved_audios', where: 'id = ?', whereArgs: [id]);
  }

  // Delete uploaded audios (status = 1)
  Future<int> deleteUploadedAudios() async {
    final db = await instance.database;
    return await db.delete('saved_audios', where: 'status = ?', whereArgs: [1]);
  }

  // Delete audio record by file path
  Future<int> deleteAudioByPath(String filePath) async {
    final db = await instance.database;
    return await db.delete(
      'saved_audios',
      where: 'file_path = ?',
      whereArgs: [filePath],
    );
  }

  // Get unuploaded audio files (status = 0)
  Future<List<Map<String, dynamic>>> getUnuploadedAudios() async {
    final db = await instance.database;
    return await db.query(
      'saved_audios',
      where: 'status = ?',
      whereArgs: [0],
      orderBy: 'created_at DESC',
    );
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}

// Database helper for Tree Actions feature
// Stores user selections from 5 Excel sheet types
class DatabaseHelperTreeActions {
  static final DatabaseHelperTreeActions instance =
      DatabaseHelperTreeActions._init();
  static Database? _database;

  DatabaseHelperTreeActions._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tree_actions.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tree_action_selections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_id INTEGER NOT NULL,
        contract_id INTEGER,
        contract_number TEXT,
        company_id INTEGER,
        sheet_type INTEGER NOT NULL,
        level1_id TEXT,
        level1_name TEXT,
        level2_id TEXT,
        level2_name TEXT,
        level3_id TEXT,
        level3_name TEXT,
        note TEXT,
        comment TEXT,
        latitude REAL,
        longitude REAL,
        file_paths TEXT,
        selected_address_id TEXT,
        selected_address_name TEXT,
        notification_type_id TEXT,
        notification_type_name TEXT,
        promise_date TEXT,
        extra_phone_numbers TEXT,
        created_at TEXT NOT NULL,
        is_synced INTEGER DEFAULT 0
      )
    ''');

    // Index for faster queries by client
    await db.execute('''
      CREATE INDEX idx_tree_actions_client ON tree_action_selections(client_id)
    ''');
    // Index for sync status queries
    await db.execute('''
      CREATE INDEX idx_tree_actions_sync ON tree_action_selections(is_synced)
    ''');
  }

  /// Check if a column exists in a table
  Future<bool> _columnExists(
    Database db,
    String tableName,
    String columnName,
  ) async {
    final result = await db.rawQuery('PRAGMA table_info($tableName)');
    for (var column in result) {
      if (column['name'] == columnName) {
        return true;
      }
    }
    return false;
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    try {
      if (oldVersion < 2) {
        // Add promise_date and extra_phone_numbers columns
        try {
          if (!await _columnExists(db, 'tree_action_selections', 'promise_date')) {
            await db.execute(
              'ALTER TABLE tree_action_selections ADD COLUMN promise_date TEXT',
            );
          }
        } catch (e) {
          print('⚠️ TreeActions DB migration (promise_date): $e');
        }
        try {
          if (!await _columnExists(
            db,
            'tree_action_selections',
            'extra_phone_numbers',
          )) {
            await db.execute(
              'ALTER TABLE tree_action_selections ADD COLUMN extra_phone_numbers TEXT',
            );
          }
        } catch (e) {
          print('⚠️ TreeActions DB migration (extra_phone_numbers): $e');
        }
      }
      if (oldVersion < 3) {
        // Add company_id column
        try {
          if (!await _columnExists(db, 'tree_action_selections', 'company_id')) {
            await db.execute(
              'ALTER TABLE tree_action_selections ADD COLUMN company_id INTEGER',
            );
          }
        } catch (e) {
          print('⚠️ TreeActions DB migration (company_id): $e');
        }
      }
      if (oldVersion < 4) {
        // Add contract_number column
        try {
          if (!await _columnExists(
            db,
            'tree_action_selections',
            'contract_number',
          )) {
            await db.execute(
              'ALTER TABLE tree_action_selections ADD COLUMN contract_number TEXT',
            );
          }
        } catch (e) {
          print('⚠️ TreeActions DB migration (contract_number): $e');
        }
      }
    } catch (e) {
      print('❌ TreeActions DB upgrade error: $e');
      // Continue with existing schema if migration fails
    }
  }

  // Insert new selection
  Future<int> insertSelection(TreeActionSelection selection) async {
    final db = await instance.database;
    return await db.insert(
      'tree_action_selections',
      selection.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Fetch all unsynced selections
  Future<List<TreeActionSelection>> fetchUnsyncedSelections() async {
    final db = await instance.database;
    final result = await db.query(
      'tree_action_selections',
      where: 'is_synced = ?',
      whereArgs: [0],
      orderBy: 'created_at DESC',
    );

    final List<TreeActionSelection> selections = [];
    for (final json in result) {
      try {
        selections.add(TreeActionSelection.fromJson(json));
      } catch (e) {
        print('❌ Error parsing TreeActionSelection: $e');
        print('   Raw data: $json');
      }
    }
    return selections;
  }

  // Fetch selections by client ID
  Future<List<TreeActionSelection>> fetchByClientId(int clientId) async {
    final db = await instance.database;
    final result = await db.query(
      'tree_action_selections',
      where: 'client_id = ?',
      whereArgs: [clientId],
      orderBy: 'created_at DESC',
    );
    return result.map((json) => TreeActionSelection.fromJson(json)).toList();
  }

  // Fetch all selections
  Future<List<TreeActionSelection>> fetchAllSelections() async {
    final db = await instance.database;
    final result = await db.query(
      'tree_action_selections',
      orderBy: 'created_at DESC',
    );
    return result.map((json) => TreeActionSelection.fromJson(json)).toList();
  }

  // Mark selection as synced
  Future<int> markAsSynced(int id) async {
    final db = await instance.database;
    return await db.update(
      'tree_action_selections',
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete selection
  Future<int> deleteSelection(int id) async {
    final db = await instance.database;
    return await db.delete(
      'tree_action_selections',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get count of unsynced selections
  Future<int> getUnsyncedCount() async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM tree_action_selections WHERE is_synced = 0',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Clear all selections
  Future<void> clearAllSelections() async {
    final db = await instance.database;
    await db.delete('tree_action_selections');
  }

  // Close database
  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
