import 'dart:async';

import 'package:finalgroupe/models/career_goal_model.dart';
import 'package:finalgroupe/presenters/career_goal_presenter.dart';
import 'package:finalgroupe/views/career_goals_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('adds a short-term goal and lets the user complete it', (
    tester,
  ) async {
    final model = _MemoryCareerGoalModel();
    addTearDown(model.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: CareerGoalsScreen(presenter: CareerGoalPresenter(model: model)),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Learn Flutter');
    await tester.tap(find.widgetWithText(FilledButton, 'Add goal'));
    await tester.pumpAndSettle();

    expect(find.text('Learn Flutter'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });
}

class _MemoryCareerGoalModel implements CareerGoalModel {
  final List<CareerGoal> _goals = [];
  final _updates = StreamController<List<CareerGoal>>.broadcast(sync: true);

  @override
  Stream<List<CareerGoal>> watchGoals() async* {
    yield List.of(_goals);
    yield* _updates.stream;
  }

  @override
  Future<void> addGoal(String title, CareerGoalTerm term) async {
    _goals.add(
      CareerGoal(
        id: 'goal-${_goals.length}',
        title: title,
        term: term,
        isCompleted: false,
        createdAt: DateTime.now(),
      ),
    );
    _updates.add(List.of(_goals));
  }

  @override
  Future<void> setGoalCompleted(String goalId, bool isCompleted) async {
    final index = _goals.indexWhere((goal) => goal.id == goalId);
    final goal = _goals[index];
    _goals[index] = CareerGoal(
      id: goal.id,
      title: goal.title,
      term: goal.term,
      isCompleted: isCompleted,
      createdAt: goal.createdAt,
    );
    _updates.add(List.of(_goals));
  }

  Future<void> dispose() => _updates.close();
}
