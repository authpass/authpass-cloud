import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Stands for whoever sent a request, from the only value of the header which
/// the proxy sets. Returns null if that isn't one address.
///
/// The hash needs the [secret], as there are few enough addresses to try all.
String? hashOfSender(List<String> headerValues, {required String secret}) {
  if (headerValues.length != 1) {
    return null;
  }
  final address = InternetAddress.tryParse(headerValues.single.trim());
  final network = switch (address?.type) {
    InternetAddressType.IPv4 => address!.rawAddress,
    InternetAddressType.IPv6 => _networkOf(address!.rawAddress),
    _ => null,
  };
  return network == null
      ? null
      : Hmac(
          sha256,
          utf8.encode(secret),
        ).convert(utf8.encode('email sender ${network.join('.')}')).toString();
}

/// Everybody has a whole network of IPv6 addresses, so only its part counts.
List<int> _networkOf(List<int> address) {
  final isIPv4 =
      address.take(10).every((byte) => byte == 0) &&
      address[10] == 0xff &&
      address[11] == 0xff;
  return isIPv4 ? address.sublist(12) : address.sublist(0, 8);
}
