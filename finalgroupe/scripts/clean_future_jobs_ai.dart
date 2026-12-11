import 'package:csv/csv.dart';
import 'dart:io';

void main() {
  String filePath = 'assets/Future_Jobs_AI.csv';
  String rawText = File(filePath).readAsStringSync();
  rawText = rawText.replaceAll('\r\n', '\n');
  List<List<dynamic>> rawData = Csv(lineDelimiter: '\n').decode(rawText);

  List<dynamic> headerRow = rawData[0];
  List<List<String>> cleanRows = [];
  Set<String> seenRowKeys = {};
  Set<String> jobTitles = {};
  Set<String> countries = {};
  Set<String> experienceLevels = {};
  Set<String> educationLevels = {};
  Set<String> primarySkills = {};
  int totalCount = rawData.length - 1;
  int removedIncomplete = 0;
  int removedInvalid = 0;
  int removedDuplicate = 0;
  for (int i = 1; i < rawData.length; i++) {
    List<dynamic> row = rawData[i];
    if (row.length != 13) {
      removedIncomplete++;
      continue;
    }
    List<String> trimmedRow = [];
    bool hasBlank = false;
    for (var cell in row) {
      String cleanCell = cell.toString().trim();
      if (cleanCell.isEmpty || 
      cleanCell.toLowerCase() == 'null' ||
      cleanCell.toLowerCase() == 'na') {
        hasBlank = true;
      }
      trimmedRow.add(cleanCell);
    } 
    if (hasBlank) {
      removedIncomplete++;
      continue;
    }

    int? year = int.tryParse(trimmedRow[4]);
    double? salary = double.tryParse(trimmedRow[5]);
    double? riskScore = double.tryParse(trimmedRow[6]);
    double? demandScore = double.tryParse(trimmedRow[8]);
    int? openings = int.tryParse(trimmedRow[9]);
    int? survivalClass = int.tryParse(trimmedRow[10]);
    if (year == null ||
        salary == null ||
        riskScore == null ||
        demandScore == null ||
        openings == null ||
        survivalClass == null) {
      removedInvalid++;
      continue;
    }
    if (year < 2015 ||
        year > 2035 ||
        salary <= 0 ||
        riskScore < 0.0 ||
        riskScore > 1.0 ||
        demandScore < 0.0 ||
        demandScore > 100.0 ||
        openings < 0 ||
        survivalClass < 0) {
      removedInvalid++;
      continue;
    }
    String rowKey = trimmedRow.join('|').toLowerCase();
    if (!seenRowKeys.add(rowKey)) {
      removedDuplicate++;
      continue;
    }
    jobTitles.add(trimmedRow[0]);
    countries.add(trimmedRow[1]);
    experienceLevels.add(trimmedRow[2]);
    educationLevels.add(trimmedRow[3]);
    primarySkills.add(trimmedRow[7]);
    cleanRows.add(trimmedRow);
  }
  print('\n--- Distinct Values ---');
  print('Primary Skills (${primarySkills.length}): ${primarySkills.toList()..sort()}');
  print('Job Titles (${jobTitles.length}): ${jobTitles.toList()..sort()}');
  print('Countries (${countries.length}): ${countries.toList()..sort()}');
  print('Experience Levels (${experienceLevels.length}): ${experienceLevels.toList()..sort()}');
  print('Education Levels (${educationLevels.length}): ${educationLevels.toList()..sort()}');
  print('Total initial rows: $totalCount');
  print('Remove for being incomplete: $removedIncomplete');
  print('Removed for being invalid: $removedInvalid');
  print('Removed for being duplicate: $removedDuplicate');
  print('Total clean rows: ${cleanRows.length}');
}