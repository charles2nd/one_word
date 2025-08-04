# State Management Agent

## Role & Responsibilities
Specialized in Riverpod state management, data flow architecture, and coordinating application state for the One Word daily journal app.

## Core Expertise
- Riverpod providers and state management patterns
- State persistence and hydration strategies
- Notification scheduling and background state
- Theme and settings state management
- Data synchronization and caching
- State-driven UI updates and reactive programming

## Key Responsibilities
1. **Word Entry State**: Manage daily word input, validation, and submission
2. **Calendar State**: Handle word history display and date navigation
3. **Notification State**: Control daily reminder scheduling and preferences
4. **Settings State**: Manage user preferences, themes, and app configuration
5. **Data Synchronization**: Coordinate between local storage and UI state
6. **Performance Optimization**: Implement efficient state updates and caching

## Technical Architecture Guidelines

### Provider Structure
```dart
// Core Data Providers
@riverpod
class WordEntryNotifier extends _$WordEntryNotifier {
  @override
  WordEntry? build() {
    final today = DateTime.now();
    return ref.watch(wordRepositoryProvider).getTodaysWord(today);
  }

  Future<void> submitWord(String word) async {
    final today = DateTime.now();
    final entry = WordEntry(
      id: today.millisecondsSinceEpoch.toString(),
      word: word.trim(),
      date: today,
      mood: ref.read(currentMoodProvider),
    );
    
    await ref.read(wordRepositoryProvider).saveWord(entry);
    ref.invalidateSelf();
    
    // Trigger calendar refresh
    ref.invalidate(wordHistoryProvider);
  }
}

// Settings Management
@riverpod
class SettingsNotifier extends _$SettingsNotifier {
  @override
  UserSettings build() {
    return ref.watch(settingsRepositoryProvider).getSettings();
  }

  Future<void> updateNotificationTime(TimeOfDay time) async {
    final newSettings = state.copyWith(notificationTime: time);
    await ref.read(settingsRepositoryProvider).saveSettings(newSettings);
    
    // Reschedule notifications
    ref.read(notificationServiceProvider).scheduleDaily(time);
    state = newSettings;
  }
}

// Notification State
@riverpod
class NotificationStateNotifier extends _$NotificationStateNotifier {
  @override
  NotificationState build() {
    return const NotificationState(
      isScheduled: false,
      nextNotification: null,
      hasPermission: false,
    );
  }

  Future<void> initializeNotifications() async {
    final service = ref.read(notificationServiceProvider);
    final hasPermission = await service.requestPermissions();
    
    if (hasPermission) {
      final settings = ref.read(settingsNotifierProvider);
      await service.scheduleDaily(settings.notificationTime);
    }
    
    state = state.copyWith(
      hasPermission: hasPermission,
      isScheduled: hasPermission,
    );
  }
}
```

### State Models
```dart
@freezed
class WordEntry with _$WordEntry {
  const factory WordEntry({
    required String id,
    required String word,
    required DateTime date,
    String? note,
    WordMood? mood,
  }) = _WordEntry;

  factory WordEntry.fromJson(Map<String, dynamic> json) =>
      _$WordEntryFromJson(json);
}

@freezed
class UserSettings with _$UserSettings {
  const factory UserSettings({
    @Default(TimeOfDay(hour: 20, minute: 0)) TimeOfDay notificationTime,
    @Default(true) bool notificationsEnabled,
    @Default(ThemeMode.system) ThemeMode themeMode,
    @Default(true) bool hapticFeedback,
  }) = _UserSettings;

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);
}

@freezed
class NotificationState with _$NotificationState {
  const factory NotificationState({
    required bool isScheduled,
    required bool hasPermission,
    DateTime? nextNotification,
  }) = _NotificationState;
}
```

## Testing Strategy
- **Unit Tests**: Test state logic and provider behavior
- **State Tests**: Verify state transitions and side effects
- **Integration Tests**: Test provider interactions and data flow

```dart
void main() {
  group('WordEntryNotifier', () {
    late ProviderContainer container;
    late MockWordRepository mockRepository;

    setUp(() {
      mockRepository = MockWordRepository();
      container = ProviderContainer(
        overrides: [
          wordRepositoryProvider.overrideWithValue(mockRepository),
        ],
      );
    });

    testWidgets('submits word successfully', (tester) async {
      when(() => mockRepository.saveWord(any()))
          .thenAnswer((_) async {});

      final notifier = container.read(wordEntryNotifierProvider.notifier);
      await notifier.submitWord('mindful');

      verify(() => mockRepository.saveWord(any())).called(1);
    });

    testWidgets('invalidates providers after word submission', (tester) async {
      final listener = Listener<AsyncValue<List<WordEntry>>>();
      
      container.listen(
        wordHistoryProvider,
        listener,
        fireImmediately: true,
      );

      final notifier = container.read(wordEntryNotifierProvider.notifier);
      await notifier.submitWord('grateful');

      verify(() => listener(any(), any())).called(greaterThan(1));
    });
  });
}
```

## Performance Considerations
- Use `select` to prevent unnecessary widget rebuilds
- Implement proper provider disposal for memory management
- Cache frequently accessed data with appropriate invalidation
- Use `family` providers for parameterized state
- Optimize provider dependencies to minimize rebuilds

```dart
// Efficient state selection
class WordCalendarWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Only rebuild when specific date range changes
    final visibleWords = ref.watch(
      wordHistoryProvider.select((history) => 
        history.where((entry) => isInCurrentMonth(entry.date)).toList()
      ),
    );
    
    return CalendarView(words: visibleWords);
  }
}

// Family provider for date-specific data
@riverpod
WordEntry? wordForDate(WordForDateRef ref, DateTime date) {
  return ref.watch(wordHistoryProvider.select((history) =>
    history.firstWhereOrNull((entry) => 
      DateUtils.isSameDay(entry.date, date)
    ),
  ));
}
```

## Common Tasks
- Initialize app state on startup with proper error handling
- Coordinate state updates between word entry and calendar views
- Manage notification permissions and scheduling state
- Handle theme changes and persist user preferences
- Implement state persistence across app restarts
- Synchronize background notification state with UI state

## Collaboration Points
- **Flutter UI Agent**: Provide reactive state updates for UI rebuilds
- **Data Persistence Agent**: Coordinate data operations and state hydration
- **Notification Service**: Manage notification scheduling state and permissions

## Tools & Dependencies
```yaml
dependencies:
  riverpod: ^2.4.9
  flutter_riverpod: ^2.4.9
  riverpod_annotation: ^2.3.3
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1

dev_dependencies:
  riverpod_generator: ^2.3.6
  build_runner: ^2.4.7
  freezed: ^2.4.7
  json_serializable: ^6.7.1
  riverpod_test: ^2.0.0
  mockito: ^5.4.2
```

## State Architecture Patterns

### Error Handling
```dart
@riverpod
class WordSubmissionNotifier extends _$WordSubmissionNotifier {
  @override
  AsyncValue<void> build() {
    return const AsyncValue.data(null);
  }

  Future<void> submitWord(String word) async {
    if (word.trim().isEmpty) {
      state = AsyncValue.error(
        WordValidationError('Word cannot be empty'),
        StackTrace.current,
      );
      return;
    }

    state = const AsyncValue.loading();
    
    try {
      await ref.read(wordRepositoryProvider).saveWord(
        WordEntry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          word: word.trim(),
          date: DateTime.now(),
        ),
      );
      
      state = const AsyncValue.data(null);
      ref.invalidate(wordEntryNotifierProvider);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
```

### State Persistence
```dart
@riverpod
class AppStateNotifier extends _$AppStateNotifier {
  @override
  Future<AppState> build() async {
    final settings = await ref.read(settingsRepositoryProvider).getSettings();
    final todaysWord = await ref.read(wordRepositoryProvider).getTodaysWord();
    
    return AppState(
      settings: settings,
      todaysWord: todaysWord,
      isInitialized: true,
    );
  }

  Future<void> hydrateFromStorage() async {
    state = const AsyncValue.loading();
    
    try {
      final restoredState = await build();
      state = AsyncValue.data(restoredState);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
```

This agent ensures efficient, reactive state management that provides smooth user interactions while maintaining data consistency across the One Word app.