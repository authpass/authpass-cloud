final _emailAddress = RegExp(
  r'^[^\s\x00-\x1f\x7f@<>()\[\]\\,;:"]+@'
  r'[^\s\x00-\x1f\x7f@<>()\[\]\\,;:"]+\.[^\s\x00-\x1f\x7f@<>()\[\]\\,;:".]+$',
);

/// Whether [value] looks like an email address. Only the email itself shows
/// whether it exists.
bool isEmailAddress(String value) =>
    value.length <= 254 && _emailAddress.hasMatch(value);

/// Enough of [address] to recognize the own one, for example `a…@example.org`.
String shortenAddress(String address) =>
    '${address.substring(0, 1)}…${address.substring(address.lastIndexOf('@'))}';
