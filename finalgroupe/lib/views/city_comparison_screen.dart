import 'package:flutter/material.dart';
import '../models/job_listing_model.dart';
import '../models/job_loader.dart';
import 'calendar_screen.dart';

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
        final multiplier = hourly ? _hoursPerYear : 1;
        final highestAnnualSalary = amounts.last * multiplier;
        final averageAnnualSalary =
            (amounts.first + amounts.last) / 2 * multiplier;
        final annualSalaryText = _annualSalaryText(amounts, listing.salary, hourly);
        jobs.add(_CityJob(listing, city, highestAnnualSalary,
            averageAnnualSalary, annualSalaryText, hourly));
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

  // Open a separate page to compare two cities without changing the main tabs.
  void _openCityComparison(Map<String, _CitySummary> groups) {
    final cities = groups.keys.toList()..sort();
    String? city1 = groups.containsKey(_selectedCity) ? _selectedCity : null;
    String? city2;
    bool showResults = false;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => StatefulBuilder(
          builder: (context, setComparisonState) {
            Widget cityDropdown(String label, String? selected,
                ValueChanged<String?> onChanged) {
              return InputDecorator(
                decoration: InputDecoration(
                  labelText: label,
                  border: const OutlineInputBorder(),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selected,
                    hint: const Text('Select a city'),
                    isExpanded: true,
                    items: cities.map((city) {
                      return DropdownMenuItem<String>(
                        value: city,
                        child: Text(city, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: onChanged,
                  ),
                ),
              );
            }

            final canCompare = city1 != null && city2 != null && city1 != city2;
            return Scaffold(
              appBar: AppBar(title: const Text('Compare Two Cities')),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('Select two cities to compare their average annual pay.',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  cityDropdown('City 1', city1, (value) {
                    setComparisonState(() {
                      city1 = value;
                      showResults = false;
                    });
                  }),
                  const SizedBox(height: 12),
                  cityDropdown('City 2', city2, (value) {
                    setComparisonState(() {
                      city2 = value;
                      showResults = false;
                    });
                  }),
                  if (city1 != null && city1 == city2)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('Please select two different cities.'),
                    ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: canCompare
                        ? () => setComparisonState(() => showResults = true)
                        : null,
                    icon: const Icon(Icons.compare_arrows),
                    label: const Text('Compare'),
                  ),
                  const SizedBox(height: 16),
                  if (showResults && canCompare)
                    _comparisonResults(groups[city1!]!, groups[city2!]!),
                  const SizedBox(height: 12),
                  const Text(
                    'Average annual pay uses the midpoint of each listed salary range. '
                    'Hourly pay is converted using 2,080 hours per year. '
                    'Each job listing has equal weight.',
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _comparisonResults(_CitySummary first, _CitySummary second) {
    final salary1 = first.averageAnnualSalary;
    final salary2 = second.averageAnnualSalary;
    final difference = (salary1.round() - salary2.round()).abs().toDouble();
    final equalPay = difference == 0;
    final winner = salary1 > salary2 ? first.bestJob.city : second.bestJob.city;
    final maxSalary = salary1 > salary2 ? salary1 : salary2;

    Widget comparisonCard(_CitySummary summary) {
      final job = summary.bestJob;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(job.city,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              const Text('Average annual pay'),
              Text(_formatDollars(summary.averageAnnualSalary),
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: summary.averageAnnualSalary / maxSalary),
              const SizedBox(height: 8),
              Text('${summary.count} ${summary.count == 1 ? 'listing' : 'listings'}'),
              const SizedBox(height: 8),
              Text('Highest listed pay: ${job.annualSalaryText}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Comparison Results',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth < 340) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [comparisonCard(first), comparisonCard(second)],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: comparisonCard(first)),
              Expanded(child: comparisonCard(second)),
            ],
          );
        }),
        const SizedBox(height: 12),
        Text(
          equalPay
              ? 'Both cities have the same average annual pay.'
              : '$winner has the higher average annual pay.',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Text('Average salary difference: ${_formatDollars(difference)} / year'),
      ],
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
        groups[job.city] = _CitySummary(job, 1, job.averageAnnualSalary);
      } else {
        summary.count++;
        summary.totalAnnualSalary += job.averageAnnualSalary;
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
                OutlinedButton.icon(
                  onPressed: cities.length < 2
                      ? null
                      : () => _openCityComparison(groups),
                  icon: const Icon(Icons.compare_arrows),
                  label: const Text('Compare Two Cities'),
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
    appBar: AppBar(
      title: const Text('City Comparison'),
      actions: [
        IconButton(
          tooltip: 'Interview Calendar',
          icon: const Icon(Icons.calendar_month),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CalendarScreen(),
              ),
            );
          },
        ),
      ],
    ),
    body: _buildContent(),
  );
}

}

// Private helper classes, used only by this screen.
class _CityJob {
  final JobListing listing;
  final String city;
  final double highestAnnualSalary;
  final double averageAnnualSalary;
  final String annualSalaryText;
  final bool hourly;

  const _CityJob(this.listing, this.city, this.highestAnnualSalary,
      this.averageAnnualSalary, this.annualSalaryText, this.hourly);
}

class _CitySummary {
  _CityJob bestJob;
  int count;
  double totalAnnualSalary;

  double get averageAnnualSalary => totalAnnualSalary / count;

  _CitySummary(this.bestJob, this.count, this.totalAnnualSalary);
}
