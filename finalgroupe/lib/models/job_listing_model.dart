class JobListing {
  String _company;
  double? _companyScore;
  String _jobTitle;
  String _location;
  String _date;
  String _salary;

  String get company => _company;
  double? get companyScore => _companyScore;
  String get jobTitle => _jobTitle;
  String get location => _location;
  String get date => _date;
  String get salary => _salary;
  
  JobListing({required String company, required double? companyScore, 
           required String jobTitle, required String location, 
           required String date, required String salary}):
    _company = company,
    _companyScore = companyScore,
    _jobTitle = jobTitle,
    _location = location,
    _date = date,
    _salary = salary;
    
  
  factory JobListing.fromCsvRow(List<dynamic> row) {
    String company = row[0].toString();
    double? score = double.tryParse(row[1].toString());
    if (score == -1) {
      score = null;
    }
    String jobTitle = row[2].toString();
    String location = row[3].toString();
    String date = row[4].toString();
    String salary = row[5].toString();
    return JobListing(company: company, companyScore: score, 
    jobTitle: jobTitle, location: location, date: date,
    salary: salary);
  }
}