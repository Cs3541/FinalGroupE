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

  String? findMostCommon(String? skill, String column) {
    if (skill == null) {return null;}
    final Map<String, int> counts = {};
    for (AiCareerJob j in _allJobs) {
      if (j.primarySkill == skill) {
        String key;
        if (column == 'Job Title') {
          key = j.jobTitle;
        } else if (column == 'Country') {
          key = j.country;
        } else {
          return null;
        }
        counts[key] = (counts[key] ?? 0) + j.jobOpenings;  
        
      }
    }
    String? mostCommonJob;
    int maxCount = 0;
    counts.forEach((jt, c) {
      if (c >= maxCount) {
        maxCount = c;
        mostCommonJob = jt;
      }
    });
    if (maxCount == 0){ return null;}
    return mostCommonJob;
  }

  double? calcProportion(String? skill, String column, String level) {
    int skillTotal = 0;
    int levelTotal = 0;
    for (AiCareerJob j in _allJobs) {
      if (j.primarySkill == skill) {
        skillTotal = skillTotal + j.jobOpenings;
        if (column == 'Education Level') {
          if (j.educationLevel == level) {
            levelTotal = levelTotal + j.jobOpenings;
          } 
        } else if (column == 'Experience Level') {
          if (j.experienceLevel == level) {
            levelTotal = levelTotal + j.jobOpenings;
          }
        } 
      }
    }
    if (skillTotal == 0){return null;}  
    return (levelTotal/skillTotal)*100;
  }

  double? calcAverage(String? skill, String column) {
    if (skill == null) {return null;}
    int skillTotal = 0;
    double columnTotal = 0;
    for (AiCareerJob j in _allJobs) {
      if (j.primarySkill == skill) {
        skillTotal += j.jobOpenings;
        if (column == 'Salary') {
          columnTotal += j.jobOpenings * j.salary;
        } else if (column == 'AI Risk Score') {
          columnTotal += j.jobOpenings * j.aiRiskScore;
        } else if (column == 'Skill Demand Score') {
          columnTotal += j.jobOpenings * j.skillDemandScore;
        }
      }
    }
    if (skillTotal == 0){return null;}
    return columnTotal/skillTotal;
    
  }

  String? calcTotal(String? skill){
    if (skill == null){return null;}
    int totalOpenings = 0;
    for (AiCareerJob j in _allJobs) {
      if (j.primarySkill == skill) {
        totalOpenings = totalOpenings + j.jobOpenings;
      }
    }
    if (totalOpenings == 0) { return null; }
    if (totalOpenings < 100000) {
      return totalOpenings.toString();
    }
    else if (100000 <= totalOpenings && totalOpenings < 1000000) {
      return '${(totalOpenings / 1000).toStringAsFixed(1)}K';
    } else {
       return '${(totalOpenings / 1000000).toStringAsFixed(1)}M';
    }
  }
}
