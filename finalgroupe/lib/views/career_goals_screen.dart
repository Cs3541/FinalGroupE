import 'package:flutter/material.dart';

import '../models/career_goal_model.dart';
import '../presenters/career_goal_presenter.dart';

typedef _CareerGoalDraft = ({String title, CareerGoalTerm term});

class CareerGoalsScreen extends StatefulWidget {
  const CareerGoalsScreen({super.key, this.presenter});

  final CareerGoalPresenter? presenter;

  @override
  State<CareerGoalsScreen> createState() => _CareerGoalsScreenState();
}

class _CareerGoalsScreenState extends State<CareerGoalsScreen> {
  late final CareerGoalPresenter _presenter;
  late Stream<List<CareerGoal>> _goalsStream;

  @override
  void initState() {
    super.initState();
    _presenter = widget.presenter ?? CareerGoalPresenter();
    _goalsStream = _presenter.watchGoals();
  }

  void _retryLoading() {
    setState(() {
      _goalsStream = _presenter.watchGoals();
    });
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not save career goal: $error')),
    );
  }

  Future<void> _addGoal() async {
    final draft = await showDialog<_CareerGoalDraft>(
      context: context,
      builder: (_) => const _AddCareerGoalDialog(),
    );

    if (draft == null || !mounted) return;
    try {
      await _presenter.addGoal(draft.title, draft.term);
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<void> _setCompleted(CareerGoal goal, bool isCompleted) async {
    try {
      await _presenter.setGoalCompleted(goal.id, isCompleted);
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Widget _buildGoalSection(String title, List<CareerGoal> goals) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (goals.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No goals in this timeframe yet.'),
            )
          else
            Card(
              child: Column(
                children: [
                  for (final goal in goals)
                    CheckboxListTile(
                      key: ValueKey(goal.id),
                      value: goal.isCompleted,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        goal.title,
                        style: TextStyle(
                          decoration: goal.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      onChanged: (value) {
                        if (value != null) _setCompleted(goal, value);
                      },
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Career Goals')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addGoal,
        icon: const Icon(Icons.add),
        label: const Text('Add goal'),
      ),
      body: StreamBuilder<List<CareerGoal>>(
        stream: _goalsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Could not load career goals: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _retryLoading,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final goals = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.only(bottom: 88, top: 8),
            children: [
              _buildGoalSection(
                'Short-term goals',
                goals
                    .where((goal) => goal.term == CareerGoalTerm.shortTerm)
                    .toList(),
              ),
              _buildGoalSection(
                'Long-term goals',
                goals
                    .where((goal) => goal.term == CareerGoalTerm.longTerm)
                    .toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AddCareerGoalDialog extends StatefulWidget {
  const _AddCareerGoalDialog();

  @override
  State<_AddCareerGoalDialog> createState() => _AddCareerGoalDialogState();
}

class _AddCareerGoalDialogState extends State<_AddCareerGoalDialog> {
  final _titleController = TextEditingController();
  var _selectedTerm = CareerGoalTerm.shortTerm;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    Navigator.of(context)
        .pop<_CareerGoalDraft>((title: title, term: _selectedTerm));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add career goal'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            autofocus: true,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Goal',
              hintText: 'e.g. Complete a Flutter portfolio project',
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          DropdownButtonFormField<CareerGoalTerm>(
            initialValue: _selectedTerm,
            decoration: const InputDecoration(labelText: 'Timeframe'),
            items: CareerGoalTerm.values
                .map(
                  (term) =>
                      DropdownMenuItem(value: term, child: Text(term.label)),
                )
                .toList(),
            onChanged: (term) {
              if (term != null) {
                setState(() => _selectedTerm = term);
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _titleController.text.trim().isEmpty ? null : _submit,
          child: const Text('Add goal'),
        ),
      ],
    );
  }
}
