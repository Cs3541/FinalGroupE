import 'package:finalgroupe/presenters/ai_career_presenter.dart';
import 'package:finalgroupe/views/ai_career_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('searches AI job titles and displays career requirements', (
    tester,
  ) async {
    final presenter = AiCareerPresenter(
      csvLoader: () async =>
          '''
job_title,country,experience_level,education_level,year,salary,ai_risk_score,primary_skill,skill_demand_score,job_openings,job_survival_class,salary_bucket,ai_risk_category
Data Scientist,USA,Senior,Master,2022,61931.03,0.32,Python,88,39158,2,High,Medium Risk
Software Engineer,India,Senior,Bachelor,2032,21330.84,0.52,Java,80,7265,1,High,Medium Risk
'''
              .trim(),
    );

    await tester.pumpWidget(
      MaterialApp(home: AiCareerScreen(presenter: presenter)),
    );
    await tester.pumpAndSettle();

    final scientist = presenter.allJobs.first;
    expect(scientist.country, 'USA');
    expect(scientist.experienceLevel, 'Senior');
    expect(scientist.educationLevel, 'Master');
    expect(scientist.year, 2022);
    expect(scientist.salary, 61931.03);
    expect(scientist.aiRiskScore, 0.32);
    expect(scientist.primarySkill, 'Python');
    expect(scientist.skillDemandScore, 88);
    expect(scientist.jobOpenings, 39158);
    expect(scientist.jobSurvivalClass, 2);
    expect(scientist.salaryBucket, 'High');
    expect(scientist.aiRiskCategory, 'Medium Risk');
    expect(find.text('Data Scientist'), findsOneWidget);
    expect(
      find.text('Experience: Senior\nEducation required: Master'),
      findsOneWidget,
    );
    expect(find.text('Salary\n61,931.03'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('ai-career-search')),
      'engineer',
    );
    await tester.pump();

    expect(find.text('Data Scientist'), findsNothing);
    expect(find.text('Software Engineer'), findsOneWidget);
    expect(
      find.text('Experience: Senior\nEducation required: Bachelor'),
      findsOneWidget,
    );
    expect(find.text('Salary\n21,330.84'), findsOneWidget);
  });
}
