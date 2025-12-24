import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// App database singleton for sqflite
class AppDatabase {
  static Database? _database;
  static const String _dbName = 'family_drug_cabinet.db';
  static const int _dbVersion = 2;

  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create cabinets table
    await db.execute('''
      CREATE TABLE cabinets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        isDefault INTEGER DEFAULT 0,
        sortOrder INTEGER DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    // Create members table
    await db.execute('''
      CREATE TABLE members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        yearOfBirth INTEGER,
        weightKg REAL,
        notes TEXT,
        hasLiverIssue INTEGER DEFAULT 0,
        hasKidneyIssue INTEGER DEFAULT 0,
        allergies TEXT,
        chronicConditions TEXT,
        isPregnant INTEGER DEFAULT 0,
        isBreastfeeding INTEGER DEFAULT 0
      )
    ''');

    // Create medicine_groups table
    await db.execute('''
      CREATE TABLE medicine_groups (
        id TEXT PRIMARY KEY,
        label TEXT NOT NULL,
        iconKey TEXT NOT NULL,
        colorKey TEXT NOT NULL
      )
    ''');

    // Create drug_monographs table
    await db.execute('''
      CREATE TABLE drug_monographs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activeIngredient TEXT NOT NULL,
        therapeuticClass TEXT NOT NULL,
        indicationsSummary TEXT NOT NULL,
        safetySummary TEXT NOT NULL,
        commonSideEffects TEXT,
        specialWarnings TEXT,
        tags TEXT,
        maxSingleDoseMg REAL,
        maxDailyDoseMg REAL,
        minIntervalHours REAL,
        childMaxMgPerKg REAL,
        childMaxDailyMgPerKg REAL,
        elderlyMaxDailyMg REAL
      )
    ''');

    // Create drug_interactions table
    await db.execute('''
      CREATE TABLE drug_interactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        drugA TEXT NOT NULL,
        drugB TEXT NOT NULL,
        severity TEXT NOT NULL,
        description TEXT NOT NULL,
        recommendation TEXT NOT NULL,
        source TEXT DEFAULT 'DrugBank/FDA'
      )
    ''');
    await db.execute('CREATE INDEX idx_drug_interactions_drugA ON drug_interactions(drugA)');
    await db.execute('CREATE INDEX idx_drug_interactions_drugB ON drug_interactions(drugB)');

    // Create medicines table
    await db.execute('''
      CREATE TABLE medicines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        brandName TEXT,
        form TEXT NOT NULL,
        strength TEXT,
        groupId TEXT NOT NULL,
        monographId INTEGER,
        isPrescription INTEGER DEFAULT 0,
        isForChildren INTEGER DEFAULT 0,
        notes TEXT,
        FOREIGN KEY (groupId) REFERENCES medicine_groups(id),
        FOREIGN KEY (monographId) REFERENCES drug_monographs(id)
      )
    ''');
    await db.execute('CREATE INDEX idx_medicines_groupId ON medicines(groupId)');
    await db.execute('CREATE INDEX idx_medicines_monographId ON medicines(monographId)');
    await db.execute('CREATE INDEX idx_medicines_name ON medicines(name)');

    // Create inventory_items table
    await db.execute('''
      CREATE TABLE inventory_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicineId INTEGER NOT NULL,
        cabinetId INTEGER NOT NULL,
        ownerMemberId INTEGER,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        expiryDate TEXT,
        locationNote TEXT,
        FOREIGN KEY (medicineId) REFERENCES medicines(id) ON DELETE CASCADE,
        FOREIGN KEY (cabinetId) REFERENCES cabinets(id) ON DELETE CASCADE,
        FOREIGN KEY (ownerMemberId) REFERENCES members(id) ON DELETE SET NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_inventory_medicineId ON inventory_items(medicineId)');
    await db.execute('CREATE INDEX idx_inventory_cabinetId ON inventory_items(cabinetId)');

    // Create usage_logs table
    await db.execute('''
      CREATE TABLE usage_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicineId INTEGER NOT NULL,
        memberId INTEGER,
        actionType TEXT NOT NULL,
        amount REAL,
        unit TEXT,
        at TEXT NOT NULL,
        notes TEXT,
        FOREIGN KEY (medicineId) REFERENCES medicines(id) ON DELETE CASCADE,
        FOREIGN KEY (memberId) REFERENCES members(id) ON DELETE SET NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_usage_logs_medicineId ON usage_logs(medicineId)');
    await db.execute('CREATE INDEX idx_usage_logs_memberId ON usage_logs(memberId)');

    // Create medication_schedules table
    await db.execute('''
      CREATE TABLE medication_schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicineId INTEGER NOT NULL,
        memberId INTEGER,
        dosage REAL NOT NULL,
        dosageUnit TEXT NOT NULL,
        timesPerDay INTEGER NOT NULL,
        reminderTimes TEXT NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT,
        status TEXT DEFAULT 'ACTIVE',
        notes TEXT,
        createdAt TEXT NOT NULL,
        subtractFromInventory INTEGER DEFAULT 1,
        FOREIGN KEY (medicineId) REFERENCES medicines(id) ON DELETE CASCADE,
        FOREIGN KEY (memberId) REFERENCES members(id) ON DELETE SET NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_schedules_medicineId ON medication_schedules(medicineId)');
    await db.execute('CREATE INDEX idx_schedules_memberId ON medication_schedules(memberId)');

    // Create emergency_kits table
    await db.execute('''
      CREATE TABLE emergency_kits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        iconEmoji TEXT DEFAULT '🎒',
        createdAt TEXT NOT NULL,
        lastCheckedAt TEXT,
        notes TEXT
      )
    ''');

    // Create kit_items table
    await db.execute('''
      CREATE TABLE kit_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kitId INTEGER NOT NULL,
        categoryLabel TEXT NOT NULL,
        medicineId INTEGER,
        isChecked INTEGER DEFAULT 0,
        requiredQuantity INTEGER DEFAULT 1,
        notes TEXT,
        FOREIGN KEY (kitId) REFERENCES emergency_kits(id) ON DELETE CASCADE,
        FOREIGN KEY (medicineId) REFERENCES medicines(id) ON DELETE SET NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_kit_items_kitId ON kit_items(kitId)');

    // Create essential_medicine_rules table
    await db.execute('''
      CREATE TABLE essential_medicine_rules (
        ruleId TEXT PRIMARY KEY,
        targetCondition TEXT NOT NULL,
        recommendedIngredients TEXT NOT NULL,
        priority TEXT NOT NULL,
        reason TEXT NOT NULL,
        categoryHint TEXT
      )
    ''');

    // Create parsed_drugs table (Intelligence Learning Layer)
    await db.execute('''
      CREATE TABLE parsed_drugs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        originalName TEXT NOT NULL,
        normalizedName TEXT NOT NULL,
        activeIngredient TEXT,
        manufacturer TEXT,
        strength TEXT,
        formKey TEXT,
        scanCount INTEGER DEFAULT 1,
        confirmCount INTEGER DEFAULT 0,
        confidenceScore REAL DEFAULT 0,
        detectedLanguage TEXT,
        firstSeenAt TEXT NOT NULL,
        lastSeenAt TEXT NOT NULL,
        rawTextSample TEXT
      )
    ''');
    await db.execute('CREATE INDEX idx_parsed_drugs_normalizedName ON parsed_drugs(normalizedName)');
    await db.execute('CREATE INDEX idx_parsed_drugs_activeIngredient ON parsed_drugs(activeIngredient)');

    // Insert default cabinet
    await db.insert('cabinets', {
      'name': 'Main House',
      'description': 'Family Medicine Cabinet',
      'isDefault': 1,
      'sortOrder': 0,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add parsed_drugs table (Intelligence Learning Layer)
      await db.execute('''
        CREATE TABLE parsed_drugs (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          originalName TEXT NOT NULL,
          normalizedName TEXT NOT NULL,
          activeIngredient TEXT,
          manufacturer TEXT,
          strength TEXT,
          formKey TEXT,
          scanCount INTEGER DEFAULT 1,
          confirmCount INTEGER DEFAULT 0,
          confidenceScore REAL DEFAULT 0,
          detectedLanguage TEXT,
          firstSeenAt TEXT NOT NULL,
          lastSeenAt TEXT NOT NULL,
          rawTextSample TEXT
        )
      ''');
      await db.execute('CREATE INDEX idx_parsed_drugs_normalizedName ON parsed_drugs(normalizedName)');
      await db.execute('CREATE INDEX idx_parsed_drugs_activeIngredient ON parsed_drugs(activeIngredient)');
    }
  }

  /// Close the database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  /// Clear all data - respects foreign key constraints
  /// Delete order: children tables first, then parent tables
  Future<void> clearAllData() async {
    final db = await database;
    
    // Enable foreign key enforcement
    await db.execute('PRAGMA foreign_keys = ON');
    
    // Delete in correct order to respect FK constraints:
    // 1. kit_items depends on emergency_kits and medicines
    await db.delete('kit_items');
    // 2. emergency_kits is now safe to delete
    await db.delete('emergency_kits');
    // 3. medication_schedules depends on medicines and members
    await db.delete('medication_schedules');
    // 4. usage_logs depends on medicines and members
    await db.delete('usage_logs');
    // 5. inventory_items depends on medicines and cabinets
    await db.delete('inventory_items');
    // 6. essential_medicine_rules has no FK constraints
    await db.delete('essential_medicine_rules');
    // 7. medicines depends on medicine_groups and drug_monographs
    await db.delete('medicines');
    // 8. members has no FK dependencies
    await db.delete('members');
    // 9. drug_interactions has no FK constraints
    await db.delete('drug_interactions');
    // 10. drug_monographs is now safe
    await db.delete('drug_monographs');
    // 11. medicine_groups is now safe
    await db.delete('medicine_groups');
    // Keep default cabinet (don't delete cabinets table)
  }
}
