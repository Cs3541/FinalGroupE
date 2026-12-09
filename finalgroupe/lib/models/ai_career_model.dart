class AiCareerJob {
  const AiCareerJob({
    required this.jobTitle,
    required this.experienceLevel,
    required this.educationRequirement,
    required this.salary,
  });

  final String jobTitle;
  final String experienceLevel;
  final String educationRequirement;
  final double salary;

  factory AiCareerJob.fromCsvRow(List<dynamic> row) {
    if (row.length < 6) {
      throw const FormatException('AI career CSV row has fewer than 6 columns.');
    }

    final jobTitle = row[0].toString().trim();
    final experienceLevel = row[2].toString().trim();
    final educationRequirement = row[3].toString().trim();
    final salary = double.tryParse(row[5].toString().trim());

    if (jobTitle.isEmpty ||
        experienceLevel.isEmpty ||
        educationRequirement.isEmpty ||
        salary == null ||
        !salary.isFinite) {
      throw const FormatException('AI career CSV row contains invalid job data.');
    }

    return AiCareerJob(
      jobTitle: jobTitle,
      experienceLevel: experienceLevel,
      educationRequirement: educationRequirement,
      salary: salary,
    );
  }
}
