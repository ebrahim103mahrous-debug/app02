abstract class QuizState {
  void nextAction(QuizContext context);
}

class QuizContext {
  QuizState _state;
  QuizContext(this._state);

  void setState(QuizState state) {
    _state = state;
  }

  QuizState get state => _state;

  void performAction() {
    _state.nextAction(this);
  }
}

class QuizNotStartedState implements QuizState {
  @override
  void nextAction(QuizContext context) {
    context.setState(QuizInProgressState());
  }
}

class QuizInProgressState implements QuizState {
  @override
  void nextAction(QuizContext context) {
    context.setState(QuizFinishedState());
  }
}

class QuizFinishedState implements QuizState {
  @override
  void nextAction(QuizContext context) {
    context.setState(QuizNotStartedState());
  }
}
