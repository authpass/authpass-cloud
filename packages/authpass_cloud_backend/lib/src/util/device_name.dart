final _system = RegExp(r'\((android|ios|macos|windows|linux|web)\)');

/// What to call the device which sent [userAgent], at the start of a sentence.
/// Anybody can claim anything there, so nothing of it is shown.
String deviceName(String userAgent) =>
    switch (_system.firstMatch(userAgent.toLowerCase())?.group(1)) {
      'android' => 'An Android device',
      'ios' => 'An iPhone or iPad',
      'macos' => 'A Mac',
      'windows' => 'A Windows computer',
      'linux' => 'A Linux computer',
      'web' => 'A web browser',
      _ when userAgent.startsWith('Mozilla/') => 'A web browser',
      _ => 'A device',
    };
