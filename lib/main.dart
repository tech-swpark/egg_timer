import 'package:egg_timer/presentation/viewmodel/timer_viewmodel.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]).then((_) {
    runApp(const ProviderScope(child: MyApp()));
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const EggTimerScreen(),
    );
  }
}

class EggTimerScreen extends ConsumerStatefulWidget {
  const EggTimerScreen({super.key});

  @override
  ConsumerState<EggTimerScreen> createState() => _EggTimerScreenState();
}

class _EggTimerScreenState extends ConsumerState<EggTimerScreen> {
  Duration _selectedDuration = Duration.zero;

  void _showTimerPicker() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (BuildContext context) {
        final screenHeight = MediaQuery.of(context).size.height;
        final screenWidth = MediaQuery.of(context).size.width;

        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: screenWidth * 0.5,
            height: screenHeight * 0.6,
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.grey[700]!,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.7),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              children: [
                // Header
                Container(
                  padding: EdgeInsets.all(screenHeight * 0.03),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.grey[700]!,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Text(
                    '시간 설정',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: screenHeight * 0.04,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),

                // Picker
                Expanded(
                  child: CupertinoTheme(
                    data: const CupertinoThemeData(
                      brightness: Brightness.dark,
                    ),
                    child: CupertinoTimerPicker(
                      mode: CupertinoTimerPickerMode.ms,
                      initialTimerDuration: _selectedDuration,
                      itemExtent: screenHeight * 0.08,
                      onTimerDurationChanged: (Duration newDuration) {
                        setState(() {
                          _selectedDuration = newDuration;
                        });
                      },
                    ),
                  ),
                ),

                // Buttons
                Container(
                  padding: EdgeInsets.all(screenHeight * 0.03),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.grey[700]!,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.red,
                            padding: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.025,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            '취소',
                            style: TextStyle(
                              fontSize: screenHeight * 0.05,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final timerNotifier = ref.read(timerProvider.notifier);
                            timerNotifier.setDuration(_selectedDuration);
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.green,
                            padding: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.025,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            '확인',
                            style: TextStyle(
                              fontSize: screenHeight * 0.05,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFinishDialog() {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: screenWidth * 0.7,
            height: screenHeight * 0.7,
            padding: EdgeInsets.all(screenHeight * 0.06),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: Colors.amber,
                width: 5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withValues(alpha: 0.6),
                  blurRadius: 60,
                  spreadRadius: 15,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '스크럼 끝!',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: screenHeight * 0.2,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 12,
                    shadows: [
                      Shadow(
                        color: Colors.amber.withValues(alpha: 0.8),
                        blurRadius: 40,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: screenHeight * 0.08),
                GestureDetector(
                  onTap: () {
                    ref.read(timerProvider.notifier).dismissFinish();
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    '확인',
                    style: TextStyle(
                      color: Colors.amber,
                      fontSize: screenHeight * 0.04,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4, 
                      decorationColor: Colors.amber,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(timerProvider);
    final timerNotifier = ref.read(timerProvider.notifier);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isOneMinuteLeft = timerState.duration.inSeconds <= 60 && timerState.duration.inSeconds > 0;

    // Show finish dialog when timer reaches 0
    if (timerState.isFinished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showFinishDialog();
      });
    }

    return Scaffold(
      body: Container(
        color: Colors.black,
        child: Row(
          children: [
            // Left side: Timer Display
            Expanded( 
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black
                ),
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      if (!timerState.isRunning) {
                        _showTimerPicker();
                      }
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${timerState.duration.inMinutes.toString().padLeft(2, '0')}:${(timerState.duration.inSeconds % 60).toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: screenHeight * 0.4,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 20,
                            fontFamily: 'RobotoMono',  
                            color: isOneMinuteLeft ? Colors.amber : Colors.white,
                            shadows: isOneMinuteLeft
                                ? [
                                    Shadow(
                                      color: Colors.amber.withValues(alpha: 0.8),
                                      blurRadius: 30,
                                    ),
                                  ]
                                : [
                                    Shadow(
                                      color: Colors.white.withValues(alpha: 0.3),
                                      blurRadius: 20,
                                    ),
                                  ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Right side: Control Buttons (Vertical)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.03,
                vertical: screenHeight * 0.1,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildControlButton(
                    onPressed: timerState.isRunning ? null : timerNotifier.start,
                    label: 'START',
                    icon: Icons.play_arrow_rounded,
                    color: Colors.green,
                    screenHeight: screenHeight,
                    screenWidth: screenWidth,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  _buildControlButton(
                    onPressed: timerState.isRunning ? timerNotifier.stop : null,
                    label: 'STOP',
                    icon: Icons.pause_rounded,
                    color: Colors.orange,
                    screenHeight: screenHeight,
                    screenWidth: screenWidth,
                  ),
                  SizedBox(height: screenHeight * 0.04),
                  _buildControlButton(
                    onPressed: timerNotifier.reset,
                    label: 'RESET',
                    icon: Icons.refresh_rounded,
                    color: Colors.red,
                    screenHeight: screenHeight,
                    screenWidth: screenWidth,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required VoidCallback? onPressed,
    required String label,
    required IconData icon,
    required Color color,
    required double screenHeight,
    required double screenWidth,
  }) {
    final isEnabled = onPressed != null;
    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.2),
          foregroundColor: color,
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenHeight * 0.04,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: color.withValues(alpha: 0.5), width: 2),
          ),
          elevation: isEnabled ? 8 : 0,
          shadowColor: color.withValues(alpha: 0.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: screenHeight * 0.08),
            SizedBox(height: screenHeight * 0.015),
            Text(
              label,
              style: TextStyle(
                fontSize: screenHeight * 0.032,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}