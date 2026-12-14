class AgePolicy {
  AgePolicy._();

  static const int minimumAge = 18;
  static const int olderAdultAge = 50;
  static const int oldestAge = 100;
  static const String birthDateId = 'dob';
  static final DateTime defaultBirthDate = DateTime(2000, 1, 1);

  static DateTime? birthDateOf(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static int? ageOf(Object? dob, {DateTime? now}) {
    final born = birthDateOf(dob);
    if (born == null) return null;
    final today = now ?? DateTime.now();
    var age = today.year - born.year;
    if (today.month < born.month ||
        (today.month == born.month && today.day < born.day)) {
      age--;
    }
    return age;
  }

  static bool isMinor(Object? dob, {DateTime? now}) {
    final age = ageOf(dob, now: now);
    return age != null && age < minimumAge;
  }

  static bool isOlderAdult(Object? dob, {DateTime? now}) {
    final age = ageOf(dob, now: now);
    return age != null && age >= olderAdultAge;
  }

  static DateTime latestAdultBirthDate({DateTime? now}) {
    final today = now ?? DateTime.now();
    return DateTime(today.year - minimumAge, today.month, today.day);
  }

  static DateTime latestPickableDate({DateTime? now}) {
    final today = now ?? DateTime.now();
    return DateTime(today.year, today.month, today.day, 23, 59);
  }

  static DateTime earliestBirthDate({DateTime? now}) {
    final today = now ?? DateTime.now();
    return DateTime(today.year - oldestAge, 1, 1);
  }
}
