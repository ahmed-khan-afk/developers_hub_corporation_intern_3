import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';         // 👈 new

import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/data/datasources/firestore_datasource.dart'; // 👈 changed
import 'package:taskflow/data/models/task_model.dart';
import 'package:taskflow/data/repositories/task_repository_impl.dart';
import 'package:taskflow/domain/entities/task_entity.dart';
import 'package:taskflow/presentation/bloc/task_bloc.dart';
import 'package:taskflow/presentation/bloc/task_event.dart';
import 'package:taskflow/presentation/bloc/task_state.dart';
import 'package:taskflow/presentation/screens/home/home_screen.dart';
import 'package:taskflow/presentation/screens/add_task/add_task_screen.dart';
import 'package:taskflow/presentation/widgets/task_card.dart';
import 'package:taskflow/presentation/widgets/stats_card.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MOCKS
// ─────────────────────────────────────────────────────────────────────────────

/// Mock FirestoreDataSource — no real Firebase needed in tests
class MockFirestoreDataSource extends Mock implements FirestoreDataSource {}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED HELPERS
// ─────────────────────────────────────────────────────────────────────────────

/// Creates a MockFirestoreDataSource with sensible defaults:
/// - tasksStream() emits an empty list
/// - all write methods succeed silently
MockFirestoreDataSource makeMockDataSource({List<TaskModel> initialTasks = const []}) {
  final mock = MockFirestoreDataSource();

  // In-memory task list so mutations are reflected in the stream
  final tasks = List<TaskModel>.from(initialTasks);

  when(() => mock.tasksStream()).thenAnswer((_) => Stream.value(tasks));

  when(() => mock.addTask(any())).thenAnswer((invoc) async {
    tasks.add(invoc.positionalArguments[0] as TaskModel);
  });

  when(() => mock.updateTask(any())).thenAnswer((invoc) async {
    final updated = invoc.positionalArguments[0] as TaskModel;
    final idx = tasks.indexWhere((t) => t.id == updated.id);
    if (idx != -1) tasks[idx] = updated;
  });

  when(() => mock.deleteTask(any())).thenAnswer((invoc) async {
    final id = invoc.positionalArguments[0] as String;
    tasks.removeWhere((t) => t.id == id);
  });

  return mock;
}

/// Helper: build repo + bloc from a mock data source
({TaskRepositoryImpl repo, TaskBloc bloc}) makeRepoAndBloc({
  List<TaskModel> initialTasks = const [],
}) {
  final ds = makeMockDataSource(initialTasks: initialTasks);
  final repo = TaskRepositoryImpl(ds);
  final bloc = TaskBloc(repo, ds); // 👈 two args
  return (repo: repo, bloc: bloc);
}

/// A sample task used across multiple tests.
TaskEntity sampleTask({
  String id = 'task-1',
  String title = 'Buy groceries',
  bool isCompleted = false,
  TaskPriority priority = TaskPriority.medium,
  String category = 'Shopping',
}) {
  return TaskEntity(
    id: id,
    title: title,
    description: 'Milk, eggs, bread',
    priority: priority,
    category: category,
    createdAt: DateTime(2024, 6, 1),
    isCompleted: isCompleted,
  );
}

/// Wraps any widget with the BLoC + MaterialApp needed to render it.
Widget wrapWithBloc(Widget child, TaskBloc bloc) {
  return BlocProvider<TaskBloc>.value(
    value: bloc,
    child: MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(body: child),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. UNIT TESTS — TaskModel (serialization)
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  group('TaskModel — JSON serialization', () {
    final entity = sampleTask();
    late TaskModel model;

    setUp(() => model = TaskModel.fromEntity(entity));

    test('fromEntity preserves all fields', () {
      expect(model.id, entity.id);
      expect(model.title, entity.title);
      expect(model.description, entity.description);
      expect(model.priority, entity.priority);
      expect(model.category, entity.category);
      expect(model.isCompleted, entity.isCompleted);
    });

    test('toJson / fromJson round-trip produces equal model', () {
      final json = model.toJson();
      final restored = TaskModel.fromJson(json);

      expect(restored.id, model.id);
      expect(restored.title, model.title);
      expect(restored.priority, model.priority);
      expect(restored.category, model.category);
      expect(restored.isCompleted, model.isCompleted);
    });

    test('fromJson handles missing optional fields gracefully', () {
      final minimalJson = {
        'id': 'x',
        'title': 'Minimal',
        'createdAt': DateTime.now().toIso8601String(),
      };
      final t = TaskModel.fromJson(minimalJson);

      expect(t.description, '');
      expect(t.priority, TaskPriority.medium);
      expect(t.category, 'Personal');
      expect(t.isCompleted, false);
      expect(t.dueDate, isNull);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 2. UNIT TESTS — TaskEntity (copyWith & equality)
  // ─────────────────────────────────────────────────────────────────────────

  group('TaskEntity — copyWith & Equatable', () {
    test('copyWith changes only specified fields', () {
      final original = sampleTask();
      final updated = original.copyWith(title: 'Updated title', isCompleted: true);

      expect(updated.title, 'Updated title');
      expect(updated.isCompleted, true);
      expect(updated.id, original.id);
      expect(updated.priority, original.priority);
      expect(updated.category, original.category);
    });

    test('two entities with same values are equal', () {
      expect(sampleTask(), equals(sampleTask()));
    });

    test('two entities with different ids are NOT equal', () {
      expect(sampleTask(id: 'aaa'), isNot(equals(sampleTask(id: 'bbb'))));
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 3. UNIT TESTS — TaskRepositoryImpl (CRUD via mock)
  // ─────────────────────────────────────────────────────────────────────────

  group('TaskRepositoryImpl — CRUD', () {
    // 👇 Note: LocalDataSource tests removed; repo now delegates to Firestore mock

    test('getAllTasks returns empty list initially', () async {
      final (:repo, bloc: _) = makeRepoAndBloc();
      final tasks = await repo.getAllTasks();
      expect(tasks, isEmpty);
    });

    test('addTask delegates to FirestoreDataSource', () async {
      final ds = makeMockDataSource();
      final repo = TaskRepositoryImpl(ds);

      await repo.addTask(sampleTask());

      verify(() => ds.addTask(any())).called(1);
    });

    test('updateTask delegates to FirestoreDataSource', () async {
      final ds = makeMockDataSource();
      final repo = TaskRepositoryImpl(ds);

      await repo.updateTask(sampleTask());

      verify(() => ds.updateTask(any())).called(1);
    });

    test('deleteTask delegates to FirestoreDataSource', () async {
      final ds = makeMockDataSource();
      final repo = TaskRepositoryImpl(ds);

      await repo.deleteTask('task-1');

      verify(() => ds.deleteTask('task-1')).called(1);
    });

    test('toggleTaskCompletion flips isCompleted via updateTask', () async {
      final initialTasks = [TaskModel.fromEntity(sampleTask(isCompleted: false))];
      final ds = makeMockDataSource(initialTasks: initialTasks);
      final repo = TaskRepositoryImpl(ds);

      await repo.toggleTaskCompletion('task-1');

      final captured = verify(() => ds.updateTask(captureAny())).captured;
      final updated = captured.first as TaskModel;
      expect(updated.isCompleted, isTrue);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 4. BLOC TESTS — TaskBloc (events → states)
  // ─────────────────────────────────────────────────────────────────────────

  group('TaskBloc — state transitions', () {
    late MockFirestoreDataSource ds;
    late TaskRepositoryImpl repo;
    late TaskBloc bloc;

    setUp(() {
      ds = makeMockDataSource();
      repo = TaskRepositoryImpl(ds);
      bloc = TaskBloc(repo, ds); // 👈 two args
    });

    tearDown(() => bloc.close());

    blocTest<TaskBloc, TaskState>(
      'emits [TaskLoading, TaskLoaded(empty)] on LoadTasksEvent',
      build: () => bloc,
      act: (b) => b.add(const LoadTasksEvent()),
      expect: () => [
        const TaskLoading(),
        isA<TaskLoaded>().having((s) => s.tasks, 'tasks', isEmpty),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'emits TaskLoaded after AddTaskEvent',
      build: () => bloc,
      act: (b) async {
        b.add(const LoadTasksEvent());
        await Future.delayed(Duration.zero);
        b.add(AddTaskEvent(sampleTask()));
      },
      skip: 2, // skip TaskLoading + TaskLoaded(empty)
      expect: () => [
        isA<TaskLoaded>(),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'FilterTasksEvent with "completed" returns only completed tasks',
      build: () => bloc,
      seed: () => TaskLoaded(
        tasks: [
          sampleTask(id: '1', isCompleted: false),
          sampleTask(id: '2', isCompleted: true),
        ],
        filteredTasks: [
          sampleTask(id: '1', isCompleted: false),
          sampleTask(id: '2', isCompleted: true),
        ],
      ),
      act: (b) => b.add(const FilterTasksEvent('completed')),
      expect: () => [
        isA<TaskLoaded>()
            .having((s) => s.filteredTasks.length, 'filtered count', 1)
            .having((s) => s.currentFilter, 'filter', 'completed'),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'FilterTasksEvent with "active" returns only incomplete tasks',
      build: () => bloc,
      seed: () => TaskLoaded(
        tasks: [
          sampleTask(id: '1', isCompleted: false),
          sampleTask(id: '2', isCompleted: true),
          sampleTask(id: '3', isCompleted: false),
        ],
        filteredTasks: [
          sampleTask(id: '1', isCompleted: false),
          sampleTask(id: '2', isCompleted: true),
          sampleTask(id: '3', isCompleted: false),
        ],
      ),
      act: (b) => b.add(const FilterTasksEvent('active')),
      expect: () => [
        isA<TaskLoaded>()
            .having((s) => s.filteredTasks.length, 'active count', 2)
            .having((s) => s.currentFilter, 'filter', 'active'),
      ],
    );
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 5. UNIT TESTS — TaskLoaded computed properties
  // ─────────────────────────────────────────────────────────────────────────

  group('TaskLoaded — computed properties', () {
    test('completionRate is 0 when no tasks', () {
      const state = TaskLoaded(tasks: [], filteredTasks: []);
      expect(state.completionRate, 0.0);
    });

    test('completionRate is 1.0 when all tasks completed', () {
      final tasks = [
        sampleTask(id: '1', isCompleted: true),
        sampleTask(id: '2', isCompleted: true),
      ];
      expect(TaskLoaded(tasks: tasks, filteredTasks: tasks).completionRate, 1.0);
    });

    test('completionRate is 0.5 when half completed', () {
      final tasks = [
        sampleTask(id: '1', isCompleted: true),
        sampleTask(id: '2', isCompleted: false),
      ];
      expect(TaskLoaded(tasks: tasks, filteredTasks: tasks).completionRate, 0.5);
    });

    test('totalTasks, activeTasks, completedTasks are accurate', () {
      final tasks = [
        sampleTask(id: '1', isCompleted: true),
        sampleTask(id: '2', isCompleted: false),
        sampleTask(id: '3', isCompleted: false),
      ];
      final state = TaskLoaded(tasks: tasks, filteredTasks: tasks);

      expect(state.totalTasks, 3);
      expect(state.completedTasks, 1);
      expect(state.activeTasks, 2);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 6. WIDGET TESTS — TaskCard
  // ─────────────────────────────────────────────────────────────────────────

  group('TaskCard — rendering', () {
    late TaskBloc bloc;

    setUp(() {
      final (:repo, bloc: b) = makeRepoAndBloc();
      bloc = b;
    });

    tearDown(() => bloc.close());

    testWidgets('displays task title', (tester) async {
      await tester.pumpWidget(wrapWithBloc(
        TaskCard(task: sampleTask(title: 'Walk the dog'), onToggle: () {}, onDelete: () {}, onTap: () {}),
        bloc,
      ));
      expect(find.text('Walk the dog'), findsOneWidget);
    });

    testWidgets('shows priority badge text', (tester) async {
      await tester.pumpWidget(wrapWithBloc(
        TaskCard(task: sampleTask(priority: TaskPriority.high), onToggle: () {}, onDelete: () {}, onTap: () {}),
        bloc,
      ));
      expect(find.text('High'), findsOneWidget);
    });

    testWidgets('calls onToggle when checkbox tapped', (tester) async {
      bool toggled = false;
      await tester.pumpWidget(wrapWithBloc(
        TaskCard(task: sampleTask(), onToggle: () => toggled = true, onDelete: () {}, onTap: () {}),
        bloc,
      ));
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      expect(toggled, isTrue);
    });

    testWidgets('calls onTap when card body tapped', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(wrapWithBloc(
        TaskCard(task: sampleTask(title: 'Tap me'), onToggle: () {}, onDelete: () {}, onTap: () => tapped = true),
        bloc,
      ));
      await tester.tap(find.text('Tap me'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('completed task shows strikethrough style', (tester) async {
      await tester.pumpWidget(wrapWithBloc(
        TaskCard(task: sampleTask(title: 'Done task', isCompleted: true), onToggle: () {}, onDelete: () {}, onTap: () {}),
        bloc,
      ));
      final textWidget = tester.widget<Text>(find.text('Done task'));
      expect(textWidget.style?.decoration, TextDecoration.lineThrough);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 7. WIDGET TESTS — StatsCard
  // ─────────────────────────────────────────────────────────────────────────

  group('StatsCard — rendering', () {
    testWidgets('shows correct total, active, done counts', (tester) async {
      final tasks = [
        sampleTask(id: '1', isCompleted: true),
        sampleTask(id: '2', isCompleted: false),
        sampleTask(id: '3', isCompleted: false),
      ];
      final state = TaskLoaded(tasks: tasks, filteredTasks: tasks);

      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: StatsCard(state: state)),
      ));

      expect(find.text('3'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('shows 33% completion label when 1 of 3 done', (tester) async {
      final tasks = [
        sampleTask(id: '1', isCompleted: true),
        sampleTask(id: '2', isCompleted: false),
        sampleTask(id: '3', isCompleted: false),
      ];
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: StatsCard(state: TaskLoaded(tasks: tasks, filteredTasks: tasks))),
      ));
      expect(find.text('33%'), findsOneWidget);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 8. WIDGET TESTS — HomeScreen
  // ─────────────────────────────────────────────────────────────────────────

  group('HomeScreen — smoke & interaction', () {
    late TaskBloc bloc;

    setUp(() {
      final (:repo, bloc: b) = makeRepoAndBloc();
      bloc = b;
    });

    tearDown(() => bloc.close());

    testWidgets('renders without crashing (smoke test)', (tester) async {
      await tester.pumpWidget(BlocProvider<TaskBloc>.value(
        value: bloc..add(const LoadTasksEvent()),
        child: MaterialApp(theme: AppTheme.dark(), home: const HomeScreen()),
      ));
      await tester.pump();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('shows app name "TaskFlow" in header', (tester) async {
      await tester.pumpWidget(BlocProvider<TaskBloc>.value(
        value: bloc..add(const LoadTasksEvent()),
        child: MaterialApp(theme: AppTheme.dark(), home: const HomeScreen()),
      ));
      await tester.pump();
      expect(find.text('TaskFlow'), findsOneWidget);
    });

    testWidgets('FAB is present and labeled "New Task"', (tester) async {
      await tester.pumpWidget(BlocProvider<TaskBloc>.value(
        value: bloc..add(const LoadTasksEvent()),
        child: MaterialApp(theme: AppTheme.dark(), home: const HomeScreen()),
      ));
      await tester.pumpAndSettle();
      expect(find.text('New Task'), findsOneWidget);
    });

    testWidgets('tapping FAB opens AddTaskScreen bottom sheet', (tester) async {
      await tester.pumpWidget(BlocProvider<TaskBloc>.value(
        value: bloc..add(const LoadTasksEvent()),
        child: MaterialApp(theme: AppTheme.dark(), home: const HomeScreen()),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New Task'));
      await tester.pumpAndSettle();
      expect(find.byType(AddTaskScreen), findsOneWidget);
    });

    testWidgets('filter chip "Active" is present', (tester) async {
      await tester.pumpWidget(BlocProvider<TaskBloc>.value(
        value: bloc..add(const LoadTasksEvent()),
        child: MaterialApp(theme: AppTheme.dark(), home: const HomeScreen()),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Active'), findsOneWidget);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 9. WIDGET TESTS — AddTaskScreen form validation
  // ─────────────────────────────────────────────────────────────────────────

  group('AddTaskScreen — form validation', () {
    late TaskBloc bloc;

    setUp(() {
      final (:repo, bloc: b) = makeRepoAndBloc();
      bloc = b;
    });

    tearDown(() => bloc.close());

    testWidgets('shows validation error when title is empty', (tester) async {
      await tester.pumpWidget(BlocProvider<TaskBloc>.value(
        value: bloc,
        child: MaterialApp(theme: AppTheme.dark(), home: const Scaffold(body: AddTaskScreen())),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create Task'));
      await tester.pump();
      expect(find.text('Title is required'), findsOneWidget);
    });

    testWidgets('submits and closes when title is provided', (tester) async {
      bool closed = false;
      await tester.pumpWidget(BlocProvider<TaskBloc>.value(
        value: bloc,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  await showModalBottomSheet(
                    context: ctx,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => BlocProvider<TaskBloc>.value(
                      value: bloc,
                      child: const AddTaskScreen(),
                    ),
                  );
                  closed = true;
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'What needs to be done?'),
        'My test task',
      );
      await tester.tap(find.text('Create Task'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // 10. INTEGRATION-STYLE TEST — full add → display → delete flow
  // ─────────────────────────────────────────────────────────────────────────

  group('End-to-end flow', () {
    testWidgets('add a task → it appears in list → delete → it disappears', (tester) async {
      final ds = makeMockDataSource();
      final repo = TaskRepositoryImpl(ds);
      final bloc = TaskBloc(repo, ds)..add(const LoadTasksEvent()); // 👈 two args

      await tester.pumpWidget(BlocProvider<TaskBloc>.value(
        value: bloc,
        child: MaterialApp(theme: AppTheme.dark(), home: const HomeScreen()),
      ));
      await tester.pumpAndSettle();

      bloc.add(AddTaskEvent(sampleTask(title: 'Integration task')));
      await tester.pumpAndSettle();
      expect(find.text('Integration task'), findsOneWidget);

      bloc.add(const DeleteTaskEvent('task-1'));
      await tester.pumpAndSettle();
      expect(find.text('Integration task'), findsNothing);

      await bloc.close();
    });

    testWidgets('toggle task completion changes visual state', (tester) async {
      final ds = makeMockDataSource();
      final repo = TaskRepositoryImpl(ds);
      final bloc = TaskBloc(repo, ds)..add(const LoadTasksEvent()); // 👈 two args

      await tester.pumpWidget(BlocProvider<TaskBloc>.value(
        value: bloc,
        child: MaterialApp(theme: AppTheme.dark(), home: const HomeScreen()),
      ));

      bloc.add(AddTaskEvent(sampleTask(id: 'task-1', title: 'Toggle me')));
      await tester.pumpAndSettle();

      final textBefore = tester.widget<Text>(find.text('Toggle me'));
      expect(textBefore.style?.decoration, isNot(TextDecoration.lineThrough));

      bloc.add(const ToggleTaskEvent('task-1'));
      await tester.pumpAndSettle();

      final textAfter = tester.widget<Text>(find.text('Toggle me'));
      expect(textAfter.style?.decoration, TextDecoration.lineThrough);

      await bloc.close();
    });
  });
}