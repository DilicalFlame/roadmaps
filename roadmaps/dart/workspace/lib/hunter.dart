/// Your own library. The second time you write the same helper in a quest,
/// move it here with a doc comment and a test, and import
/// `package:hunter/hunter.dart` from your quests.
library;

/// Splits [text] into lower case words, dropping punctuation and digits.
List<String> words(String text) => RegExp(r"[a-zA-Z']+")
    .allMatches(text.toLowerCase())
    .map((m) => m[0]!)
    .toList();
