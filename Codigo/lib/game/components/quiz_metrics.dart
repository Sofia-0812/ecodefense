class QuizMetrics {
  static int _answered = 0;
  static int _correct = 0;
  static int _incorrect = 0;

  static void reset() {
    _answered = 0;
    _correct = 0;
    _incorrect = 0;
  }

  static void incrementAnswered() {
    _answered++;
  }

  static void incrementCorrect() {
    _correct++;
  }

  static void incrementIncorrect() {
    _incorrect++;
  }
  
  static Map<String, int> getMetrics() {
    return {
      'answered': _answered,
      'correct': _correct,
      'incorrect': _incorrect,
    };
  }
}
