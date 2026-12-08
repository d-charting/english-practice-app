import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';

/// Loads the lesson catalogue. The MVP bundles it as an asset; later it can
/// be fetched from content storage with the same JSON shape.
class ContentRepository {
  ContentRepository({Future<String> Function()? loader})
      : _loader = loader ??
            (() => rootBundle.loadString('assets/content/lessons.json'));

  final Future<String> Function() _loader;
  List<Lesson>? _cache;

  Future<List<Lesson>> lessons() async {
    if (_cache != null) return _cache!;
    final data = jsonDecode(await _loader()) as Map<String, dynamic>;
    _cache = (data['lessons'] as List)
        .map((l) => Lesson.fromJson(l as Map<String, dynamic>))
        .toList();
    return _cache!;
  }
}

final contentRepositoryProvider = Provider((ref) => ContentRepository());

final lessonsProvider = FutureProvider<List<Lesson>>(
    (ref) => ref.watch(contentRepositoryProvider).lessons());
