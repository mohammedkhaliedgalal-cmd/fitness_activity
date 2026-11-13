
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen({super.key});

  @override
  State<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  Timer? _timer;
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool isRunning = false;
  bool isMusicEnabled = true;
  bool isMusicPlaying = false;
  bool _hasSelectedTrack = false;
  bool _isLoadingProgress = true;

  int currentExercise = 0;
  int seconds = 60;
  int currentTrackIndex = 0;

  final List<Map<String, dynamic>> musicTracks = const [
    {
      'title': 'Leil El Mohamady - Baghayr Aleik',
      'file': 'song1.mp3',
    },
    {
      'title': 'Leil El Mohamady - Baghayr Aleik (2)',
      'file': 'song2.mp3',
    },
    {
      'title': 'Leil El Mohamady - Wesh El Saad',
      'file': 'song3.mp3',
    },
    {
      'title': 'Workout Music',
      'file': 'song4.mp3',
    },
  ];

  final List<Map<String, dynamic>> exercises = const [
    {
      'name': 'Warm Up',
      'duration': 60,
      'image': 'assets/images/Start Workout.jpg',
    },
    {
      'name': 'Squats',
      'duration': 30,
      'image': 'assets/images/Start Workout.jpg',
    },
    {
      'name': 'Push Ups',
      'duration': 30,
      'image': 'assets/images/Start Workout.jpg',
    },
    {
      'name': 'Lunges',
      'duration': 30,
      'image': 'assets/images/Start Workout.jpg',
    },
    {
      'name': 'Plank',
      'duration': 30,
      'image': 'assets/images/Start Workout.jpg',
    },
  ];

  @override
  void initState() {
    super.initState();

    seconds = exercises[0]['duration'] as int;

    _audioPlayer.setReleaseMode(ReleaseMode.stop);

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;

      setState(() {
        isMusicPlaying = state == PlayerState.playing;
      });
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted && isMusicEnabled) {
        playNextSong();
      }
    });

    _loadWorkoutProgress();
  }

  // LOAD SAVED WORKOUT PROGRESS

  Future<void> _loadWorkoutProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedExercise =
          prefs.getInt('workout_current_exercise') ?? 0;

      final safeExercise =
          savedExercise.clamp(0, exercises.length - 1);

      final savedSeconds = prefs.getInt('workout_seconds');

      final maxSeconds =
          exercises[safeExercise]['duration'] as int;

      if (!mounted) return;

      setState(() {
        currentExercise = safeExercise;
        seconds = (savedSeconds ?? maxSeconds).clamp(0, maxSeconds);
        _isLoadingProgress = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        currentExercise = 0;
        seconds = exercises[0]['duration'] as int;
        _isLoadingProgress = false;
      });

      debugPrint('Could not load workout progress: $error');
    }
  }

  // SAVE WORKOUT PROGRESS ON THIS DEVICE

  Future<void> _saveWorkoutProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setInt(
        'workout_current_exercise',
        currentExercise,
      );

      await prefs.setInt('workout_seconds', seconds);
    } catch (error) {
      debugPrint('Could not save workout progress: $error');
    }
  }

  // CLEAR SAVED PROGRESS

  Future<void> _clearWorkoutProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('workout_current_exercise');
      await prefs.remove('workout_seconds');
    } catch (error) {
      debugPrint('Could not clear workout progress: $error');
    }
  }

  // PLAY SELECTED SONG

  Future<void> playMusic() async {
    if (!isMusicEnabled || isMusicPlaying) return;

    try {
      final track = musicTracks[currentTrackIndex];
      final fileName = track['file'] as String;

      await _audioPlayer.play(
        AssetSource('audio/$fileName'),
      );

      _hasSelectedTrack = true;
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Music error: $error'),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  // PLAY / RESUME MUSIC

  Future<void> togglePlayback() async {
    if (!isMusicEnabled) {
      setState(() {
        isMusicEnabled = true;
      });
    }

    try {
      if (isMusicPlaying) {
        await _audioPlayer.pause();
      } else if (_hasSelectedTrack) {
        await _audioPlayer.resume();
      } else {
        await playMusic();
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not control music: $error')),
      );
    }
  }

  // ENABLE / DISABLE MUSIC

  Future<void> toggleMusicEnabled() async {
    if (isMusicEnabled) {
      setState(() {
        isMusicEnabled = false;
      });

      await _audioPlayer.pause();
    } else {
      setState(() {
        isMusicEnabled = true;
      });

      if (isRunning || _hasSelectedTrack) {
        await togglePlayback();
      }
    }
  }

  // NEXT SONG

  Future<void> playNextSong() async {
    currentTrackIndex =
        (currentTrackIndex + 1) % musicTracks.length;

    _hasSelectedTrack = false;

    if (mounted) {
      setState(() {});
    }

    if (isMusicEnabled) {
      await playMusic();
    }
  }

  // PREVIOUS SONG

  Future<void> playPreviousSong() async {
    currentTrackIndex =
        (currentTrackIndex - 1 + musicTracks.length) %
            musicTracks.length;

    _hasSelectedTrack = false;

    if (mounted) {
      setState(() {});
    }

    if (isMusicEnabled) {
      await playMusic();
    }
  }

  // START TIMER

  Future<void> startTimer() async {
    if (isRunning || _isLoadingProgress) return;

    setState(() {
      isRunning = true;
    });

    await _saveWorkoutProgress();

    if (isMusicEnabled && !isMusicPlaying) {
      if (_hasSelectedTrack) {
        await _audioPlayer.resume();
      } else {
        await playMusic();
      }
    }

    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (seconds > 0) {
          setState(() {
            seconds--;
          });

          // Save the latest remaining time.
          _saveWorkoutProgress();
        } else {
          nextExercise();
        }
      },
    );
  }

  // PAUSE TIMER

  Future<void> pauseTimer() async {
    _timer?.cancel();

    if (!mounted) return;

    setState(() {
      isRunning = false;
    });

    await _saveWorkoutProgress();
    await _audioPlayer.pause();
  }

  // NEXT EXERCISE

  Future<void> nextExercise() async {
    _timer?.cancel();
    await _audioPlayer.pause();

    if (currentExercise < exercises.length - 1) {
      setState(() {
        currentExercise++;
        seconds = exercises[currentExercise]['duration'] as int;
        isRunning = false;
      });

      await _saveWorkoutProgress();

      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Next exercise: ${exercises[currentExercise]['name']}',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    } else {
      finishWorkout();
    }
  }

  // FINISH WORKOUT

  Future<void> finishWorkout() async {
    _timer?.cancel();
    await _audioPlayer.stop();
    await _clearWorkoutProgress();

    if (!mounted) return;

    setState(() {
      isRunning = false;
    });

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Workout Completed 🎉'),
          content: const Text(
            'Great job! You completed your workout.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                if (mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text(
                'DONE',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // RESET WORKOUT

  Future<void> resetWorkout() async {
    _timer?.cancel();
    await _audioPlayer.stop();
    await _clearWorkoutProgress();

    _hasSelectedTrack = false;

    if (!mounted) return;

    setState(() {
      currentExercise = 0;
      seconds = exercises[0]['duration'] as int;
      currentTrackIndex = 0;
      isRunning = false;
      isMusicPlaying = false;
    });

    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Workout reset successfully.'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  // FORMAT TIME

  String formatTime() {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  // BUILD SCREEN

  @override
  Widget build(BuildContext context) {
    final exercise = exercises[currentExercise];
    final progress = (currentExercise + 1) / exercises.length;
    final track = musicTracks[currentTrackIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text(
          'Workout Session',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _isLoadingProgress
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Text(
                    'Exercise ${currentExercise + 1} of ${exercises.length}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade300,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(
                        Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // EXERCISE IMAGE

                  Center(
                    child: Container(
                      width: 220,
                      height: 130,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          exercise['image'] as String,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: Icon(
                                  Icons.fitness_center,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Text(
                    exercise['name'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // TIMER

                  Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        formatTime(),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isRunning
                        ? 'Exercise in progress...'
                        : 'Ready to start?',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 25),

                  // MUSIC PLAYER CARD

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.graphic_eq, size: 25),
                            SizedBox(width: 8),
                            Text(
                              'Workout Music',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F1F3),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.music_note,
                            size: 34,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          track['title'] as String,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Song ${currentTrackIndex + 1} of ${musicTracks.length}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              tooltip: 'Previous song',
                              onPressed: playPreviousSong,
                              icon: const Icon(Icons.skip_previous),
                              iconSize: 34,
                            ),
                            const SizedBox(width: 12),
                            IconButton.filled(
                              tooltip: isMusicPlaying
                                  ? 'Pause'
                                  : 'Play',
                              onPressed: togglePlayback,
                              icon: Icon(
                                isMusicPlaying
                                    ? Icons.pause
                                    : Icons.play_arrow,
                              ),
                              iconSize: 32,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(58, 58),
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              tooltip: 'Next song',
                              onPressed: playNextSong,
                              icon: const Icon(Icons.skip_next),
                              iconSize: 34,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: toggleMusicEnabled,
                          icon: Icon(
                            isMusicEnabled
                                ? Icons.volume_up
                                : Icons.volume_off,
                          ),
                          label: Text(
                            isMusicEnabled ? 'MUSIC ON' : 'MUSIC OFF',
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // START / PAUSE EXERCISE

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: isRunning ? pauseTimer : startTimer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      icon: Icon(
                        isRunning ? Icons.pause : Icons.play_arrow,
                      ),
                      label: Text(
                        isRunning ? 'PAUSE' : 'START EXERCISE',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // NEXT EXERCISE / FINISH

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: nextExercise,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black,
                        side: const BorderSide(color: Colors.black),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      icon: Icon(
                        currentExercise == exercises.length - 1
                            ? Icons.check
                            : Icons.skip_next,
                      ),
                      label: Text(
                        currentExercise == exercises.length - 1
                            ? 'FINISH WORKOUT'
                            : 'NEXT EXERCISE',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // RESET

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: resetWorkout,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black,
                        side: const BorderSide(color: Colors.black),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      icon: const Icon(Icons.refresh),
                      label: const Text(
                        'RESET',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
    );
  }
}
