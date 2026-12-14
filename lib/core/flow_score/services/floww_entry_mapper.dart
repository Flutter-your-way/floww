import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';

class FlowwEntryMapper {
  const FlowwEntryMapper._();

  static DailyFlowEntry entryOf(
    FlowwDay day, {
    required DateTime date,
    required bool isActive,
    required bool isRestDay,
    DailyFlowEntry? stored,
  }) => DailyFlowEntry(
    date: date,
    score: day.score ?? 0,
    workoutScore: 0,
    habitScore: 0,
    nutritionScore: 0,
    readinessScore: day.body.score ?? 0,
    isActive: isActive,
    isRestDay: isRestDay,
    version: DailyFlowEntry.currentVersion,
    body: day.body.score,
    fuel: day.fuel.score,
    balance: day.balance.score,
    strainDebit: day.strain.debit,
    state: day.state,
    wakeState: stored?.wakeState ?? (day.body.hasData ? day.state : null),
    confidence: day.confidence.name,
    hasScore: day.hasScore,
    caps: [for (final cap in day.caps) cap.name],
  );
}
