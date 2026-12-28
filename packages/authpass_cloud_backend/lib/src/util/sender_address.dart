import 'dart:convert';
import 'dart:io';

import 'package:authpass_cloud_backend/src/util/private_ip.dart';
import 'package:crypto/crypto.dart';

/// Stands for whoever sent a request, from the only value of the header which
/// the proxy sets. Returns null if that isn't one address on the internet. An
/// internal one belongs to a proxy, and would stand for everybody.
///
/// The hash needs the [secret], as there are few enough addresses to try all.
String? hashOfSender(List<String> headerValues, {required String secret}) {
  if (headerValues.length != 1) {
    return null;
  }
  final parsed = InternetAddress.tryParse(headerValues.single.trim());
  final address = parsed == null ? null : _withoutMapping(parsed);
  if (address == null || isInternalIp(address)) {
    return null;
  }
  // Everybody has a whole network of IPv6 addresses, so only its part counts.
  final network = address.type == InternetAddressType.IPv6
      ? address.rawAddress.sublist(0, 8)
      : address.rawAddress;
  return Hmac(
    sha256,
    utf8.encode(secret),
  ).convert(utf8.encode('email sender ${network.join('.')}')).toString();
}

/// An IPv4 address can also be written as an IPv6 address.
InternetAddress _withoutMapping(InternetAddress address) {
  final bytes = address.rawAddress;
  final isMapped =
      bytes.length == 16 &&
      bytes.take(10).every((byte) => byte == 0) &&
      bytes[10] == 0xff &&
      bytes[11] == 0xff;
  return isMapped ? InternetAddress.fromRawAddress(bytes.sublist(12)) : address;
}
