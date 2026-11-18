class CalScreen {
  const CalScreen({
    required this.id,
    required this.name,
    required this.how,
    required this.pass,
    required this.onFail,
    required this.locks,
    required this.retest,
    required this.retestDays,
  });

  final String id;
  final String name;
  final String how;
  final String pass;
  final String onFail;
  final String locks;
  final String retest;
  final int? retestDays;

  bool get isQuestionnaire => how.startsWith('Ask');
}
