import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/models/task_model.dart';

void main() {
  group('Task Model Tests', () {
    test('Task creation with all properties', () {
      final now = DateTime.now();
      final task = Task(
        id: '1',
        title: 'Test Task',
        description: 'Test Description',
        isCompleted: false,
        createdAt: now,
      );

      expect(task.id, '1');
      expect(task.title, 'Test Task');
      expect(task.description, 'Test Description');
      expect(task.isCompleted, false);
      expect(task.createdAt, now);
      expect(task.completedAt, null);
    });

    test('Task copyWith method', () {
      final now = DateTime.now();
      final task = Task(
        id: '1',
        title: 'Original Title',
        description: 'Original Description',
        createdAt: now,
      );

      final updatedTask = task.copyWith(
        title: 'Updated Title',
        isCompleted: true,
      );

      expect(updatedTask.title, 'Updated Title');
      expect(updatedTask.isCompleted, true);
      expect(updatedTask.description, 'Original Description');
      expect(updatedTask.id, '1');
    });

    test('Task toJson and fromJson', () {
      final now = DateTime.now();
      final task = Task(
        id: '1',
        title: 'Test Task',
        description: 'Test Description',
        isCompleted: true,
        createdAt: now,
        completedAt: now.add(const Duration(hours: 1)),
      );

      final json = task.toJson();
      final taskFromJson = Task.fromJson(json);

      expect(taskFromJson.id, task.id);
      expect(taskFromJson.title, task.title);
      expect(taskFromJson.description, task.description);
      expect(taskFromJson.isCompleted, task.isCompleted);
      expect(taskFromJson.createdAt, task.createdAt);
      expect(taskFromJson.completedAt, task.completedAt);
    });

    test('Task equality', () {
      final now = DateTime.now();
      final task1 = Task(
        id: '1',
        title: 'Test Task',
        description: 'Test Description',
        createdAt: now,
      );

      final task2 = Task(
        id: '1',
        title: 'Test Task',
        description: 'Test Description',
        createdAt: now,
      );

      expect(task1, equals(task2));
    });

    test('Task completion logic', () {
      final now = DateTime.now();
      final task = Task(
        id: '1',
        title: 'Test Task',
        description: 'Test Description',
        createdAt: now,
      );

      expect(task.isCompleted, false);
      expect(task.completedAt, null);

      final completedTask = task.copyWith(
        isCompleted: true,
        completedAt: now.add(const Duration(minutes: 30)),
      );

      expect(completedTask.isCompleted, true);
      expect(completedTask.completedAt, isNotNull);
    });
  });
}