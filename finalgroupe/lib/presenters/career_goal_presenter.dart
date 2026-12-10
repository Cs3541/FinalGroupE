import '../models/career_goal_model.dart';

class CareerGoalPresenter {
  CareerGoalPresenter({CareerGoalModel? model})
    : _model = model ?? CareerGoalModel();

  final CareerGoalModel _model;

  Stream<List<CareerGoal>> watchGoals() => _model.watchGoals();

  Future<void> addGoal(String title, CareerGoalTerm term) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Goal title cannot be empty.');
    }
    return _model.addGoal(trimmedTitle, term);
  }

  Future<void> setGoalCompleted(String goalId, bool isCompleted) {
    return _model.setGoalCompleted(goalId, isCompleted);
  }
}
