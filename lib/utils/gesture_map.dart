class GestureMap {
  static const Map<int, String> gestures = {
    0: 'HELLO',
    1: 'THANK YOU',
    2: 'YES',
    3: 'NO',
    4: 'HELP',
  };

  static String getWord(int id) {
    return gestures[id] ?? 'UNKNOWN';
  }
}
