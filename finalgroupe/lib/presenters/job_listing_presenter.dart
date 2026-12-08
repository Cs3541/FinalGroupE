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
}
