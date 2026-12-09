import 'package:csv/csv.dart';
import 'package:flutter/services.dart';

import '../models/ai_career_model.dart';

class AiCareerPresenter {
  AiCareerPresenter({Future<String> Function()? csvLoader})
    : _csvLoader =
          csvLoader ?? (() => rootBundle.loadString('assets/Future_Jobs_AI.csv'));

  final Future<String> Function() _csvLoader;
  List<AiCareerJob> _allJobs = [];
  List<AiCareerJob> _filteredJobs = [];

  List<AiCareerJob> get allJobs => _allJobs;
  List<AiCareerJob> get filteredJobs => _filteredJobs;

  Future<void> loadJobs() async {
    final csvText = await _csvLoader();
    final normalizedCsv = csvText.replaceAll('\r\n', '\n');
    final rows = Csv(lineDelimiter: '\n').decode(normalizedCsv);

    final headers = rows.isEmpty
        ? <String>[]
        : rows.first.map((value) => value.toString().trim()).toList();
    if (headers.length != AiCareerJob.csvHeaders.length ||
        List.generate(
          AiCareerJob.csvHeaders.length,
          (index) => headers[index] != AiCareerJob.csvHeaders[index],
        ).any((isDifferent) => isDifferent)) {
      throw const FormatException('Unexpected AI career CSV format.');
    }

    final jobs = <AiCareerJob>[];
    for (var index = 1; index < rows.length; index++) {
      jobs.add(AiCareerJob.fromCsvRow(rows[index]));
    }
    _allJobs = jobs;
    _filteredJobs = List.of(jobs);
  }

  void searchJobs(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    _filteredJobs = _allJobs
        .where(
          (job) => job.jobTitle.toLowerCase().contains(normalizedQuery),
        )
        .toList();
  }
}
