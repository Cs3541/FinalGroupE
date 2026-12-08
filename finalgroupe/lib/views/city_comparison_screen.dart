
import 'package:flutter/material.dart';

class CityComparisonScreen extends StatefulWidget {
  const CityComparisonScreen({super.key});

  @override
  State<CityComparisonScreen> createState() =>
      _CityComparisonScreenState();
}

class _CityComparisonScreenState
    extends State<CityComparisonScreen> {
  String selectedCity = 'All Cities';
  bool highestFirst = true;

  // Temporary sample data for testing purposes.

  final List<Map<String, dynamic>> jobs = [
    {
      'title': 'Senior Software Engineer',
      'company': 'Google',
      'city': 'San Francisco, CA',
      'salary': 180000,
    },
    {
      'title': 'Software Engineer',
      'company': 'Microsoft',
      'city': 'Seattle, WA',
      'salary': 150000,
    },
    {
      'title': 'Backend Developer',
      'company': 'Amazon',
      'city': 'New York, NY',
      'salary': 130000,
    },
    {
      'title': 'Junior Software Engineer',
      'company': 'Example Company',
      'city': 'San Francisco, CA',
      'salary': 100000,
    },
  ];

  final List<String> cities = [
    'All Cities',
    'San Francisco, CA',
    'Seattle, WA',
    'New York, NY',
  ];

  @override
  Widget build(BuildContext context) {
    // Filter jobs by selected city
    final filteredJobs = jobs.where((job) {
      return selectedCity == 'All Cities' ||
          job['city'] == selectedCity;
    }).toList();

    // Sort jobs by salary
    filteredJobs.sort((a, b) {
      return highestFirst
          ? b['salary'].compareTo(a['salary'])
          : a['salary'].compareTo(b['salary']);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('City Comparison'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Compare Salaries by City',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // City selection dropdown
            DropdownButtonFormField<String>(
              value: selectedCity,
              decoration: const InputDecoration(
                labelText: 'Select City',
                border: OutlineInputBorder(),
              ),
              items: cities.map((city) {
                return DropdownMenuItem(
                  value: city,
                  child: Text(city),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCity = value!;
                });
              },
            ),

            const SizedBox(height: 16),

            // Salary sorting button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Results: ${filteredJobs.length}'),
                TextButton.icon(
                  icon: const Icon(Icons.sort),
                  label: Text(
                    highestFirst
                        ? 'Highest Salary'
                        : 'Lowest Salary',
                  ),
                  onPressed: () {
                    setState(() {
                      highestFirst = !highestFirst;
                    });
                  },
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Job listing cards
            Expanded(
              child: ListView.builder(
                itemCount: filteredJobs.length,
                itemBuilder: (context, index) {
                  final job = filteredJobs[index];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(Icons.work_outline),
                      title: Text(
                        job['title'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        "${job['company']}\n${job['city']}",
                      ),
                      trailing: Text(
                        "\$${job['salary']}",
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
