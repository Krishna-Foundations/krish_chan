import 'package:encrypt/encrypt.dart' as enc;
import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

class EncryptionService {
  late final enc.Encrypter encrypter;
  late final enc.IV iv;

  EncryptionService(String roomCode) {
    final keyBytes = sha256.convert(utf8.encode(roomCode)).bytes;
final key = enc.Key(Uint8List.fromList(keyBytes.sublist(0, 32)));

    encrypter = enc.Encrypter(enc.AES(key));
    iv = enc.IV.fromLength(16);
  }

  String encrypt(String text) {
    return encrypter.encrypt(text, iv: iv).base64;
  }

  String decrypt(String base64Text) {
    return encrypter.decrypt(enc.Encrypted.fromBase64(base64Text), iv: iv);
  }
}
