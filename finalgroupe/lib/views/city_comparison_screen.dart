import 'package:flutter/material.dart';
import '../models/job_listing_model.dart';
import '../models/job_loader.dart';

class CityComparisonScreen extends StatefulWidget {
  const CityComparisonScreen({super.key});

  @override
  State<CityComparisonScreen> createState() => _CityComparisonScreenState();
}

class _CityComparisonScreenState extends State<CityComparisonScreen> {
  final JobLoader _loader = JobLoader();
  List<_CityJob> _jobs = [];
  String _selectedCity = 'All Cities';
  bool _highestFirst = true;
  bool _showRankings = true;
  bool _isLoading = true;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  static const int _hoursPerYear = 40 * 52;

  // Read salary amounts from the original CSV string.
  List<double> _salaryAmounts(String salary) {
    final matches = RegExp(r'\$\s*([\d,]+(?:\.\d+)?)\s*([kKmM]?)')
        .allMatches(salary);
    final amounts = <double>[];
    for (final match in matches) {
      final amount = double.tryParse(match.group(1)!.replaceAll(',', ''));
      if (amount == null || !amount.isFinite || amount <= 0) continue;
      final unit = match.group(2)!.toLowerCase();
      final value = amount * (unit == 'k' ? 1000 : unit == 'm' ? 1000000 : 1);
      amounts.add(value);
    }
    return amounts..sort();
  }

  String _formatDollars(double amount) {
    final rounded = amount.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '\$$rounded';
  }

  // Keep annual salary strings unchanged; annualize hourly ranges.
  String _annualSalaryText(List<double> amounts, String original, bool hourly) {
    if (!hourly) return original;
    final low = _formatDollars(amounts.first * _hoursPerYear);
    final high = _formatDollars(amounts.last * _hoursPerYear);
    return low == high
        ? '$high / year (annualized)'
        : '$low - $high / year (annualized)';
  }

  Future<void> _loadJobs() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final listings = await _loader.loadJobListings();
      final jobs = <_CityJob>[];
      for (final listing in listings) {
        final city = listing.location.trim();
        final amounts = _salaryAmounts(listing.salary);
        if (!RegExp(r'^[^,]+,\s*[A-Z]{2}$').hasMatch(city) || amounts.isEmpty) {
          continue;
        }
        final hourly = listing.salary.toLowerCase().contains('per hour');
        final highestAnnualSalary = amounts.last * (hourly ? _hoursPerYear : 1);
        final annualSalaryText = _annualSalaryText(amounts, listing.salary, hourly);
        jobs.add(_CityJob(listing, city, highestAnnualSalary, annualSalaryText, hourly));
      }
      if (!mounted) return;
      setState(() {
        _jobs = jobs;
        _selectedCity = 'All Cities';
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _isLoading = false;
      });
    }
  }

  Widget _cityFilter(List<String> cities) {
    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Select City',
        border: OutlineInputBorder(),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCity,
          isExpanded: true,
          isDense: true,
          items: ['All Cities', ...cities].map((city) {
            return DropdownMenuItem<String>(
              value: city,
              child: Text(city, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: (city) {
            if (city != null) setState(() => _selectedCity = city);
          },
        ),
      ),
    );
  }

  Widget _rankingCard(int index, _CitySummary summary) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text('${index + 1}')),
        title: Text(summary.bestJob.city,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${summary.count} ${summary.count == 1 ? 'listing' : 'listings'}'),
            const SizedBox(height: 4),
            Text('Highest annual pay: ${summary.bestJob.annualSalaryText}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => setState(() {
          _selectedCity = summary.bestJob.city;
          _showRankings = false;
        }),
      ),
    );
  }

  Widget _jobCard(_CityJob job) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(job.listing.jobTitle,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(job.listing.company),
            Text(job.city),
            const SizedBox(height: 8),
            Text(job.annualSalaryText,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                )),
            if (job.hourly)
              Text('Original pay: ${job.listing.salary}',
                  style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Could not load job data.\n$_loadError',
                  textAlign: TextAlign.center),
              ElevatedButton(onPressed: _loadJobs, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    // All jobs are compared using annual pay including hourly conversions.
    final payJobs = _jobs;
    final groups = <String, _CitySummary>{};
    for (final job in payJobs) {
      final summary = groups[job.city];
      if (summary == null) {
        groups[job.city] = _CitySummary(job, 1);
      } else {
        summary.count++;
        if (job.highestAnnualSalary > summary.bestJob.highestAnnualSalary) {
          summary.bestJob = job;
        }
      }
    }
    final cities = groups.keys.toList()..sort();
    final rankings = groups.values.toList()
      ..sort((a, b) {
        final result = b.bestJob.highestAnnualSalary.compareTo(a.bestJob.highestAnnualSalary);
        return result != 0 ? result : a.bestJob.city.compareTo(b.bestJob.city);
      });
    final jobs = payJobs.where((job) =>
        _selectedCity == 'All Cities' || job.city == _selectedCity).toList()
      ..sort((a, b) => _highestFirst
          ? b.highestAnnualSalary.compareTo(a.highestAnnualSalary)
          : a.highestAnnualSalary.compareTo(b.highestAnnualSalary));

    return CustomScrollView(
      key: ValueKey('$_showRankings-$_selectedCity'),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Compare Salaries by City',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('City Rankings'),
                      selected: _showRankings,
                      onSelected: (_) => setState(() => _showRankings = true),
                    ),
                    ChoiceChip(
                      label: const Text('Job Listings'),
                      selected: !_showRankings,
                      onSelected: (_) => setState(() => _showRankings = false),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
               
                if (_showRankings) ...[
                  Text('${rankings.length} cities | ${payJobs.length} listings'),
                  if (rankings.isNotEmpty)
                    Text('Highest annual pay: ${rankings.first.bestJob.city}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  const Text('Cities ranked by the highest annual pay. '
                      'For salary ranges, sorting uses the upper end. Tap a city to view its jobs.'),
                ] else ...[
                  _cityFilter(cities),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Results: ${jobs.length}'),
                      TextButton.icon(
                        icon: const Icon(Icons.sort),
                        label: Text(_highestFirst ? 'Highest Salary' : 'Lowest Salary'),
                        onPressed: () => setState(() => _highestFirst = !_highestFirst),
                      ),
                    ],
                  ),
                ],
                if (_showRankings ? rankings.isEmpty : jobs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('No matching city jobs found.')),
                  ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _showRankings
                  ? _rankingCard(index, rankings[index])
                  : _jobCard(jobs[index]),
              childCount: _showRankings ? rankings.length : jobs.length,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('City Comparison')),
      body: _buildContent(),
    );
  }
}

// Private helper classes, used only by this screen.
class _CityJob {
  final JobListing listing;
  final String city;
  final double highestAnnualSalary;
  final String annualSalaryText;
  final bool hourly;

  const _CityJob(this.listing, this.city, this.highestAnnualSalary,
      this.annualSalaryText, this.hourly);
}

class _CitySummary {
  _CityJob bestJob;
  int count;

  _CitySummary(this.bestJob, this.count);
}
