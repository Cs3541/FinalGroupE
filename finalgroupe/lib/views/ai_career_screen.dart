import 'package:flutter/material.dart';

import '../presenters/ai_career_presenter.dart';
import '../views/ai_risk_anaylsis_screen.dart';

class AiCareerScreen extends StatefulWidget {
  const AiCareerScreen({super.key, this.presenter});

  final AiCareerPresenter? presenter;

  @override
  State<AiCareerScreen> createState() => _AiCareerScreenState();
}

class _AiCareerScreenState extends State<AiCareerScreen> {
  late final AiCareerPresenter _presenter;
  final _searchController = TextEditingController();
  Object? _loadError;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _presenter = widget.presenter ?? AiCareerPresenter();
    _loadJobs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadJobs() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      await _presenter.loadJobs();
      _presenter.searchJobs(_searchController.text);
      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _isLoading = false;
      });
    }
  }

  String _formatSalary(double salary) {
    final parts = salary.toStringAsFixed(2).split('.');
    final wholePart = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '$wholePart.${parts.last}';
  }

  @override
  Widget build(BuildContext context) {
    final jobs = _presenter.filteredJobs;

    return Scaffold(
      appBar: AppBar(title: const Text('AI Career Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              key: const ValueKey('ai-career-search'),
              controller: _searchController,
              onChanged: (query) {
                _presenter.searchJobs(query);
                setState(() {});
              },
              decoration: InputDecoration(
                labelText: 'Search job titles',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          _presenter.searchJobs('');
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          if (_loadError == null && !_isLoading)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('${jobs.length} matching jobs'),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _loadError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Could not load AI career data.\n$_loadError',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _loadJobs,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : jobs.isEmpty
                ? const Center(child: Text('No matching jobs found.'))
                : ListView.builder(
                    itemCount: jobs.length,
                    itemBuilder: (context, index) {
                      final job = jobs[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.work_outline),
                          title: Text(
                            job.jobTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            'Experience: ${job.experienceLevel}\n'
                            'Education required: ${job.educationLevel}',
                          ),
                          isThreeLine: true,
                          trailing: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Salary\n${_formatSalary(job.salary)}',
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AiRiskAnalysisScreen(
                                        jobTitle: job.jobTitle,
                                        presenter: _presenter,
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 2,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'AI Risk Analysis',
                                  style: TextStyle(fontSize: 10),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
