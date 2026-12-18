class PhaseModel {
  final String name;
  final int phaseNumber;

  PhaseModel({
    required this.name,
    required this.phaseNumber,
  });
}

List<PhaseModel> phases = [
  PhaseModel(name: 'MESSENGER', phaseNumber: 0),
  PhaseModel(name: 'PRE-LITIGATION', phaseNumber: 1),
  PhaseModel(name: 'PLEADINGS', phaseNumber: 2),
  PhaseModel(name: 'NOTICES', phaseNumber: 3),
  PhaseModel(name: 'APPLICATIONS', phaseNumber: 4),
  PhaseModel(name: 'COURT APPEARANCES', phaseNumber: 5),
];
