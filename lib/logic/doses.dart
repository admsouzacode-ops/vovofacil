import 'package:vovofacil/logic/day_key.dart';
import 'package:vovofacil/models/app_state.dart';

const String tookActionId = 'took';

enum DoseState { upcoming, due, taken, missed }

bool isValidTime(String time) {
  return RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(time);
}

List<String> normalizeTimes(Iterable<String> times) {
  final unique = <String>{};
  for (final time in times) {
    if (isValidTime(time)) unique.add(time);
  }
  final sorted = unique.toList()..sort();
  return sorted;
}

String doseKey(String medicineId, String time, DateTime day) {
  return '$medicineId|$time|${dayKey(day)}';
}

String tookPayload(String medicineId, String time) {
  return '$tookActionId|$medicineId|$time';
}

int notificationIdFor(String medicineId, String time) {
  var hash = 0x811c9dc5;
  for (final unit in '$medicineId|$time'.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash == 0 ? 1 : hash;
}

DoseState evaluateDose({
  required DateTime now,
  required String time,
  required bool taken,
}) {
  if (taken) return DoseState.taken;
  final parts = time.split(':');
  if (parts.length != 2) return DoseState.upcoming;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return DoseState.upcoming;
  final scheduled = DateTime(now.year, now.month, now.day, hour, minute);
  if (now.isBefore(scheduled)) return DoseState.upcoming;
  if (now.difference(scheduled) >= const Duration(minutes: 30)) {
    return DoseState.missed;
  }
  return DoseState.due;
}

String doseStateLabel(DoseState state) {
  return switch (state) {
    DoseState.upcoming => 'Mais tarde',
    DoseState.due => 'Agora',
    DoseState.taken => 'Tomado',
    DoseState.missed => 'Não tomou',
  };
}

bool hasMissedDose(AppStateData state, DateTime now) {
  for (final medicine in state.medicines) {
    for (final time in medicine.times) {
      final taken = state.takenDoses.contains(doseKey(medicine.id, time, now));
      if (evaluateDose(now: now, time: time, taken: taken) ==
          DoseState.missed) {
        return true;
      }
    }
  }
  return false;
}

/// Returns an updated state when [payload] is `took|medicineId|HH:mm`.
AppStateData? applyTakenPayload(
  AppStateData state,
  String payload,
  DateTime now,
) {
  final parts = payload.split('|');
  if (parts.length != 3 || parts[0] != tookActionId) return null;
  final medicineId = parts[1];
  final time = parts[2];
  if (medicineId.isEmpty || !isValidTime(time)) return null;
  final key = doseKey(medicineId, time, now);
  if (state.takenDoses.contains(key)) return state;
  return state.copyWith(takenDoses: {...state.takenDoses, key});
}
