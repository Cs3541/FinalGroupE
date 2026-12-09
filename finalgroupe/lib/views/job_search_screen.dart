import 'package:flutter/material.dart';

class JobSearchScreen extends StatefulWidget {
  const JobSearchScreen({super.key});

  @override
  State<JobSearchScreen> createState() => _JobSearchScreenState();
}

class _JobSearchScreenState extends State<JobSearchScreen> {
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
                        onPressed: () {setState(() {});}, 
                        child: const Text('Search')) 
                    ]
                  )
                ]
              )
            )
          ),
          Expanded(
            child: ListView.builder(
              itemCount: 10,
              itemBuilder: (context, index) { 
                return const ListTile(title: Text('Placeholder'));}
              ),
          )

        ],
      )
    );
  }
}