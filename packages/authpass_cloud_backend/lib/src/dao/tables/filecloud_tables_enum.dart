enum VersionSignificance {
  firstOfHour,
  firstOfDay,
  firstOfWeek,
  firstOfMonth,
  firstOfQuarter,
  firstOfYear,
  firstVersion;

  static VersionSignificance? forDates(DateTime before, DateTime after) {
    assert(before == after || before.isBefore(after), '$before vs $after');
    if (after.year != before.year) {
      return firstOfYear;
    }
    if (after.month != before.month) {
      return after.month % 4 == 1 ? firstOfQuarter : firstOfMonth;
    }
    if (after.day != before.day) {
      return after.weekday == DateTime.monday ? firstOfWeek : firstOfDay;
    }
    if (after.hour != before.hour) {
      return firstOfHour;
    }
    return null;
  }
}

/// The values the database type was created with. Must never change.
const v11Values = [
  VersionSignificance.firstOfHour,
  VersionSignificance.firstOfDay,
  VersionSignificance.firstOfWeek,
  VersionSignificance.firstOfMonth,
  VersionSignificance.firstOfQuarter,
  VersionSignificance.firstOfYear,
];

enum FileTokenType {
  /// Token used by the original creator.
  creator,

  /// Shared to a specific user.
  user,

  /// Shared to a specific user, readonly.
  userReadonly,

  /// General shared, even for anonymous users.
  share,

  /// General shared, even for anonymous user, without write permission.
  shareReadonly;

  bool get isReadOnly => switch (this) {
    creator || user || share => false,
    userReadonly || shareReadonly => true,
  };
}
