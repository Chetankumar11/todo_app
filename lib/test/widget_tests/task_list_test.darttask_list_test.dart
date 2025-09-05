import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/providers/task_provider.dart';
import 'package:flutter_todo_app/screens/home_screen.dart';
import 'package:flutter_todo_app/widgets/task_card.dart';
import 'package:provider/provider.dart';

void main() {
  group('Task List Widget Tests', () {
    late TaskProvider taskProvider;

    setUp(() {
      taskProvider = TaskProvider();
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: ChangeNotifierProvider.value(
          value: taskProvider,
          child: const HomeScreen(),
        ),
      );
    }

    testWidgets('Home screen displays empty state when no tasks', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('No tasks yet.'), findsOneWidget);
      expect(find.byIcon(Icons.add_task), findsOneWidget);
    });

    testWidgets('Task list displays tasks correctly', (tester) async {
      // Add test tasks to provider
      await taskProvider.addTask('Test Task 1', 'Description 1');
      await taskProvider.addTask('Test Task 2', 'Description 2');

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(TaskCard), findsNWidgets(2));
      expect(find.text('Test Task 1'), findsOneWidget);
      expect(find.text('Test Task 2'), findsOneWidget);
    });

    testWidgets('Task completion toggle works', (tester) async {
      await taskProvider.addTask('Test Task', 'Test Description');
      
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Find and tap the checkbox
      final checkbox = find.byIcon(Icons.check).first;
      expect(checkbox, findsNothing); // Should not be checked initially

      // Tap the checkbox area
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pumpAndSettle();

      // Verify task is marked as completed
      expect(taskProvider.tasks.first.isCompleted, true);
    });

    testWidgets('Tab navigation works correctly', (tester) async {
      // Add both completed and pending tasks
      await taskProvider.addTask('Pending Task', 'Pending Description');
      await taskProvider.addTask('Completed Task', 'Completed Description');
      await taskProvider.toggleTaskCompletion(taskProvider.tasks.last.id);

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Initially on "All" tab - should see both tasks
      expect(find.byType(TaskCard), findsNWidgets(2));

      // Tap "Pending" tab
      await tester.tap(find.text('Pending'));
      await tester.pumpAndSettle();

      expect(find.byType(TaskCard), findsOneWidget);
      expect(find.text('Pending Task'), findsOneWidget);

      // Tap "Completed" tab
      await tester.tap(find.text('Completed'));
      await tester.pumpAndSettle();

      expect(find.byType(TaskCard), findsOneWidget);
      expect(find.text('Completed Task'), findsOneWidget);
    });

    testWidgets('Progress indicator updates correctly', (tester) async {
      await taskProvider.addTask('Task 1', 'Description 1');
      await taskProvider.addTask('Task 2', 'Description 2');

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Check initial progress
      expect(find.text('0% Complete'), findsOneWidget);
      expect(find.text('2 remaining'), findsOneWidget);

      // Complete one task
      await taskProvider.toggleTaskCompletion(taskProvider.tasks.first.id);
      await tester.pumpAndSettle();

      expect(find.text('50% Complete'), findsOneWidget);
      expect(find.text('1 remaining'), findsOneWidget);

      // Complete all tasks
      await taskProvider.toggleTaskCompletion(taskProvider.tasks.last.id);
      await tester.pumpAndSettle();

      expect(find.text('100% Complete'), findsOneWidget);
      expect(find.text('All Done! 🎉'), findsOneWidget);
    });
  });
}