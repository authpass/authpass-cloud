import 'package:authpass_cloud_backend/src/util/language.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';

final _system = RegExp(r'\((android|ios|macos|windows|linux|web)\)');
final _appVersion = RegExp(r'^AuthPass/([0-9]{1,4}(?:\.[0-9]{1,4}){1,3})\b');

/// Which kind of device sent [userAgent]. Anybody can claim anything there, so
/// only use this and [appVersionOf] of it, and never the text itself.
UserDeviceSystem deviceSystem(String userAgent) =>
    switch (_system.firstMatch(userAgent.toLowerCase())?.group(1)) {
      final name? => UserDeviceSystem.values.byName(name),
      _ when userAgent.startsWith('Mozilla/') => UserDeviceSystem.web,
      _ => UserDeviceSystem.unknown,
    };

/// The version of AuthPass, for example `2.0.0`.
String? appVersionOf(String userAgent) =>
    _appVersion.firstMatch(userAgent)?.group(1);

/// What to call the device which sent [userAgent], at the start of a sentence.
String deviceName(String userAgent, [Language language = Language.en]) =>
    switch (deviceSystem(userAgent)) {
      UserDeviceSystem.android => language.pick(
        en: 'An Android device',
        de: 'Ein Android-Gerät',
      ),
      UserDeviceSystem.ios => language.pick(
        en: 'An iPhone or iPad',
        de: 'Ein iPhone oder iPad',
      ),
      UserDeviceSystem.macos => language.pick(en: 'A Mac', de: 'Ein Mac'),
      UserDeviceSystem.windows => language.pick(
        en: 'A Windows computer',
        de: 'Ein Windows-Computer',
      ),
      UserDeviceSystem.linux => language.pick(
        en: 'A Linux computer',
        de: 'Ein Linux-Computer',
      ),
      UserDeviceSystem.web => language.pick(
        en: 'A web browser',
        de: 'Ein Webbrowser',
      ),
      UserDeviceSystem.unknown => language.pick(
        en: 'A device',
        de: 'Ein Gerät',
      ),
    };
