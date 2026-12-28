/// The languages of emails and web pages.
enum Language {
  en,
  de;

  static const _englishMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _germanMonths = [
    'Januar',
    'Februar',
    'März',
    'April',
    'Mai',
    'Juni',
    'Juli',
    'August',
    'September',
    'Oktober',
    'November',
    'Dezember',
  ];

  /// What browsers and AuthPass prefer, from the header `Accept-Language`.
  /// English if none of the languages there is known.
  static Language of(String? acceptLanguage) {
    var best = (language: en, weight: 0.0);
    for (final part in (acceptLanguage ?? '').split(',')) {
      final [tag, ...parameters] = part.trim().toLowerCase().split(';');
      final language = values.asNameMap()[tag.split('-').first.trim()];
      var weight = 1.0;
      for (final parameter in parameters) {
        if (parameter.trim().split('=') case ['q', final value]) {
          weight = double.tryParse(value) ?? 0;
        }
      }
      if (language != null && weight > best.weight) {
        best = (language: language, weight: weight);
      }
    }
    return best.language;
  }

  /// A day, for example `30 December`.
  String day(DateTime date) => pick(
    en: '${date.day} ${_englishMonths[date.month - 1]}',
    de: '${date.day}. ${_germanMonths[date.month - 1]}',
  );

  /// The text of this language.
  T pick<T>({required T en, required T de}) => switch (this) {
    Language.en => en,
    Language.de => de,
  };
}
