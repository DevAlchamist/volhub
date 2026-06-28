import 'dart:convert';

import 'package:flutter/services.dart';

class JsonAssetDataSource {
  final Map<String, dynamic> _cache = {};

  Future<Map<String, dynamic>> loadJson(String path) async {
    if (_cache.containsKey(path)) {
      return _cache[path]! as Map<String, dynamic>;
    }
    final raw = await rootBundle.loadString(path);
    final decoded = json.decode(raw) as Map<String, dynamic>;
    _cache[path] = decoded;
    return decoded;
  }

  void clearCache() => _cache.clear();
}
