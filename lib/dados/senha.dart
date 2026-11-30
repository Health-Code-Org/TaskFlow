import 'dart:convert';

import 'package:crypto/crypto.dart';

String gerarHash(String senha) {
  return sha256.convert(utf8.encode(senha)).toString();
}
