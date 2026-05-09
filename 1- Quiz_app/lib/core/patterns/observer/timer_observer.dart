import 'dart:async';
import 'package:flutter/foundation.dart';

// Subject
class QuizTimer extends ChangeNotifier {
  int _timeLeft = 30;
  Timer? _timer;

  int get timeLeft => _timeLeft;
  bool get isTimeUp => _timeLeft <= 0;

  void startTimer(int seconds) {
    _timeLeft = seconds;
    notifyListeners();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        _timeLeft--;
        notifyListeners();
      } else {
        _timer?.cancel();
        notifyListeners(); // Notify time is up
      }
    });
  }

  void stopTimer() {
    _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
