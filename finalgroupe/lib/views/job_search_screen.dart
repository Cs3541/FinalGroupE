import 'package:flutter/material.dart';
import '../presenters/job_listing_presenter.dart';

class JobSearchScreen extends StatefulWidget {
  const JobSearchScreen({super.key, this.jlPresenter});
  final JobListingPresenter? jlPresenter;

  @override
  State<JobSearchScreen> createState() => _JobSearchScreenState();
}

class _JobSearchScreenState extends State<JobSearchScreen> {
  late final JobListingPresenter _presenter;
  bool _isLoading = true;

  final _companyController = TextEditingController();
  final _jobTitleController = TextEditingController();
  final _locationController = TextEditingController();
  final _salaryController = TextEditingController();

  final List<int?> _scoreOptions = [null, 1, 2, 3, 4, 5];
  final List<int?> _dateOptions = [null, 1, 3, 7, 14, 30];
  int? _selectedScore;
  int? _selectedDate;
  
  @override
  void initState() {
    _presenter = widget.jlPresenter ?? JobListingPresenter();
    initJobs();
    super.initState();
  }
  @override
  void dispose() {
    _companyController.dispose();
    _jobTitleController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  Future<void> initJobs() async {
    await _presenter.loadJobListings();
    setState(() {_isLoading = false;});
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title:const Text('Job Search'),
      ),
      body: Column(
        children: [
          Card(
            margin: EdgeInsets.all(12),
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    controller: _companyController,
                    decoration: InputDecoration(
                      labelText: 'Company',
                    ),
                  ),
                  TextField(
                    controller: _jobTitleController,
                    decoration: InputDecoration(
                      labelText: 'Job Title',
                    ),
                  ),
                   TextField(
                    controller: _locationController,
                    decoration: InputDecoration(
                      labelText: 'Location',
                    ),
                  ),
                  Row(
                    children: [
                    Expanded(
                      child: DropdownButtonFormField(
                        decoration: const InputDecoration(labelText: 'Min Score'),
                        initialValue: _selectedScore,
                        items: _scoreOptions.map((score) {
                          return DropdownMenuItem<int?>(
                            value: score,
                            child: Text(score == null? 'All': '${score} or higher'),
                          );
                        }).toList(),
                        onChanged: (val) { 
                          setState(() {_selectedScore = val;}); 
                        },
                      )
                      
                      
                    ),
                    SizedBox(
                      width: 8, 
                    ),
                    Expanded(
                      child: DropdownButtonFormField(
                        decoration: const InputDecoration(labelText: 'Max Days'),
                        initialValue: _selectedDate,
                        items: _dateOptions.map((days) {
                          return DropdownMenuItem<int?>(
                            value: days,
                            child: Text(days == null? 'Any': days == 1 ? '1 day' : '$days days'),
                          );
                        }).toList(),
                        onChanged: (val) { 
                          setState(() {_selectedDate = val;}); 
                        },
                      )
    
                      ),
                    ]
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: 
                          TextField(
                            controller: _salaryController,
                            decoration: InputDecoration(
                              labelText: 'Minimum Salary',
                              prefixText: '\$ ',
                              suffixText: 'K',
                            ),
                            keyboardType: TextInputType.number,
                          )
                      ),
                      ElevatedButton(
                        onPressed: () {
                          _presenter.filterSearch(_companyController.text, _selectedScore, _jobTitleController.text, 
                          _locationController.text ,_selectedDate, int.tryParse(_salaryController.text.trim()));
                          setState(() {});}, 
                        child: const Text('Search')) 
                    ]
                  )
                ]
              )
            )
          ),
          Expanded(
            child: 
              _isLoading ? const Center(child: CircularProgressIndicator()):
              _presenter.filteredListings.isEmpty ? 
              const Center(child: Text('No matching jobs found.')):
              ListView.builder(
                itemCount: _presenter.filteredListings.length,
                itemBuilder: (context, index) { 
                  final job = _presenter.filteredListings[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.work_outline),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  job.jobTitle,
                                  style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "${job.company}\n${job.location}",
                                ),
                              ],
                            )
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(job.salary,
                                style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                ),
                              ),
                              Text("Score: ${job.companyScore == null || job.companyScore! < 0 ? 'N/A' : job.companyScore}"),
                              Text("Days since Posted: ${job.date}"),
                            ],)
                        ],
                      ),  
                    ),
                  );
                }
              ),
          )
        ],
      )
    );
  }
}