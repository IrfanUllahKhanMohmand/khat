import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/entities/pashto_letter.dart';

class LetterRepository {
  const LetterRepository();

  Future<List<PashtoLetter>> loadAll() async {
    final raw = await rootBundle.loadString('assets/data/letters.json');
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => PashtoLetter.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
