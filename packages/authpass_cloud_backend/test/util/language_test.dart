import 'package:authpass_cloud_backend/src/util/language.dart';
import 'package:test/test.dart';

void main() {
  test('the language is the first one which is known', () {
    for (final (header, language) in [
      (null, Language.en),
      ('', Language.en),
      ('de', Language.de),
      ('de-AT,de;q=0.9,en;q=0.8', Language.de),
      ('DE-de', Language.de),
      ('en-US,en;q=0.9,de;q=0.8', Language.en),
      ('fr,de;q=0.5,en;q=0.3', Language.de),
      ('en;q=0.2, de;q=0.7', Language.de),
      ('de;q=0', Language.en),
      ('fr', Language.en),
      ('*', Language.en),
      (';;q=,=;de;q=x', Language.en),
    ]) {
      expect(Language.of(header), language, reason: '$header');
    }
  });
}
