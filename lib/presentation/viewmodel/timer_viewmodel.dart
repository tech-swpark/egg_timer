import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TimerState {
  final Duration duration;
  final bool isRunning;
  final bool isFinished;

  TimerState({
    required this.duration,
    this.isRunning = false,
    this.isFinished = false,
  });
}

class TimerNotifier extends StateNotifier<TimerState> {
  TimerNotifier() : super(TimerState(duration: Duration.zero));

  StreamSubscription<int>? _tickerSubscription;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isOneMinuteSoundPlayed = false;

  void setDuration(Duration duration) {
    state = TimerState(
      duration: duration,
      isRunning: state.isRunning,
      isFinished: false,
    );
    _isOneMinuteSoundPlayed = false;
  }

  void start() {
    if (state.isRunning || state.duration.inSeconds == 0) return;
    _tickerSubscription?.cancel();
    state = TimerState(
      duration: state.duration,
      isRunning: true,
      isFinished: false,
    );
    _tickerSubscription = Stream.periodic(const Duration(seconds: 1), (x) => x)
        .listen((_) {
          if (state.duration.inSeconds > 0) {
            final newDuration = state.duration - const Duration(seconds: 1);

            if (newDuration.inSeconds == 60 && !_isOneMinuteSoundPlayed) {
              _isOneMinuteSoundPlayed = true;
            }

            state = TimerState(
              duration: newDuration,
              isRunning: newDuration.inSeconds > 0,
              isFinished: newDuration.inSeconds == 0 && newDuration.inMinutes == 0,
            );

            if (newDuration.inSeconds == 0 && newDuration.inMinutes == 0) {
              _tickerSubscription?.cancel();
            }
          }
        });
  }

  void stop() {
    _tickerSubscription?.cancel();
    state = TimerState(
      duration: state.duration,
      isRunning: false,
      isFinished: false,
    );
  }

  void reset() {
    _tickerSubscription?.cancel();
    state = TimerState(
      duration: Duration.zero,
      isRunning: false,
      isFinished: false,
    );
  }

  void dismissFinish() {
    state = TimerState(
      duration: Duration.zero,
      isRunning: false,
      isFinished: false,
    );
  }

  @override
  void dispose() {
    _tickerSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}

final timerProvider =
    StateNotifierProvider.autoDispose<TimerNotifier, TimerState>((ref) {
      return TimerNotifier();
    });
