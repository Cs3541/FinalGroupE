import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return const Scaffold(body: Center(child: Text('Could not check login.')));
        }
        final user = snapshot.data;
        if (user == null) {
          return const Scaffold(body: Center(child: Text('Please log in to view your calendar.')));
        }
        return _InterviewCalendar(key: ValueKey(user.uid), userId: user.uid);
      },
    );
  }
}

class _InterviewCalendar extends StatefulWidget {
  const _InterviewCalendar({super.key, required this.userId});
  final String userId;

  @override
  State<_InterviewCalendar> createState() => _InterviewCalendarState();
}

class _InterviewCalendarState extends State<_InterviewCalendar> {
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);
  late final CollectionReference<Map<String, dynamic>> _interviews;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _interviewStream;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Store each user's interviews separately.
    _interviews = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .collection('interviews');
    _interviewStream = _interviews.orderBy('scheduledAt').snapshots();
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = DateUtils.dateOnly(date);
      _visibleMonth = DateTime(date.year, date.month);
    });
  }

  void _changeMonth(int amount) {
    _selectDate(DateTime(_visibleMonth.year, _visibleMonth.month + amount));
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addInterview() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final draft = await showDialog<_InterviewDraft>(
        context: context,
        builder: (_) => _InterviewDialog(date: _selectedDate),
      );
      if (!mounted || draft == null) return;
      if (FirebaseAuth.instance.currentUser?.uid != widget.userId) return;
      await _interviews.add({
        'company': draft.company,
        'jobTitle': draft.jobTitle,
        'scheduledAt': Timestamp.fromDate(draft.scheduledAt),
      });
      _message('Interview scheduled.');
    } catch (error) {
      _message('Could not save interview: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteInterview(_Interview interview) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete interview?'),
        content: Text('${interview.jobTitle} at ${interview.company}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true ||
        FirebaseAuth.instance.currentUser?.uid != widget.userId) return;
    try {
      await _interviews.doc(interview.id).delete();
      _message('Interview deleted.');
    } catch (error) {
      _message('Could not delete interview: $error');
    }
  }

  Widget _buildCalendar(List<_Interview> interviews) {
    final colors = Theme.of(context).colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final firstDay = DateTime(_visibleMonth.year, _visibleMonth.month);
    final offset = firstDay.weekday % 7; // Sunday is the first column.
    final daysInMonth = DateUtils.getDaysInMonth(firstDay.year, firstDay.month);
    final markedDays = interviews
        .where((item) => item.scheduledAt.year == firstDay.year &&
            item.scheduledAt.month == firstDay.month)
        .map((item) => item.scheduledAt.day)
        .toSet();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: () => _changeMonth(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(localizations.formatMonthYear(_visibleMonth),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: () => _changeMonth(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Row(
              children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                  .map((day) => Expanded(child: Center(child: Text(day))))
                  .toList(),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisExtent: 48,
              ),
              itemCount: ((offset + daysInMonth + 6) ~/ 7) * 7,
              itemBuilder: (context, index) {
                final day = index - offset + 1;
                if (day < 1 || day > daysInMonth) return const SizedBox();
                final date = DateTime(firstDay.year, firstDay.month, day);
                final selected = DateUtils.isSameDay(date, _selectedDate);
                final hasInterview = markedDays.contains(day);
                final color = selected ? colors.onPrimary : colors.onSurface;
                return Padding(
                  padding: const EdgeInsets.all(2),
                  child: Semantics(
                    button: true,
                    selected: selected,
                    label: '${localizations.formatFullDate(date)}${hasInterview ? ', interview scheduled' : ''}',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _selectDate(date),
                      child: Container(
                        decoration: BoxDecoration(
                          color: selected ? colors.primary : null,
                          borderRadius: BorderRadius.circular(12),
                          border: DateUtils.isSameDay(date, DateTime.now())
                              ? Border.all(color: colors.primary) : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('$day', style: TextStyle(color: color)),
                            const SizedBox(height: 3),
                            Container(
                              width: 5, height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: hasInterview
                                    ? (selected ? colors.onPrimary : colors.primary)
                                    : Colors.transparent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Interview Calendar'),
        actions: [
          TextButton(
            onPressed: () => _selectDate(DateTime.now()),
            child: const Text('Today'),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _interviewStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Could not load interviews.\n${snapshot.error}',
                  textAlign: TextAlign.center),
            ));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final interviews = <_Interview>[];
          for (final doc in snapshot.data!.docs) {
            final data = doc.data();
            final date = data['scheduledAt'];
            if (date is! Timestamp) continue;
            interviews.add(_Interview(
              id: doc.id,
              company: data['company']?.toString() ?? '',
              jobTitle: data['jobTitle']?.toString() ?? '',
              scheduledAt: date.toDate().toLocal(),
            ));
          }
          final dailyInterviews = interviews.where((item) =>
              DateUtils.isSameDay(item.scheduledAt, _selectedDate)).toList();
          final now = DateTime.now();
          final upcomingInterviews = interviews
              .where((item) => item.scheduledAt.isAfter(now))
              .toList()
            ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  _buildCalendar(interviews),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('A dot indicates a scheduled interview.'),
                  ),
                  Text(localizations.formatFullDate(_selectedDate),
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _addInterview,
                    icon: const Icon(Icons.add),
                    label: Text(_saving ? 'Saving...' : 'Add Interview'),
                  ),
                  const SizedBox(height: 8),
                  if (dailyInterviews.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: Text('No interviews scheduled for this date.')),
                    ),
                  for (final interview in dailyInterviews)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.work_outline),
                        title: Text(interview.jobTitle),
                        subtitle: Text('${interview.company}\n${TimeOfDay.fromDateTime(interview.scheduledAt).format(context)}'),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Delete interview',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteInterview(interview),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text('Upcoming Interviews (${upcomingInterviews.length})',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  if (upcomingInterviews.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: Text('No upcoming interviews.')),
                    ),
                  for (final interview in upcomingInterviews)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.event_available),
                        title: Text(interview.jobTitle),
                        subtitle: Text(
                          '${interview.company}\n'
                          '${localizations.formatFullDate(interview.scheduledAt)}\n'
                          '${TimeOfDay.fromDateTime(interview.scheduledAt).format(context)}',
                        ),
                        isThreeLine: true,
                        onTap: () => _selectDate(interview.scheduledAt),
                        trailing: IconButton(
                          tooltip: 'Delete interview',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteInterview(interview),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InterviewDialog extends StatefulWidget {
  const _InterviewDialog({required this.date});
  final DateTime date;

  @override
  State<_InterviewDialog> createState() => _InterviewDialogState();
}

class _InterviewDialogState extends State<_InterviewDialog> {
  final _formKey = GlobalKey<FormState>();
  final _company = TextEditingController();
  final _jobTitle = TextEditingController();
  TimeOfDay _time = TimeOfDay.now();

  @override
  void dispose() {
    _company.dispose();
    _jobTitle.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: _time);
    if (mounted && time != null) setState(() => _time = time);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final date = widget.date;
    Navigator.pop(context, _InterviewDraft(
      company: _company.text.trim(),
      jobTitle: _jobTitle.text.trim(),
      scheduledAt: DateTime(date.year, date.month, date.day, _time.hour, _time.minute),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Schedule Interview'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(MaterialLocalizations.of(context).formatFullDate(widget.date)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _company,
                decoration: const InputDecoration(labelText: 'Company'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a company' : null,
              ),
              TextFormField(
                controller: _jobTitle,
                decoration: const InputDecoration(labelText: 'Job Title'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a job title' : null,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.access_time),
                label: Text('Time: ${_time.format(context)}'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: _save, child: const Text('Save Interview')),
      ],
    );
  }
}

class _InterviewDraft {
  const _InterviewDraft({required this.company, required this.jobTitle, required this.scheduledAt});
  final String company;
  final String jobTitle;
  final DateTime scheduledAt;
}

class _Interview {
  const _Interview({required this.id, required this.company, required this.jobTitle, required this.scheduledAt});
  final String id;
  final String company;
  final String jobTitle;
  final DateTime scheduledAt;
}
