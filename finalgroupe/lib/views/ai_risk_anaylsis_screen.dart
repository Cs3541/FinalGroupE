import 'package:flutter/material.dart';
import '../models/ai_career_model.dart';
import '../presenters/ai_career_presenter.dart';

class AiRiskAnalysisScreen extends StatefulWidget {
  const AiRiskAnalysisScreen({
    super.key,
    required this.jobTitle,
    this.presenter,
  });

  final String jobTitle;
  final AiCareerPresenter? presenter;

  @override
  State<AiRiskAnalysisScreen> createState() =>
      _AiRiskAnalysisScreenState();
}

class _AiRiskAnalysisScreenState
    extends State<AiRiskAnalysisScreen> {
  late final AiCareerPresenter _presenter;

  bool _isLoading = true;
  String? _errorMessage;

  List<_CountryRisk> _countryRisks = [];

  @override
  void initState() {
    super.initState();
    _presenter = widget.presenter ?? AiCareerPresenter();
    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    try {
      await _presenter.loadJobs();
      final matchingJobs = _presenter.allJobs.where(
        (job) =>
            job.jobTitle.toLowerCase() ==
            widget.jobTitle.toLowerCase(),
      );
      final Map<String, List<AiCareerJob>> groupedJobs = {};
      for (final job in matchingJobs) {
        groupedJobs.putIfAbsent(job.country, () => []);
        groupedJobs[job.country]!.add(job);
      }
      final risks = <_CountryRisk>[];
      groupedJobs.forEach((country, jobs) {
        double weightedRiskTotal = 0;
        int totalOpenings = 0;
        for (final job in jobs) {
          final weight = job.jobOpenings > 0
              ? job.jobOpenings
              : 1;
          weightedRiskTotal += job.aiRiskScore * weight;
          totalOpenings += weight;
        }
        risks.add(
          _CountryRisk(
            country: country,
            riskScore: weightedRiskTotal / totalOpenings,
          ),
        );
      });
      risks.sort(
        (a, b) => b.riskScore.compareTo(a.riskScore),
      );
      if (!mounted) return;
      setState(() {
        _countryRisks = risks;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load AI risk analysis: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Risk Analysis'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(_errorMessage!),
                  ),
                )
              : _countryRisks.isEmpty
                  ? const Center(
                      child: Text(
                        'No AI risk data found for this position.',
                      ),
                    )
                  : _buildAnalysis(),
    );
  }
  Widget _buildAnalysis() {
    final maxRisk = _countryRisks
        .map((country) => country.riskScore)
        .reduce((a, b) => a > b ? a : b);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.jobTitle,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'AI risk comparison across countries',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Text(
            'Risk Scores by Country',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(
                    label: Text(
                      'Country',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'AI Risk Score',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    numeric: true,
                  ),
                ],
                rows: _countryRisks.map((country) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(country.country),
                      ),
                      DataCell(
                        Text(
                          country.riskScore.toStringAsFixed(2),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'AI Risk Scores by Country',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Countries are ranked from highest to lowest AI risk.',
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: _countryRisks.map((country) {
                  final barValue = maxRisk > 0
                      ? (country.riskScore / maxRisk)
                          .clamp(0.0, 1.0)
                      : 0.0;
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: 20,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                country.country,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              country.riskScore.toStringAsFixed(2),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: barValue,
                          minHeight: 12,
                          borderRadius: BorderRadius.circular(8),
                          backgroundColor: Colors.grey.shade300,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(
                            _getRiskColor(country.riskScore),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Color _getRiskColor(double score) {
    if (score >= 70) {
      return Colors.red;
    } else if (score >= 40) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }
}

class _CountryRisk {
  const _CountryRisk({
    required this.country,
    required this.riskScore,
  });
  final String country;
  final double riskScore;
}