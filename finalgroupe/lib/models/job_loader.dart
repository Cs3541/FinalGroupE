import 'package:flutter/services.dart';
import 'job_listing_model.dart';
import 'package:csv/csv.dart';

class JobLoader{ 
  List<JobListing>? _savedJobListings;

  Future<List<JobListing>> loadJobListings() async {
    if (_savedJobListings != null) {
      return _savedJobListings!;
    }
    List<JobListing> listings = [];
    String csvAsString = await rootBundle.loadString('assets/SE_Salaries.csv');
    String fixedCsvString = csvAsString.replaceAll('\r\n', '\n');
    List<List<dynamic>> stringRows = Csv(lineDelimiter: '\n').decode(fixedCsvString);
    for (int i = 1; i < stringRows.length; i++) {
      List<dynamic> currentRow = stringRows[i];
      if (currentRow.length == 6) {
        JobListing jobListing = JobListing.fromCsvRow(currentRow);
        listings.add(jobListing);
      }
    }
    _savedJobListings = listings;
    return _savedJobListings!;
  }
}