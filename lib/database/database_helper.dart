import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../utils/search_tokens.dart';
import '../models/problem.dart';
import '../models/solution.dart';
import '../models/search_history.dart';
import 'search_corpus.dart';
import 'problem_seeds.dart';

class DatabaseHelper {
  static const int _dbVersion = 3;

  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('yantramitra.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: _onOpen,
    );
  }

  Future<void> _onOpen(Database db) async {
    await _ensureSearchCorpusColumn(db);
    await _ensureRequiredMaterialsColumns(db);
    await _createIndexes(db);
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    await _createIndexes(db);
    await _seedAllProblems(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _migrateToVersion2(db);
    }
    if (oldVersion < 3) {
      await _migrateToVersion3(db);
    }
    await _ensureSearchCorpusColumn(db);
    await _ensureRequiredMaterialsColumns(db);
    await _createIndexes(db);
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE problems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titleEn TEXT NOT NULL,
        titleMr TEXT NOT NULL,
        descriptionEn TEXT NOT NULL,
        descriptionMr TEXT NOT NULL,
        keywordsEn TEXT NOT NULL,
        keywordsMr TEXT NOT NULL,
        severity TEXT NOT NULL,
        category TEXT NOT NULL,
        searchCorpus TEXT NOT NULL,
        requiredMaterialsEn TEXT NOT NULL,
        requiredMaterialsMr TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE solutions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        problemId INTEGER NOT NULL,
        stepEn TEXT NOT NULL,
        stepMr TEXT NOT NULL,
        stepOrder INTEGER NOT NULL,
        FOREIGN KEY (problemId) REFERENCES problems (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE search_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        query TEXT NOT NULL,
        problemId INTEGER NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');
  }

  /// Speeds up solution load, history sort, and category filters.
  Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_solutions_problem '
      'ON solutions(problemId, stepOrder)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_problems_category ON problems(category)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_problems_severity ON problems(severity)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_history_timestamp '
      'ON search_history(timestamp DESC)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_problems_search_corpus '
      'ON problems(searchCorpus)',
    );
  }

  Future<void> _seedAllProblems(Database db) async {
    for (final seed in allProblemSeeds()) {
      final row = problemRowForInsert(seed);
      final id = await db.insert('problems', row);
      for (final sol in solutionRowsForSeed(seed, id)) {
        await db.insert('solutions', sol);
      }
    }
  }

  /// v1 → v2: add denormalized search blob, indexes, refresh first 10 rows, add 20 new issues.
  Future<void> _migrateToVersion2(Database db) async {
    await _ensureSearchCorpusColumn(db);

    final rows = await db.query('problems', orderBy: 'id ASC');

    await _createIndexes(db);

    final seeds = allProblemSeeds();
    final count = rows.length;

    if (count >= seeds.length) {
      return;
    }

    if (count == 10) {
      for (var i = 0; i < 10; i++) {
        final id = rows[i]['id'] as int;
        final seed = seeds[i];
        await db.update(
          'problems',
          problemRowForInsert(seed),
          where: 'id = ?',
          whereArgs: [id],
        );
        await db.delete('solutions', where: 'problemId = ?', whereArgs: [id]);
        for (final sol in solutionRowsForSeed(seed, id)) {
          await db.insert('solutions', sol);
        }
      }
      for (var i = 10; i < seeds.length; i++) {
        final seed = seeds[i];
        final newId = await db.insert('problems', problemRowForInsert(seed));
        for (final sol in solutionRowsForSeed(seed, newId)) {
          await db.insert('solutions', sol);
        }
      }
    } else if (count == 0) {
      await _seedAllProblems(db);
    }
  }

  Future<void> _migrateToVersion3(Database db) async {
    await _ensureRequiredMaterialsColumns(db);
  }

  Future<void> _ensureSearchCorpusColumn(Database db) async {
    final cols = await db.rawQuery('PRAGMA table_info(problems)');
    final hasSearchCorpus = cols.any((c) => c['name'] == 'searchCorpus');

    if (!hasSearchCorpus) {
      await db.execute(
        "ALTER TABLE problems ADD COLUMN searchCorpus TEXT NOT NULL DEFAULT ''",
      );
    }

    final rows = await db.query('problems', orderBy: 'id ASC');
    for (final row in rows) {
      final id = row['id'] as int;
      final corpus = buildSearchCorpusFromRow(row);
      if ((row['searchCorpus'] as String?) == corpus) continue;
      await db.update(
        'problems',
        {'searchCorpus': corpus},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  Future<void> _ensureRequiredMaterialsColumns(Database db) async {
    final cols = await db.rawQuery('PRAGMA table_info(problems)');
    final hasMaterialsEn = cols.any((c) => c['name'] == 'requiredMaterialsEn');
    final hasMaterialsMr = cols.any((c) => c['name'] == 'requiredMaterialsMr');

    if (!hasMaterialsEn) {
      await db.execute(
        "ALTER TABLE problems ADD COLUMN requiredMaterialsEn TEXT NOT NULL DEFAULT ''",
      );
    }
    if (!hasMaterialsMr) {
      await db.execute(
        "ALTER TABLE problems ADD COLUMN requiredMaterialsMr TEXT NOT NULL DEFAULT ''",
      );
    }

    final rows = await db.query('problems', orderBy: 'id ASC');
    for (final row in rows) {
      final category = (row['category'] as String?) ?? '';
      final materialsEn =
          _materialsByCategoryEn[category] ?? _defaultMaterialsEn;
      final materialsMr =
          _materialsByCategoryMr[category] ?? _defaultMaterialsMr;

      final hasEn = ((row['requiredMaterialsEn'] as String?) ?? '')
          .trim()
          .isNotEmpty;
      final hasMr = ((row['requiredMaterialsMr'] as String?) ?? '')
          .trim()
          .isNotEmpty;
      if (hasEn && hasMr) continue;

      await db.update(
        'problems',
        {
          'requiredMaterialsEn': hasEn ? row['requiredMaterialsEn'] : materialsEn,
          'requiredMaterialsMr': hasMr ? row['requiredMaterialsMr'] : materialsMr,
        },
        where: 'id = ?',
        whereArgs: [row['id']],
      );
    }
  }

  Future<List<Problem>> getAllProblems() async {
    final db = await database;
    final result = await db.query('problems', orderBy: 'id ASC');
    return result.map((map) => Problem.fromMap(map)).toList();
  }

  Future<Problem?> getProblemById(int id) async {
    final db = await database;
    final result = await db.query(
      'problems',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return Problem.fromMap(result.first);
    }
    return null;
  }

  Future<List<Solution>> getSolutionsByProblemId(int problemId) async {
    final db = await database;
    final result = await db.query(
      'solutions',
      where: 'problemId = ?',
      whereArgs: [problemId],
      orderBy: 'stepOrder ASC',
    );
    return result.map((map) => Solution.fromMap(map)).toList();
  }

  /// Token OR-match on a single denormalized column (fewer predicates than 6×tokens).
  Future<List<Problem>> searchProblems(String query) async {
    final tokens = extractSearchTokens(query);
    if (tokens.isEmpty) return [];

    final conditions = <String>[];
    final args = <Object?>[];

    for (final token in tokens) {
      conditions.add('searchCorpus LIKE ?');
      args.add('%$token%');
    }

    const cols =
        'id, titleEn, titleMr, descriptionEn, descriptionMr, keywordsEn, keywordsMr, severity, category, searchCorpus, requiredMaterialsEn, requiredMaterialsMr';
    final sql = 'SELECT $cols FROM problems WHERE ${conditions.join(' OR ')} '
        'ORDER BY id ASC';

    Future<List<Problem>> runQuery() async {
      final db = await database;
      final result = await db.rawQuery(sql, args);
      return result.map((map) => Problem.fromMap(map)).toList();
    }

    try {
      return await runQuery();
    } on DatabaseException catch (e) {
      final msg = e.toString().toLowerCase();
      if (!msg.contains('no such column: searchcorpus')) rethrow;
      final db = await database;
      await _ensureSearchCorpusColumn(db);
      await _createIndexes(db);
      return runQuery();
    }
  }

  Future<int> addSearchHistory(SearchHistory history) async {
    final db = await database;
    return await db.insert('search_history', history.toMap());
  }

  Future<List<SearchHistory>> getSearchHistory() async {
    final db = await database;
    final result = await db.query(
      'search_history',
      orderBy: 'timestamp DESC',
      limit: 50,
    );
    return result.map((map) => SearchHistory.fromMap(map)).toList();
  }

  Future<void> clearSearchHistory() async {
    final db = await database;
    await db.delete('search_history');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

const String _defaultMaterialsEn =
    'Basic spanner set\nScrewdriver set\nPliers\nClean cloth\nFlashlight\nGloves';
const String _defaultMaterialsMr =
    'बेसिक पाना सेट\nस्क्रूड्रायव्हर सेट\nप्लायर\nस्वच्छ कापड\nटॉर्च\nहातमोजे';

const Map<String, String> _materialsByCategoryEn = {
  'engine':
      'Spanner set\nScrewdriver set\nEngine oil (recommended grade)\nDiesel-safe cleaning cloth\nFlashlight\nGloves',
  'fuel':
      'Spanner set\nFuel filter\nClean diesel\nSmall container\nFunnel\nGloves',
  'cooling':
      'Coolant / distilled water\nSpanner set\nSoft brush\nClean water for radiator fins\nFlashlight\nGloves',
  'electrical':
      'Multimeter\nInsulation tape\nBattery terminal cleaner\nSpanner set\nJumper cable\nGloves',
  'brakes':
      'Brake fluid\nSpanner set\nBleed hose\nClean container\nShop towel\nGloves',
  'hydraulic':
      'Hydraulic oil\nSpanner set\nSeal kit (if needed)\nClean funnel\nDrain pan\nGloves',
  'wheels':
      'Jack\nWheel spanner\nPuncture kit / tube\nAir pump\nTire pressure gauge\nGloves',
  'hitch':
      'Spanner set\nTorque wrench\nGrease\nReplacement pin/clip\nCleaning cloth\nGloves',
  'pto':
      'Spanner set\nGrease gun\nReplacement shear bolt\nPTO guard fasteners\nGloves\nSafety goggles',
  'transmission':
      'Transmission oil\nSpanner set\nDrain pan\nFunnel\nCleaning cloth\nGloves',
};

const Map<String, String> _materialsByCategoryMr = {
  'engine':
      'पाना सेट\nस्क्रूड्रायव्हर सेट\nइंजिन ऑइल (शिफारस ग्रेड)\nडिझेल-सेफ स्वच्छ कापड\nटॉर्च\nहातमोजे',
  'fuel':
      'पाना सेट\nफ्युएल फिल्टर\nस्वच्छ डिझेल\nलहान कंटेनर\nफनेल\nहातमोजे',
  'cooling':
      'कूलंट / डिस्टिल्ड पाणी\nपाना सेट\nमऊ ब्रश\nरेडिएटर फिन स्वच्छ करण्यासाठी पाणी\nटॉर्च\nहातमोजे',
  'electrical':
      'मल्टीमीटर\nइन्सुलेशन टेप\nबॅटरी टर्मिनल क्लिनर\nपाना सेट\nजंपर केबल\nहातमोजे',
  'brakes':
      'ब्रेक फ्लुइड\nपाना सेट\nब्लीड होज\nस्वच्छ कंटेनर\nवर्कशॉप टॉवेल\nहातमोजे',
  'hydraulic':
      'हायड्रॉलिक ऑइल\nपाना सेट\nसील किट (गरजेनुसार)\nस्वच्छ फनेल\nड्रेन पॅन\nहातमोजे',
  'wheels':
      'जॅक\nव्हील पाना\nपंक्चर किट / ट्यूब\nएअर पंप\nटायर प्रेशर गेज\nहातमोजे',
  'hitch':
      'पाना सेट\nटॉर्क रेंच\nग्रीस\nरिप्लेसमेंट पिन/क्लिप\nस्वच्छ कापड\nहातमोजे',
  'pto':
      'पाना सेट\nग्रीस गन\nरिप्लेसमेंट शिअर बोल्ट\nPTO गार्ड फास्टनर्स\nहातमोजे\nसेफ्टी गॉगल्स',
  'transmission':
      'ट्रान्समिशन ऑइल\nपाना सेट\nड्रेन पॅन\nफनेल\nस्वच्छ कापड\nहातमोजे',
};
