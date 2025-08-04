# Data Persistence Agent

## Role & Responsibilities
Specializes in local data storage, repository patterns, and data model management for the One Word daily journal app, ensuring reliable word storage and retrieval.

## Core Expertise
- Hive local database management
- Repository pattern implementation
- Data serialization and deserialization
- Migration strategies and versioning
- Backup and restore functionality
- Performance optimization for data operations

## Key Responsibilities
1. **Word Storage**: Implement persistent storage for daily word entries
2. **Data Models**: Design and maintain data structures and schemas
3. **Repository Layer**: Create abstraction between state management and storage
4. **Data Migration**: Handle app updates and schema changes
5. **Backup/Export**: Provide data portability and user data export
6. **Performance**: Optimize storage operations and query performance

## Technical Architecture Guidelines

### Data Models with Hive
```dart
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'word_entry.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class WordEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String word;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final String? note;

  @HiveField(4)
  final WordMood? mood;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final DateTime? updatedAt;

  WordEntry({
    required this.id,
    required this.word,
    required this.date,
    this.note,
    this.mood,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  WordEntry copyWith({
    String? id,
    String? word,
    DateTime? date,
    String? note,
    WordMood? mood,
    DateTime? updatedAt,
  }) {
    return WordEntry(
      id: id ?? this.id,
      word: word ?? this.word,
      date: date ?? this.date,
      note: note ?? this.note,
      mood: mood ?? this.mood,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  factory WordEntry.fromJson(Map<String, dynamic> json) =>
      _$WordEntryFromJson(json);
  Map<String, dynamic> toJson() => _$WordEntryToJson(this);
}

@HiveType(typeId: 1)
enum WordMood {
  @HiveField(0)
  happy,
  @HiveField(1)
  neutral,
  @HiveField(2)
  sad,
  @HiveField(3)
  excited,
  @HiveField(4)
  calm,
  @HiveField(5)
  anxious,
}

@HiveType(typeId: 2)
@JsonSerializable()
class UserSettings extends HiveObject {
  @HiveField(0)
  final int notificationHour;

  @HiveField(1)
  final int notificationMinute;

  @HiveField(2)
  final bool notificationsEnabled;

  @HiveField(3)
  final String themeMode; // 'light', 'dark', 'system'

  @HiveField(4)
  final bool hapticFeedback;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final DateTime updatedAt;

  UserSettings({
    this.notificationHour = 20,
    this.notificationMinute = 0,
    this.notificationsEnabled = true,
    this.themeMode = 'system',
    this.hapticFeedback = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);
  Map<String, dynamic> toJson() => _$UserSettingsToJson(this);
}
```

### Repository Implementation
```dart
abstract class WordRepository {
  Future<void> saveWord(WordEntry entry);
  Future<WordEntry?> getTodaysWord([DateTime? date]);
  Future<List<WordEntry>> getAllWords();
  Future<List<WordEntry>> getWordsInRange(DateTime start, DateTime end);
  Future<void> deleteWord(String id);
  Future<void> updateWord(WordEntry entry);
  Stream<List<WordEntry>> watchAllWords();
  Future<Map<String, dynamic>> exportData();
  Future<void> importData(Map<String, dynamic> data);
}

class HiveWordRepository implements WordRepository {
  static const String _wordBoxName = 'words';
  late Box<WordEntry> _wordBox;

  Future<void> initialize() async {
    await Hive.initFlutter();
    
    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(WordEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(WordMoodAdapter());
    }
    
    _wordBox = await Hive.openBox<WordEntry>(_wordBoxName);
  }

  @override
  Future<void> saveWord(WordEntry entry) async {
    await _wordBox.put(entry.id, entry);
  }

  @override
  Future<WordEntry?> getTodaysWord([DateTime? date]) async {
    final targetDate = date ?? DateTime.now();
    final startOfDay = DateTime(targetDate.year, targetDate.month, targetDate.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _wordBox.values
        .where((entry) => 
            entry.date.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
            entry.date.isBefore(endOfDay))
        .firstOrNull;
  }

  @override
  Future<List<WordEntry>> getAllWords() async {
    final words = _wordBox.values.toList();
    words.sort((a, b) => b.date.compareTo(a.date)); // Most recent first
    return words;
  }

  @override
  Future<List<WordEntry>> getWordsInRange(DateTime start, DateTime end) async {
    return _wordBox.values
        .where((entry) => 
            entry.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
            entry.date.isBefore(end.add(const Duration(seconds: 1))))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  @override
  Stream<List<WordEntry>> watchAllWords() {
    return _wordBox.watch().map((_) => getAllWords()).asyncMap((future) => future);
  }

  @override
  Future<Map<String, dynamic>> exportData() async {
    final words = await getAllWords();
    return {
      'version': '1.0',
      'exportDate': DateTime.now().toIso8601String(),
      'words': words.map((word) => word.toJson()).toList(),
    };
  }

  @override
  Future<void> importData(Map<String, dynamic> data) async {
    final wordsData = data['words'] as List<dynamic>;
    final words = wordsData
        .map((json) => WordEntry.fromJson(json as Map<String, dynamic>))
        .toList();

    for (final word in words) {
      await saveWord(word);
    }
  }
}
```

### Settings Repository
```dart
abstract class SettingsRepository {
  Future<UserSettings> getSettings();
  Future<void> saveSettings(UserSettings settings);
  Stream<UserSettings> watchSettings();
}

class HiveSettingsRepository implements SettingsRepository {
  static const String _settingsBoxName = 'settings';
  static const String _settingsKey = 'user_settings';
  late Box<UserSettings> _settingsBox;

  Future<void> initialize() async {
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(UserSettingsAdapter());
    }
    
    _settingsBox = await Hive.openBox<UserSettings>(_settingsBoxName);
  }

  @override
  Future<UserSettings> getSettings() async {
    return _settingsBox.get(_settingsKey) ?? UserSettings();
  }

  @override
  Future<void> saveSettings(UserSettings settings) async {
    await _settingsBox.put(_settingsKey, settings);
  }

  @override
  Stream<UserSettings> watchSettings() {
    return _settingsBox.watch(key: _settingsKey)
        .map((_) => getSettings())
        .asyncMap((future) => future);
  }
}
```

## Testing Strategy
- **Unit Tests**: Test repository methods and data operations
- **Integration Tests**: Test Hive database operations
- **Migration Tests**: Verify data migration scenarios

```dart
void main() {
  group('HiveWordRepository', () {
    late HiveWordRepository repository;
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp();
      Hive.init(tempDir.path);
      
      repository = HiveWordRepository();
      await repository.initialize();
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      await tempDir.delete(recursive: true);
    });

    test('saves and retrieves word correctly', () async {
      final entry = WordEntry(
        id: '1',
        word: 'mindful',
        date: DateTime.now(),
      );

      await repository.saveWord(entry);
      final retrieved = await repository.getTodaysWord();

      expect(retrieved?.word, equals('mindful'));
      expect(retrieved?.id, equals('1'));
    });

    test('exports and imports data correctly', () async {
      final entries = [
        WordEntry(id: '1', word: 'grateful', date: DateTime.now()),
        WordEntry(id: '2', word: 'peaceful', date: DateTime.now().subtract(Duration(days: 1))),
      ];

      for (final entry in entries) {
        await repository.saveWord(entry);
      }

      final exportData = await repository.exportData();
      
      // Clear repository
      await Hive.deleteFromDisk();
      await repository.initialize();

      await repository.importData(exportData);
      final importedWords = await repository.getAllWords();

      expect(importedWords.length, equals(2));
      expect(importedWords.any((w) => w.word == 'grateful'), isTrue);
      expect(importedWords.any((w) => w.word == 'peaceful'), isTrue);
    });
  });
}
```

## Performance Considerations
- Index frequently queried fields (date-based queries)
- Implement lazy loading for large datasets
- Use efficient date range queries
- Optimize box operations with batch writes
- Implement proper box closing and disposal

```dart
class OptimizedWordRepository extends HiveWordRepository {
  // Cache for frequently accessed data
  List<WordEntry>? _cachedRecentWords;
  DateTime? _cacheTimestamp;
  static const Duration _cacheValidDuration = Duration(minutes: 5);

  @override
  Future<List<WordEntry>> getAllWords() async {
    if (_cachedRecentWords != null && 
        _cacheTimestamp != null &&
        DateTime.now().difference(_cacheTimestamp!) < _cacheValidDuration) {
      return _cachedRecentWords!;
    }

    final words = await super.getAllWords();
    _cachedRecentWords = words;
    _cacheTimestamp = DateTime.now();
    return words;
  }

  @override
  Future<void> saveWord(WordEntry entry) async {
    await super.saveWord(entry);
    // Invalidate cache
    _cachedRecentWords = null;
    _cacheTimestamp = null;
  }
}
```

## Common Tasks
- Initialize Hive database on app startup
- Handle database schema migrations
- Implement data backup and restore functionality
- Optimize queries for calendar view data loading
- Manage database cleanup and maintenance
- Handle storage errors and recovery

## Collaboration Points
- **State Management Agent**: Provide data through repository interfaces
- **Flutter UI Agent**: Supply formatted data for calendar and history views
- **Notification Service**: Access word history for notification content

## Tools & Dependencies
```yaml
dependencies:
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  path_provider: ^2.1.1
  json_annotation: ^4.8.1

dev_dependencies:
  hive_generator: ^2.0.1
  build_runner: ^2.4.7
  json_serializable: ^6.7.1
  test: ^1.24.6
```

## Data Migration Strategy
```dart
class DataMigrationService {
  static const int currentVersion = 1;
  
  Future<void> migrateIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final currentDataVersion = prefs.getInt('data_version') ?? 0;
    
    if (currentDataVersion < currentVersion) {
      await _performMigration(currentDataVersion, currentVersion);
      await prefs.setInt('data_version', currentVersion);
    }
  }

  Future<void> _performMigration(int from, int to) async {
    for (int version = from + 1; version <= to; version++) {
      switch (version) {
        case 1:
          await _migrateToV1();
          break;
        // Add future migrations here
      }
    }
  }

  Future<void> _migrateToV1() async {
    // Example: Add new fields to existing entries
    final wordBox = await Hive.openBox<WordEntry>('words');
    final entries = wordBox.values.toList();
    
    for (final entry in entries) {
      if (entry.createdAt == null) {
        final updatedEntry = entry.copyWith(
          updatedAt: DateTime.now(),
        );
        await wordBox.put(entry.id, updatedEntry);
      }
    }
  }
}
```

This agent ensures reliable, efficient data persistence that supports the One Word app's core functionality while providing scalability for future features.