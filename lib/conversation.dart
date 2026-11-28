import 'dart:convert';

import 'package:flutter/services.dart';

enum VoiceMood { cheerful, playful, curious, calm, cozy, gentle }

class ConversationLine {
  const ConversationLine({
    required this.id,
    required this.text,
    required this.mood,
    required this.milliseconds,
    required this.mouthFrames,
  });

  final String id;
  final String text;
  final VoiceMood mood;
  final int milliseconds;
  final List<int> mouthFrames;

  int get displayMilliseconds => milliseconds + 380;

  double mouthAt(double elapsedMilliseconds) {
    final frame = elapsedMilliseconds / 50;
    final index = frame.floor();
    if (index >= mouthFrames.length || elapsedMilliseconds >= milliseconds) {
      return 0;
    }
    final current = mouthFrames[index];
    final next = index + 1 < mouthFrames.length ? mouthFrames[index + 1] : 0;
    return (current + (next - current) * (frame - index)) / 9;
  }
}

class _Topic {
  _Topic(this.id, List<String> keywords, this.lines)
    : keywords = keywords
          .map((word) => RegExp(r'\b' + RegExp.escape(word) + r'\b'))
          .toList();

  final String id;
  final List<RegExp> keywords;
  final List<ConversationLine> lines;
}

class ConversationBook {
  ConversationBook._(this._topics);

  factory ConversationBook.fromJson(String source) {
    final rows = jsonDecode(source) as List<dynamic>;
    final topics = <String, _Topic>{};
    for (final row in rows.cast<Map<String, dynamic>>()) {
      final id = row['id'] as String;
      final mood = VoiceMood.values.byName(row['mood'] as String);
      final lines = (row['lines'] as List).cast<Map<String, dynamic>>();
      topics[id] = _Topic(
        id,
        (row['keywords'] as List).cast<String>(),
        lines
            .map(
              (line) => ConversationLine(
                id: line['id'] as String,
                text: line['text'] as String,
                mood: mood,
                milliseconds: line['ms'] as int,
                mouthFrames: (line['mouth'] as List).cast<int>(),
              ),
            )
            .toList(growable: false),
      );
    }
    return ConversationBook._(topics);
  }

  static Future<ConversationBook> load() async => ConversationBook.fromJson(
    await rootBundle.loadString('assets/conversations.json'),
  );

  final Map<String, _Topic> _topics;
  Iterable<ConversationLine> get lines =>
      _topics.values.expand((topic) => topic.lines);
}

class ConversationSession {
  ConversationSession(this.book);
  final ConversationBook book;
  final _nextLine = <String, int>{};
  String? _previousTopic;

  static final _words = RegExp(r"[a-z]+");
  static final _followUp = RegExp(
    r'^(another( one)?|one more|tell me more|more|again|next one|yes please)$',
  );
  static final _distress = RegExp(
    r"\b(hurt myself|kill myself|end my life|want to die|self harm)\b",
  );
  static final _negative = RegExp(
    r"\b(not happy|not okay|not fine|feel awful|feeling blue|feel blue)\b",
  );
  static const _priority = [
    'joke',
    'story',
    'jump',
    'sad',
    'worry',
    'sleep',
    'happy',
    'goodbye',
    'name',
    'help',
    'thanks',
    'school',
    'sports',
    'music',
    'weather',
    'space',
    'colors',
    'food',
    'friends',
    'bored',
    'animals',
    'cats',
    'hello',
  ];

  ConversationLine? reply(String message) {
    final normalized = _words
        .allMatches(message.toLowerCase())
        .map((m) => m[0]!)
        .join(' ');
    if (normalized.isEmpty) return null;
    final topic = _select(normalized);
    final index = _nextLine[topic.id] ?? 0;
    _nextLine[topic.id] = (index + 1) % topic.lines.length;
    if (topic.id != 'fallback') _previousTopic = topic.id;
    return topic.lines[index];
  }

  _Topic _select(String message) {
    final topics = book._topics;
    if (_distress.hasMatch(message) || _negative.hasMatch(message)) {
      return topics['sad']!;
    }
    final previous = _previousTopic;
    if (previous != null && _followUp.hasMatch(message)) {
      return topics[previous]!;
    }
    for (final key in _priority) {
      final topic = topics[key];
      if (topic != null &&
          topic.keywords.any((pattern) => pattern.hasMatch(message))) {
        return topic;
      }
    }
    return topics['fallback']!;
  }
}
