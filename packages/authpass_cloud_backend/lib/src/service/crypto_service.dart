import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:uuid/data.dart';
import 'package:uuid/rng.dart';
import 'package:uuid/uuid.dart';

enum TokenType { emailConfirm, authToken, fileToken }

// since these are byte lengths, and we *always* use the base64 encoded
// version, make sure it is divisible by 3..
// (or we remove padding.. but that sounds redundant)
int _tokenTypeByteLength(TokenType type) => switch (type) {
  TokenType.emailConfirm => 33,
  TokenType.authToken => 510,
  TokenType.fileToken => 63,
};

class CryptoService {
  final Random _random = Random.secure();
  final Uuid _uuid = Uuid(goptions: GlobalOptions(CryptoRNG()));

  //  static const _addressLength = 32;
  // for now limit length to 10 characters, that should be more than enough.
  static const _addressLength = 10;
  //  static const _addressCharacters = 'abcdefghijklmnopqrstuvwxyz0123456789._-+';
  static const _addressCharacters = 'abcdefghijklmnopqrstuvwxyz0123456789';

  String createSecureUuid() => _uuid.v4();

  String createSecureToken({int? length, required TokenType type}) {
    final byteLength = length == null
        ? _tokenTypeByteLength(type)
        : length ~/ 4 * 3;
    final list = Uint8List(byteLength);
    for (var i = 0; i < byteLength; i++) {
      list[i] = _random.nextInt(256);
    }
    final token = base64Url.encode(list);
    assert(length == null || token.length == length);
    return token;
  }

  /// Digits to type, for an email.
  String createCode(int length) => [
    for (var i = 0; i < length; i++) ...[_random.nextInt(10)],
  ].join();

  String createRandomAddress() {
    final address = String.fromCharCodes(
      Iterable.generate(
        _addressLength,
        (_) => _addressCharacters.codeUnitAt(
          _random.nextInt(_addressCharacters.length),
        ),
      ),
    );
    return address;
  }
}
