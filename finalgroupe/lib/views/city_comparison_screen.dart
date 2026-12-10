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
  List<_CitySummary> _rankings = [];
  List<String> _cities = [];

  String _selectedCity = 'All Cities';
  bool _highestFirst = true;
  bool _showRankings = true;
  bool _isLoading = true;
  Object? _loadError;
  int _excludedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  // Convert salary ranges to their midpoint and hourly wages to annual pay.
  double? _annualSalary(String salary) {
    final normalized = salary.replaceAll('\u00A0', ' ');
    final matches = RegExp(r'\$\s*([\d,]+(?:\.\d+)?)\s*([kKmM]?)')
        .allMatches(normalized);
    final values = <double>[];

    for (final match in matches) {
      final amount = double.tryParse(match.group(1)!.replaceAll(',', ''));
      if (amount == null || !amount.isFinite || amount <= 0) return null;
      final unit = match.group(2)!.toLowerCase();
      values.add(amount * (unit == 'k' ? 1000 : unit == 'm' ? 1000000 : 1));
    }

    if (values.isEmpty || values.length > 2) return null;
    final average = values.reduce((a, b) => a + b) / values.length;
    final annual = normalized.toLowerCase().contains('per hour')
        ? average * 2080
        : average;
    return annual.isFinite && annual > 0 ? annual : null;
  }

  // Load the shared CSV without changing the team's loader or data model.
  Future<void> _loadJobs() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final listings = await _loader.loadJobListings();
      final jobs = <_CityJob>[];
      final groups = <String, List<_CityJob>>{};

      for (final listing in listings) {
        final city = listing.location.trim();
        final salary = _annualSalary(listing.salary);

        // Exclude remote, state-only and unspecified locations.
        if (!RegExp(r'^[^,]+,\s*[A-Z]{2}$').hasMatch(city) || salary == null) {
          continue;
        }

        final job = _CityJob(listing, city, salary);
        jobs.add(job);
        groups.putIfAbsent(city, () => <_CityJob>[]).add(job);
      }

      // Calculate the average estimated annual salary for each city.
      final rankings = groups.entries.map((entry) {
        final total = entry.value.fold<double>(
          0, (sum, job) => sum + job.annualSalary,
        );
        return _CitySummary(entry.key, total / entry.value.length,
            entry.value.length);
      }).toList();

      rankings.sort((a, b) {
        final comparison = b.averageSalary.compareTo(a.averageSalary);
        return comparison != 0 ? comparison : a.city.compareTo(b.city);
      });
      final cities = groups.keys.toList()..sort();

      if (!mounted) return;
      setState(() {
        _jobs = jobs;
        _rankings = rankings;
        _cities = cities;
        _excludedCount = listings.length - jobs.length;
        if (!_cities.contains(_selectedCity)) _selectedCity = 'All Cities';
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

  String _formatSalary(double salary) {
    final formatted = salary.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',',
    );
    return '\$$formatted';
  }

  List<_CityJob> get _filteredJobs {
    final jobs = _jobs.where((job) {
      return _selectedCity == 'All Cities' || job.city == _selectedCity;
    }).toList();

    jobs.sort((a, b) => _highestFirst
        ? b.annualSalary.compareTo(a.annualSalary)
        : a.annualSalary.compareTo(b.annualSalary));
    return jobs;
  }

  Widget _cityFilter() {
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
          items: ['All Cities', ..._cities].map((city) {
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

  Widget _rankingCard(int index) {
    final city = _rankings[index];
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text('${index + 1}')),
        title: Text(city.city,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${city.jobCount} ${city.jobCount == 1 ? 'listing' : 'listings'}'),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: city.averageSalary / _rankings.first.averageSalary,
            ),
          ],
        ),
        trailing: Text(
          _formatSalary(city.averageSalary),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onTap: () {
          setState(() {
            _selectedCity = city.city;
            _showRankings = false;
          });
        },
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
            Text(job.listing.salary),
            Text(
              'Estimated annual: ${_formatSalary(job.annualSalary)}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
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
    if (_jobs.isEmpty) return const Center(child: Text('No comparable city jobs found.'));

    final jobs = _filteredJobs;
    final selectedSummaries = _rankings.where((city) => city.city == _selectedCity);
    final selectedSummary = selectedSummaries.isEmpty ? null : selectedSummaries.first;

    return CustomScrollView(
      key: ValueKey(_showRankings ? 'rankings' : _selectedCity),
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
                const SizedBox(height: 12),
                if (_showRankings) ...[
                  Text('${_rankings.length} cities | ${_jobs.length} listings'),
                  Text('Highest average: ${_rankings.first.city} — '
                      '${_formatSalary(_rankings.first.averageSalary)}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Ranked by estimated annual salary. Tap a city to view its jobs. '
                      'Cities with few listings may not represent the overall market.'),
                ] else ...[
                  _cityFilter(),
                  if (selectedSummary != null) ...[
                    const SizedBox(height: 12),
                    Text('Average salary: ${_formatSalary(selectedSummary.averageSalary)}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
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
                const SizedBox(height: 8),
                const Text('Salary estimates use range midpoints and 2,080 hours per year for hourly pay.',
                    style: TextStyle(fontSize: 12)),
                if (_excludedCount > 0)
                  Text('$_excludedCount listings excluded: no city/state location or usable salary.',
                      style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _showRankings
                  ? _rankingCard(index)
                  : _jobCard(jobs[index]),
              childCount: _showRankings ? _rankings.length : jobs.length,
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

// Private helper classes: these do not change the shared JobListing model.
class _CityJob {
  final JobListing listing;
  final String city;
  final double annualSalary;

  const _CityJob(this.listing, this.city, this.annualSalary);
}

class _CitySummary {
  final String city;
  final double averageSalary;
  final int jobCount;

  const _CitySummary(this.city, this.averageSalary, this.jobCount);
}
