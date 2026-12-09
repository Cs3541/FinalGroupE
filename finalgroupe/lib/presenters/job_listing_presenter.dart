import '../models/job_listing_model.dart';
import '../models/job_loader.dart';

class JobListingPresenter {
  final _jobLoader = JobLoader();
  List<JobListing> _allListings = [];
  List<JobListing> _filteredListings = [];

  List<JobListing> get allListings => _allListings;
  List<JobListing> get filteredListings => _filteredListings;

  Future<void> loadJobListings() async {
    _allListings = await _jobLoader.loadJobListings();
    _filteredListings = List.from(_allListings);
  }

  bool matchesText(JobListing job, String query, String column) {
    query = query.toLowerCase().trim();
    if (query.isEmpty) {return true;}
    if (column == 'Company') {
      return job.company.toLowerCase().contains(query);
    } else if  (column == 'Job Title') {
      return job.jobTitle.toLowerCase().contains(query);
    } else if (column == 'Location') {
      return job.location.toLowerCase().contains(query);
    }
    return false;
  }

  bool matchesScore(JobListing job, int? minScore,) {
    if (minScore == null) {return true;}
    return job.companyScore != null && job.companyScore! >= minScore;

  }

  bool matchesDays(JobListing job, int? maxDays,) {
    if (maxDays == null) {return true;}
    String parse = job.date.replaceAll('d', '');
    int? jobDays = int.tryParse(parse);
    return jobDays != null && jobDays <= maxDays;
  }

  bool matchesMinSalary(JobListing job, int? minSalary) {
    if (minSalary == null) {return true;}
    if (!job.salary.toUpperCase().contains('K')) {
      return false;
    }
    String firstPart = job.salary.toUpperCase().split('K')[0];
    String parse = firstPart.replaceAll('\$', '').trim();
    int? jobSalary = int.tryParse(parse);
    return jobSalary != null && jobSalary >= minSalary;
  }
  void filterSearch(String companyText, int? selectedScore, 
  String jobTitleText, String locationText, int? selectedDays, int? minSalary) {
    List<JobListing> results = [];
    for (JobListing j in _allListings) {
      bool matchesCompany = matchesText(j, companyText, 'Company');
      bool matchesJobTitle = matchesText(j, jobTitleText, 'Job Title');
      bool matchesLocation = matchesText(j, locationText, 'Location');
      bool scoreSameOrMore = matchesScore(j, selectedScore);
      bool daysSameOrLess = matchesDays(j, selectedDays);
      bool salarySameOrMore = matchesMinSalary(j, minSalary);
      if (matchesCompany && matchesJobTitle && matchesLocation
        && scoreSameOrMore && daysSameOrLess && salarySameOrMore) {
          results.add(j);
      }
    }
    _filteredListings = results;
  }
}
