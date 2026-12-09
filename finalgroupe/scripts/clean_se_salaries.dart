import 'package:csv/csv.dart';
import 'dart:io';

void main() {
  String filePath = 'assets/SE_Salaries.csv';
  String rawText = File(filePath).readAsStringSync();
  rawText = rawText.replaceAll('\r\n', '\n');
  List<List<dynamic>> rawData = Csv(lineDelimiter: '\n').decode(rawText);

  List<dynamic> headerRow = rawData[0];
  List<List<String>> cleanRows = [];
  Set<String> seenRowKeys = {};
  int totalCount = rawData.length - 1;
  int removedIncomplete = 0;
  int removedInvalid = 0;
  int removedDuplicate = 0;
  int imputedCount = 0;
  for (int i = 1; i < rawData.length; i++) {
    List<dynamic> row = rawData[i];
    if (row.length != 6) {
      print('Row ${i + 1} [wrong length: ${row.length}]: $row');
      removedIncomplete++;
      continue;
    }
   
    List<String> trimmedRow = [];
    for (var cell in row) {
      String cleanCell = cell.toString().trim();
      String lower = cleanCell.toLowerCase();
      if (lower == 'null' || lower == 'na') {
        cleanCell = '';
      }
      trimmedRow.add(cleanCell);
    }

    if (trimmedRow[0].isEmpty || trimmedRow[2].isEmpty || trimmedRow[5].isEmpty) {
      removedIncomplete++;
      continue;
    }

    bool wasImputed = false;
    if (trimmedRow[1].isEmpty) {
      trimmedRow[1] = '-1';
      wasImputed = true;
    }
    if (trimmedRow[3].isEmpty) {
      trimmedRow[3] = 'Location not listed';
      wasImputed = true;
    }
    if (trimmedRow[4].isEmpty) {
      trimmedRow[4] = 'Date not listed';
      wasImputed = true;
    } else if (trimmedRow[4].toLowerCase() == '24h') {
      trimmedRow[4] = '1d';
    }
    if (wasImputed) imputedCount++;

    double? companyScore = double.tryParse(trimmedRow[1]);
    if (companyScore == null ||
        (companyScore != -1.0 && (companyScore < 0.0 || companyScore > 5.0))) {
      removedInvalid++;
      continue;
    }

    String rowKey = trimmedRow.join('|').toLowerCase();
    if (!seenRowKeys.add(rowKey)) {
      removedDuplicate++;
      continue;
    }

    cleanRows.add(trimmedRow);
  }

  // List<List<dynamic>> finalRows = [headerRow, ...cleanRows];
  // String encodedCsv = Csv(lineDelimiter: '\n').encode(finalRows);
  // File(filePath).writeAsStringSync(encodedCsv);

  print('Total initial rows: $totalCount');
  print('Removed (missing main fields): $removedIncomplete');
  print('Removed (invalid rating): $removedInvalid');
  print('Removed (duplicates): $removedDuplicate');
  print('Rows kept with imputed metadata: $imputedCount');
  print('Total clean rows: ${cleanRows.length}');
  Set<String> uniqueSalaries = {};
  for (var row in cleanRows) {
    uniqueSalaries.add(row[5]);
  }
  List<String> sortedSalaries = uniqueSalaries.toList()..sort();

  print('\n=== ${headerRow[5]} (${sortedSalaries.length} unique values) ===');
  for (var salary in sortedSalaries) {
    print('  $salary');
  }
}