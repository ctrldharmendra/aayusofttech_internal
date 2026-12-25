import 'package:aayuemployeetracking/models/chats/chat_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('chat timestamp parser treats API values as UTC', () {
    final parsed = parseChatUtc('2026-12-24T08:03:48.2543701');
    expect(parsed, isNotNull);
    expect(parsed!.isUtc, isTrue);
    expect(parsed.hour, 8);
  });
}
