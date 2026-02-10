class SentenceService {
  final List<String> _words = [];

  String addWord(String word) {
    _words.add(word);
    return getSentence();
  }

  String deleteLast() {
    if (_words.isNotEmpty) {
      _words.removeLast();
    }
    return getSentence();
  }

  String clear() {
    _words.clear();
    return '';
  }

  String getSentence() {
    return _words.join(' ');
  }
}
