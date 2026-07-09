import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:convert/convert.dart';
import 'package:pointycastle/export.dart';

class CryptoHelper {
  /// Generate random bytes
  static Uint8List _randomBytes(int length) {
    final rnd = Random.secure();
    return Uint8List.fromList(List.generate(length, (_) => rnd.nextInt(256)));
  }

  /// Generate AES 256 Key
  static Uint8List generateAESKey() => _randomBytes(32); // 256 bit

  /// Generate IV
  static Uint8List generateIV() => _randomBytes(16);

  /// Encrypt String using AES CBC
  static String encrypt(String plainText, Uint8List key, Uint8List iv) {
    final padded = _pkcs7Pad(Uint8List.fromList(utf8.encode(plainText)));

    final cipher = CBCBlockCipher(AESEngine())
      ..init(true, ParametersWithIV(KeyParameter(key), iv));

    final encrypted =
    Uint8List(padded.length);

    for (int offset = 0; offset < padded.length; offset += 16) {
      cipher.processBlock(padded, offset, encrypted, offset);
    }

    return base64Encode(encrypted);
  }

  /// Decrypt AES CBC
  static String decrypt(String cipherBase64, Uint8List key, Uint8List iv) {
    final cipherBytes = base64Decode(cipherBase64);

    final cipher = CBCBlockCipher(AESEngine())
      ..init(false, ParametersWithIV(KeyParameter(key), iv));

    final decrypted =
    Uint8List(cipherBytes.length);

    for (int offset = 0; offset < cipherBytes.length; offset += 16) {
      cipher.processBlock(cipherBytes, offset, decrypted, offset);
    }

    final unpadded = _pkcs7Unpad(decrypted);
    return utf8.decode(unpadded);
  }

  /// PKCS7 Padding
  static Uint8List _pkcs7Pad(Uint8List bytes) {
    final pad = 16 - (bytes.length % 16);
    return Uint8List.fromList([...bytes, ...List.filled(pad, pad)]);
  }

  static Uint8List _pkcs7Unpad(Uint8List bytes) {
    final pad = bytes.last;
    return bytes.sublist(0, bytes.length - pad);
  }
}
