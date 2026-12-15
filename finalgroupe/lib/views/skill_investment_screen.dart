import 'package:flutter/material.dart';
import '../presenters/ai_career_presenter.dart';
import 'package:finalgroupe/widgets/stat_tile.dart';

class SkillInvestmentScreen extends StatefulWidget {
  const SkillInvestmentScreen({super.key, this.siPresenter});
  final AiCareerPresenter? siPresenter;

  @override
  State<SkillInvestmentScreen> createState() => _SkillInvestmentScreenState();
}

class _SkillInvestmentScreenState extends State<SkillInvestmentScreen> {
  late final AiCareerPresenter _presenter;
  bool _isLoading = true;
  String? _selectedSkill;
  final List<String?> _skillOptions = [null, 'AWS', 'Deep Learning', 'Docker', 
                  'Excel', 'Java', 'Python', 'SQL', 'Security', 'Strategy'];
                
  @override
  void initState() {
    super.initState();
    _presenter = widget.siPresenter ?? AiCareerPresenter();
    _loadData();
  }

  Future<void> _loadData() async {
    await _presenter.loadJobs();
    if (!mounted) return;
    setState(() => _isLoading = false);
  }
  @override
  void dispose() {
    super.dispose();
  }

  String formatProportion(String column, String level) {
    final value = _presenter.calcProportion(_selectedSkill, column, level);
    if (value == null) return '—';
    return '${value.toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final totalJobs = _presenter.calcTotal(_selectedSkill) ?? '—';
    final avgSalary = _presenter.calcAverage(_selectedSkill, 'Salary');
    final salaryText = avgSalary == null ? '—' : '\$${avgSalary.toStringAsFixed(0)}';
    final avgRisk = _presenter.calcAverage(_selectedSkill, 'AI Risk Score');
    final riskText = avgRisk == null ? '—' : avgRisk.toStringAsFixed(1);
    final avgDemand = _presenter.calcAverage(_selectedSkill, 'Skill Demand Score');
    final demandText = avgDemand == null ? '—' : avgDemand.toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title:const Text('Skill Investment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Center(
              child: SizedBox(
                width: 240,
                child: DropdownButtonFormField(
                  decoration: const InputDecoration(labelText: 'Primary Skill'),
                  initialValue: _selectedSkill,
                  items: _skillOptions.map((skill) {
                    return DropdownMenuItem<String?>(
                      value: skill,
                      child: Text(skill == null? 'Select Skill': skill),
                    );
                  }).toList(),
                  onChanged: (val) { 
                    setState(() {_selectedSkill = val;}); 
                  },
                )
              )
            ),
            Card(
              margin: const EdgeInsets.only(top: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text('Most Common', style: 
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold))
                    ]),
                    SizedBox(height: 12),
                    Row(children: [
                      const Icon(Icons.work_outline), 
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Job Title')),
                      Text( _presenter.findMostCommon(_selectedSkill, 'Job Title') ?? '—',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blue),
                      )
                    ]),
                    Divider(height: 24),
                    Row(children: [
                      const Icon(Icons.public), 
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Country')),
                      Text( _presenter.findMostCommon(_selectedSkill, 'Country') ?? '—',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blue),
                      )

                    ])
                  ],
                ),
              )
            ),
            Card(
              margin: const EdgeInsets.only(top: 16),
               child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text('Experience and Education', style: 
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ]),
                    SizedBox(height: 12),
                    Text('Education Level', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('PhD: '),
                        Text(formatProportion('Education Level', 'PhD'),
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.purple),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Master: '),
                        Text(formatProportion('Education Level', 'Master'),
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.purple),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Bachelor: '),
                        Text(formatProportion('Education Level', 'Bachelor'),
                            style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.purple),
                        ),
                      ],
                    ),
                    Divider(height: 24),
                    Text('Experience Level', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Senior: '),
                        Text(formatProportion('Experience Level', 'Senior'),
                            style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.purple),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Mid: '),
                        Text(formatProportion('Experience Level', 'Mid'),
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.purple),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                      const Text('Entry: '),
                        Text(formatProportion('Experience Level', 'Entry'),
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.purple),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            ),
            Card(
              margin: const EdgeInsets.only(top: 16),
               child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Averages and Totals', 
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), 
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: StatTile(label: 'Total Jobs', value: totalJobs)),
                        const SizedBox(width: 12),
                        Expanded(child: StatTile(label: 'Average Salary Per Month', value: salaryText)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: StatTile(label: 'AI Risk Score', value: riskText)),
                        const SizedBox(width: 12),
                        Expanded(child: StatTile(label: 'Skill Demand Score', value: demandText)),
                      ],
                    ),
                  ],
                ),
              )
            ),
          ],
        )
      )
    );
  }
}