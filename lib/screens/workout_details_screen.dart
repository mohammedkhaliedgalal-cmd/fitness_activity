
import 'package:flutter/material.dart';
import 'workout_session_screen.dart';

class WorkoutDetailsScreen extends StatelessWidget {
  const WorkoutDetailsScreen({super.key});

  static const Color pink = Color(0xFFFF6F91);
  static const Color backgroundPink = Color(0xFFFFE4E9);

  void openExerciseDetails(
    BuildContext context,
    String name,
    String duration,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(name),
          content: Text(
            'Exercise: $name\n'
            'Duration: $duration\n\n'
            'Follow the correct form and keep your movements controlled.',
            style: const TextStyle(
              color: Colors.grey,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'CLOSE',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // HEADER
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 430,
                    width: double.infinity,
                    color: backgroundPink,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        // Decorative circles
                        Positioned(
                          right: -75,
                          top: -115,
                          child: Container(
                            width: 280,
                            height: 280,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.8),
                                width: 5,
                              ),
                            ),
                          ),
                        ),

                        Positioned(
                          right: -30,
                          top: -55,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.8),
                                width: 4,
                              ),
                            ),
                          ),
                        ),

                        // Back button
                        Positioned(
                          left: 24,
                          top: 35,
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(50),
                            child: Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.black.withValues(alpha: 0.10),
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new,
                                size: 20,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),

                        // Smaller workout image
                        Positioned(
                          top: 96,
                          child: SizedBox(
                            width: 90,
                            height: 90,
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/workout_hero.jpg',
                                width: 90,
                                height: 90,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.white,
                                    child: const Icon(
                                      Icons.fitness_center,
                                      size: 35,
                                      color: pink,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                        // Difficulty and duration
                        Positioned(
                          top: 260,
                          child: Row(
                            children: [
                              _tag('Easy'),
                              const SizedBox(width: 10),
                              _tag('4 min'),
                            ],
                          ),
                        ),

                        // Workout title
                        const Positioned(
                          top: 302,
                          left: 10,
                          right: 10,
                          child: Text(
                            'Full-Body Workout',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),

                        // Description
                        const Positioned(
                          top: 345,
                          left: 12,
                          right: 12,
                          child: Text(
                            'Shift stubborn body fat and build muscle',
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.black38,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Play button
                  Positioned(
                    bottom: -44,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Material(
                        color: pink,
                        elevation: 12,
                        shadowColor: pink.withValues(alpha: 0.45),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const WorkoutSessionScreen(),
                              ),
                            );
                          },
                          child: const SizedBox(
                            width: 90,
                            height: 90,
                            child: Icon(
                              Icons.play_arrow_rounded,
                              size: 36,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // EXERCISES SECTION
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 112, 24, 30),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(42),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Exercises',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 28),

                    _exerciseItem(
                      context,
                      'Bicep',
                      '3 sets',
                      Icons.fitness_center,
                      const Color(0xFFFFEEF1),
                    ),

                    _exerciseItem(
                      context,
                      'Body-Back',
                      '3 sets',
                      Icons.accessibility_new,
                      const Color(0xFFFFE0E6),
                    ),

                    _exerciseItem(
                      context,
                      'Body-Butt',
                      '3 sets',
                      Icons.sports_gymnastics,
                      const Color(0xFFFFEEF1),
                    ),

                    _exerciseItem(
                      context,
                      'Legs and Core',
                      '3 sets',
                      Icons.directions_run,
                      const Color(0xFFFFE0E6),
                    ),

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const WorkoutSessionScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: pink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text(
                          'START WORKOUT',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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
      ),
    );
  }

  static Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _exerciseItem(
    BuildContext context,
    String name,
    String duration,
    IconData icon,
    Color iconBackground,
  ) {
    return InkWell(
      onTap: () {
        openExerciseDetails(
          context,
          name,
          duration,
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 28,
                color: Colors.black,
              ),
            ),

            const SizedBox(width: 24),

            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ),

            const Icon(
              Icons.chevron_right,
              size: 27,
              color: Colors.black,
            ),
          ],
        ),
      ),
    );
  }
}
