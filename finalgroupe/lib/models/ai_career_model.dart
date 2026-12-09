class AiCareerJob {
  const AiCareerJob({
    required this.jobTitle,
    required this.country,
    required this.experienceLevel,
    required this.educationLevel,
    required this.year,
    required this.salary,
    required this.aiRiskScore,
    required this.primarySkill,
    required this.skillDemandScore,
    required this.jobOpenings,
    required this.jobSurvivalClass,
    required this.salaryBucket,
    required this.aiRiskCategory,
  });

  static const csvHeaders = [
    'job_title',
    'country',
    'experience_level',
    'education_level',
    'year',
    'salary',
    'ai_risk_score',
    'primary_skill',
    'skill_demand_score',
    'job_openings',
    'job_survival_class',
    'salary_bucket',
    'ai_risk_category',
  ];

  final String jobTitle;
  final String country;
  final String experienceLevel;
  final String educationLevel;
  final int year;
  final double salary;
  final double aiRiskScore;
  final String primarySkill;
  final double skillDemandScore;
  final int jobOpenings;
  final int jobSurvivalClass;
  final String salaryBucket;
  final String aiRiskCategory;

  factory AiCareerJob.fromCsvRow(List<dynamic> row) {
    if (row.length != csvHeaders.length) {
      throw FormatException(
        'AI career CSV row has ${row.length} columns; '
        '${csvHeaders.length} were expected.',
      );
    }

    final values = row.map((value) => value.toString().trim()).toList();
    if (values.any((value) => value.isEmpty)) {
      throw const FormatException('AI career CSV row contains an empty value.');
    }

    int parseInteger(int index, String columnName) {
      final value = int.tryParse(values[index]);
      if (value == null) {
        throw FormatException('Invalid integer in AI career CSV: $columnName.');
      }
      return value;
    }

    double parseNumber(int index, String columnName) {
      final value = double.tryParse(values[index]);
      if (value == null || !value.isFinite) {
        throw FormatException('Invalid number in AI career CSV: $columnName.');
      }
      return value;
    }

    return AiCareerJob(
      jobTitle: values[0],
      country: values[1],
      experienceLevel: values[2],
      educationLevel: values[3],
      year: parseInteger(4, 'year'),
      salary: parseNumber(5, 'salary'),
      aiRiskScore: parseNumber(6, 'ai_risk_score'),
      primarySkill: values[7],
      skillDemandScore: parseNumber(8, 'skill_demand_score'),
      jobOpenings: parseInteger(9, 'job_openings'),
      jobSurvivalClass: parseInteger(10, 'job_survival_class'),
      salaryBucket: values[11],
      aiRiskCategory: values[12],
    );
  }
}
