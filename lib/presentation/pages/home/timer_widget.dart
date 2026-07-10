import 'dart:async';
import 'package:flutter/material.dart';

class PomodoroTimerWidget extends StatefulWidget {
  const PomodoroTimerWidget({Key? key}) : super(key: key);

  @override
  State<PomodoroTimerWidget> createState() => _PomodoroTimerWidgetState();
}

class _PomodoroTimerWidgetState extends State<PomodoroTimerWidget> {
  int _secondsRemaining = 1500; // 25 minutes default execution interval
  Timer? _timer;
  bool _isRunning = false;

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_secondsRemaining > 0) {
          setState(() => _secondsRemaining--);
        } else {
          _timer?.cancel();
        }
      });
    }
    setState(() => _isRunning = !_isRunning);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int mins = _secondsRemaining ~/ 60;
    int secs = _secondsRemaining % 60;
    return Card(
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Focus Engine Active: ${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            IconButton(
              icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow, color: Theme.of(context).primaryColor),
              onPressed: _toggleTimer,
            )
          ],
        ),
      ),
    );
  }
}