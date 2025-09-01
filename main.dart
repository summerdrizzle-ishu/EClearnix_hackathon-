import 'package:flutter/material.dart';
import 'dart:async';

void main() => runApp(ECLearnixAliveApp());

class ECLearnixAliveApp extends StatefulWidget {
  @override
  _ECLearnixAliveAppState createState() => _ECLearnixAliveAppState();
}

class _ECLearnixAliveAppState extends State<ECLearnixAliveApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme(bool val) {
    setState(() {
      _themeMode = val ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ECLearnix Alive',
      themeMode: _themeMode,
      theme: ThemeData(primarySwatch: Colors.deepPurple, brightness: Brightness.light),
      darkTheme: ThemeData(primarySwatch: Colors.deepPurple, brightness: Brightness.dark),
      home: MoodOnboardingScreen(onToggleTheme: toggleTheme, themeMode: _themeMode),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Mood Onboarding Screen
class MoodOnboardingScreen extends StatefulWidget {
  final Function(bool) onToggleTheme;
  final ThemeMode themeMode;
  const MoodOnboardingScreen({Key? key, required this.onToggleTheme, required this.themeMode}) : super(key: key);

  @override
  _MoodOnboardingScreenState createState() => _MoodOnboardingScreenState();
}

class _MoodOnboardingScreenState extends State<MoodOnboardingScreen> with SingleTickerProviderStateMixin {
  String? selectedMood;
  late AnimationController _controller;
  late Animation<double> _animation;
  final Map<String, Color> moods = {
    "Happy": Colors.amber,
    "Focused": Colors.blueAccent,
    "Relaxed": Colors.green,
    "Motivated": Colors.deepOrangeAccent,
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: Duration(milliseconds: 600), vsync: this);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  void selectMood(String mood) {
    setState(() {
      selectedMood = mood;
    });
    _controller.forward(from: 0);
  }

  Color translucent(Color c, double opacity) => c.withOpacity(opacity.clamp(0, 1));

  @override
  Widget build(BuildContext context) {
    Color bgColor = selectedMood != null ? translucent(moods[selectedMood!]!, 0.15) : Colors.white;
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Select Your Mood'),
        backgroundColor: selectedMood != null ? moods[selectedMood!]! : Colors.deepPurple,
        actions: [
          Switch(
              value: widget.themeMode == ThemeMode.dark,
              onChanged: widget.onToggleTheme,
              activeColor: Colors.white),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(children: [
          FadeTransition(
            opacity: _animation,
            child: Text(
              'How do you feel today?',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: selectedMood != null ? moods[selectedMood!]! : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 35),
          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: moods.entries.map((entry) {
              bool isSelected = selectedMood == entry.key;
              return GestureDetector(
                onTap: () => selectMood(entry.key),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  height: isSelected ? 80 : 70,
                  width: isSelected ? 140 : 120,
                  decoration: BoxDecoration(
                      color: isSelected ? translucent(entry.value, 0.85) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: isSelected ? entry.value : Colors.grey.shade300,
                          width: 2),
                      boxShadow: isSelected
                          ? [BoxShadow(color: translucent(entry.value, 0.7), blurRadius: 15, offset: Offset(0, 6))]
                          : [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))]),
                  alignment: Alignment.center,
                  child: Text(
                    entry.key,
                    style: TextStyle(
                        fontSize: isSelected ? 22 : 18,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : Colors.black87),
                  ),
                ),
              );
            }).toList(),
          ),
          Spacer(),
          ElevatedButton(
            onPressed: selectedMood == null
                ? null
                : () {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => HomeScreen(
                          mood: selectedMood!,
                          moodColor: moods[selectedMood!]!,
                          onToggleTheme: widget.onToggleTheme,
                          themeMode: widget.themeMode)));
            },
            style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                backgroundColor:
                selectedMood != null ? moods[selectedMood!]! : Colors.grey),
            child: Text('Continue', style: TextStyle(fontSize: 22)),
          )
        ]),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

// Home Screen with new features: daily goal, leaderboard, offline mode & progress analytics
class HomeScreen extends StatefulWidget {
  final String mood;
  final Color moodColor;
  final Function(bool) onToggleTheme;
  final ThemeMode themeMode;

  HomeScreen(
      {required this.mood,
        required this.moodColor,
        required this.onToggleTheme,
        required this.themeMode});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int xpPoints = 0;
  int streak = 0;

  int dailyGoal = 100; // XP daily goal
  int todayXp = 0;

  // Dummy leaderboard data
  final List<Map<String, dynamic>> leaderboard = [
    {'name': 'Alice', 'xp': 350},
    {'name': 'Bob', 'xp': 275},
    {'name': 'You', 'xp': 200},
    {'name': 'Carol', 'xp': 150},
  ];

  void addXp(int points) {
    setState(() {
      xpPoints += points;
      todayXp += points;
      streak++;
    });

    if (todayXp >= dailyGoal) {
      _showNotification('Daily Goal Achieved!', 'Congrats on reaching your daily XP goal!');
    }
    if (streak % 7 == 0) {
      _showNotification('Weekly Streak!', 'You maintained a $streak-day streak! Keep it up!');
    }
  }

  void _showNotification(String title, String content) {
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: Text('OK'))
          ],
        ));
  }

  Color translucent(Color c, double opacity) => c.withOpacity(opacity.clamp(0, 1));
  Color darken(Color c, [double amount = .1]) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - amount).clamp(0, 1)).toColor();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: translucent(widget.moodColor, 0.1),
      appBar: AppBar(
        title: Text('Welcome! XP: $xpPoints  Streak: $streak days'),
        backgroundColor: widget.moodColor,
        actions: [
          Switch(
              value: widget.themeMode == ThemeMode.dark,
              onChanged: widget.onToggleTheme,
              activeColor: Colors.white),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: ListView(
          children: [
            Text("Mood: ${widget.mood}",
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: darken(widget.moodColor, 0.4))),
            SizedBox(height: 12),
            Card(
              elevation: 2,
              shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily XP Goal: $dailyGoal'),
                    SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: todayXp / dailyGoal,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade300,
                      color: widget.moodColor,
                    ),
                    SizedBox(height: 8),
                    Text('Today\'s XP: $todayXp'),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                final xpGained = await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            StoryModeScreen(onCompleteLesson: (points) {
                              addXp(points);
                            })));
                if (xpGained != null && xpGained is int) {
                  addXp(xpGained);
                }
              },
              icon: Icon(Icons.school),
              label: Text('Start Story Mode'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: widget.moodColor, minimumSize: Size(double.infinity, 48)),
            ),
            SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => SparkFeedScreen()));
              },
              icon: Icon(Icons.feed),
              label: Text('Open Spark Feed'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange, minimumSize: Size(double.infinity, 48)),
            ),
            SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => LeaderboardScreen(leaderboard: leaderboard)));
              },
              icon: Icon(Icons.leaderboard),
              label: Text('Leaderboard'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey, minimumSize: Size(double.infinity, 48)),
            ),
            SizedBox(height: 30),
            Text('Offline Learning Status:', style: TextStyle(fontWeight: FontWeight.bold)),
            OfflineLearningCard(),
            SizedBox(height: 30),
            Text('Your Progress Summary:', style: TextStyle(fontWeight: FontWeight.bold)),
            ProgressSummary(xpPoints: xpPoints, streak: streak),
          ],
        ),
      ),
    );
  }
}

// Offline Learning Dummy Widget
class OfflineLearningCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.deepPurple.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(
          Icons.cloud_off,
          color: Colors.deepPurple,
          size: 40,
        ),
        title: Text('Offline Access Enabled'),
        subtitle: Text(
            'You can access previously downloaded lessons without internet connectivity.'),
      ),
    );
  }
}

// Progress Summary Widget
class ProgressSummary extends StatelessWidget {
  final int xpPoints;
  final int streak;

  const ProgressSummary({Key? key, required this.xpPoints, required this.streak})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.deepPurple.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(
          Icons.analytics,
          color: Colors.deepPurple,
          size: 40,
        ),
        title: Text('XP Points: $xpPoints'),
        subtitle: Text('Current Streak: $streak days'),
      ),
    );
  }
}

// Story Mode screen with lessons and lesson completion callback
class StoryModeScreen extends StatefulWidget {
  final Function(int) onCompleteLesson;

  StoryModeScreen({required this.onCompleteLesson});

  @override
  _StoryModeScreenState createState() => _StoryModeScreenState();
}

class _StoryModeScreenState extends State<StoryModeScreen> {
  final List<Map<String, dynamic>> lessons = [
    {'title': 'Introduction to Flutter', 'unlocked': true},
    {'title': 'State Management', 'unlocked': false},
    {'title': 'Animations & Widgets', 'unlocked': false},
  ];

  Map<String, bool> completed = {};

  void completeLesson(String title) {
    setState(() {
      completed[title] = true;
      int i = lessons.indexWhere((l) => l['title'] == title);
      if (i + 1 < lessons.length) lessons[i + 1]['unlocked'] = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    int doneCount = completed.values.where((c) => c).length;
    return Scaffold(
      appBar: AppBar(
        title: Text('Story Mode ($doneCount/${lessons.length} Completed)'),
      ),
      body: ListView.builder(
          itemCount: lessons.length,
          itemBuilder: (_, i) {
            final l = lessons[i];
            bool isCompleted = completed[l['title']] ?? false;
            return ListTile(
              title: Text(l['title']),
              trailing: isCompleted
                  ? Icon(Icons.check_circle, color: Colors.green)
                  : l['unlocked']
                  ? Icon(Icons.lock_open, color: Colors.orange)
                  : Icon(Icons.lock),
              enabled: l['unlocked'],
              onTap: l['unlocked']
                  ? () async {
                bool? success = await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            LessonQuizScreen(title: l['title'])));
                if (success == true) {
                  completeLesson(l['title']);
                  widget.onCompleteLesson(50); // Award 50 XP
                }
              }
                  : null,
            );
          }),
    );
  }
}

// Quiz screen asks question and returns success
class LessonQuizScreen extends StatefulWidget {
  final String title;
  LessonQuizScreen({required this.title});

  @override
  _LessonQuizScreenState createState() => _LessonQuizScreenState();
}

class _LessonQuizScreenState extends State<LessonQuizScreen> {
  String? selectedAnswer;
  bool completed = false;

  final question = 'What language is Flutter built with?';
  final options = ['Java', 'Kotlin', 'Dart', 'Swift'];
  final correctAnswer = 'Dart';

  void submitAnswer() {
    if (selectedAnswer == correctAnswer) {
      setState(() => completed = true);
      Future.delayed(Duration(milliseconds: 400), () {
        Navigator.pop(context, true);
      });
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Wrong answer, try again!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
        ),
        body: Padding(
            padding: EdgeInsets.all(18),
            child: completed
                ? Center(
              child: Text('Lesson Completed!',
                  style: TextStyle(fontSize: 20, color: Colors.green)),
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(question,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 20)),
                ...options.map((opt) => RadioListTile<String>(
                  title: Text(opt),
                  value: opt,
                  groupValue: selectedAnswer,
                  onChanged: (val) =>
                      setState(() => selectedAnswer = val),
                )),
                ElevatedButton(
                    onPressed:
                    selectedAnswer == null ? null : submitAnswer,
                    child: Text('Submit'))
              ],
            )));
  }
}

// Spark Feed with motivational posts & emoji reaction
class SparkFeedScreen extends StatelessWidget {
  final List<String> posts = [
    '“Learning is a treasure that will follow its owner everywhere.” ✨',
    '“Believe you can and you’re halfway there.” 💪',
    '“Motivation gets you started, habit keeps you going.” 🔥',
    '“The expert in anything was once a beginner.” 🚀',
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text('Spark Feed')),
        body: ListView.builder(
            padding: EdgeInsets.all(12),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              return Card(
                  margin: EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                      title: Text(posts[index]),
                      trailing: IconButton(
                          icon: Icon(Icons.emoji_emotions),
                          onPressed: () =>
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Reacted! 😊'))))));
            }));
  }
}

// Leaderboard Screen
class LeaderboardScreen extends StatelessWidget {
  final List<Map<String, dynamic>> leaderboard;
  LeaderboardScreen({required this.leaderboard});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: ListView.builder(
        itemCount: leaderboard.length,
        itemBuilder: (_, i) {
          var player = leaderboard[i];
          return ListTile(
            leading: CircleAvatar(child: Text((i + 1).toString())),
            title: Text(player['name']),
            trailing: Text('${player['xp']} XP'),
          );
        },
      ),
    );
  }
}
