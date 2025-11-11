import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  // Mood-based quote categories
  final Map<String, List<String>> moodQuotes = {
    "😴 Lazy": [
      "You can't fail if you never start. 😴",
      "Kung kapoy ka, tulog. Kung di ka kapoy, tulog gihapon. 🛌",
      "Ang damgo libre bitaw, mao na lang akong investment. 💸",
      "Kung di para nimo, ayaw pugsa. Tulog na lang, mas productive pa. 😴",
      "Ang sayo nga langgam makakuha sa ulod, pero ako ra gihapon makatulog og hayahay. 🐦➡️😴",
    ],
    "😡 Annoyed": [
      "Everything is overrated anyway. 😡",
      "Kung moabot ang oportunidad, ingna lang busy ka. 🚪😴",
      "Ayaw na'g kabalaka sa future, basin di pud ka apilon. 😴",
      "Hard work pays off daw — pero hangtod karon, pending pa man. 🧾",
      "Ang kapakyasan makapa-strong daw, pero ngano hangtod karon weak man gihapon ko? 🎭",
    ],
    "🤔 Deep": [
      "What's the point of points? 🤔",
      "Ambisyon? Murag init nga kan-on — di nako gusto masunog. 🌙",
      "Kung walay plano, walay kapakyasan. Safe life, best life. 🧘",
      "Gitawagan ko sa akong potensyal, gi-ignore nako kay walay load. ☎️📭",
      "Puhon ra gyud — ambot lang kung kanus-a. ⏳",
    ],
    "🤡 Clown": [
      "Motivation is for amateurs. 🤡",
      "Padayon daw? Hala sige, pero magpahuway sa usa ka tuig. 🍿",
      "'Sugdan nako ugma,' mao nay forever nga bakak. 📅",
      "Lowkey ra ko, kay ang taas nga goal taas pud og stress. 🎯",
      "Kung walay load ang phone, walay excuse dili mu-reply. ✨",
    ],
  };

  String selectedMood = "😴 Lazy";
  String currentQuote = "Choose your mood and tap 'Demotivate Me' 🎭";
  String dailyQuote =
      "Remember: Success is just failure that hasn't happened yet. 😌";
  final Random _random = Random();

  late AnimationController _gradientController;
  late AnimationController _floatingController;
  late Animation<Color?> _color1;
  late Animation<Color?> _color2;

  @override
  void initState() {
    super.initState();
    _loadDailyQuote();

    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _color1 = ColorTween(
      begin: const Color(0xFF0F2027),
      end: const Color(0xFF1A1A2E),
    ).animate(_gradientController);

    _color2 = ColorTween(
      begin: const Color(0xFF203A43),
      end: const Color(0xFF16213E),
    ).animate(_gradientController);
  }

  void _loadDailyQuote() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDate = prefs.getString('last_daily_quote_date') ?? '';
    final today = DateTime.now().toString().split(' ')[0];

    if (lastDate != today) {
      // Generate new daily quote
      final allQuotes = moodQuotes.values.expand((list) => list).toList();
      final newDailyQuote = allQuotes[_random.nextInt(allQuotes.length)];
      await prefs.setString('daily_quote', newDailyQuote);
      await prefs.setString('last_daily_quote_date', today);
      setState(() {
        dailyQuote = newDailyQuote;
      });
    } else {
      // Load existing daily quote
      final savedQuote = prefs.getString('daily_quote');
      if (savedQuote != null) {
        setState(() {
          dailyQuote = savedQuote;
        });
      }
    }
  }

  void generateQuote() {
    final moodQuotesList = moodQuotes[selectedMood]!;
    String next;
    do {
      next = moodQuotesList[_random.nextInt(moodQuotesList.length)];
    } while (next == currentQuote && moodQuotesList.length > 1);

    setState(() {
      currentQuote = next;
    });

    HapticFeedback.mediumImpact();
  }

  void saveQuote() async {
    if (currentQuote == "Choose your mood and tap 'Demotivate Me' 🎭") {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    List<String> savedQuotes = prefs.getStringList('saved_quotes') ?? [];

    if (!savedQuotes.contains(currentQuote)) {
      savedQuotes.add(currentQuote);
      await prefs.setStringList('saved_quotes', savedQuotes);

      HapticFeedback.lightImpact();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.favorite, color: Colors.pinkAccent),
                const SizedBox(width: 12),
                Text(
                  'Quote saved! ❤️',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            backgroundColor: Colors.black87,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.tealAccent),
                const SizedBox(width: 12),
                Text(
                  'Already saved! 📋',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            backgroundColor: Colors.black87,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _floatingController.dispose();
    super.dispose();
  }

  Widget floatingEmoji(double top, double left, String emoji, double delay) {
    return AnimatedBuilder(
      animation: _floatingController,
      builder: (context, child) {
        final offset = sin((_floatingController.value * 2 * pi) + delay) * 15;
        return Positioned(
          top: top + offset,
          left: left,
          child: Opacity(
            opacity: 0.25,
            child: Text(emoji, style: const TextStyle(fontSize: 48)),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _gradientController,
      builder: (context, _) {
        return Scaffold(
          body: Stack(
            children: [
              // Animated gradient background
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_color1.value!, _color2.value!],
                  ),
                ),
              ),

              // Floating emojis
              floatingEmoji(100, 30, "💤", 0),
              floatingEmoji(480, 280, "😴", 1),
              floatingEmoji(620, 80, "🌙", 2),
              floatingEmoji(200, 250, "🛌", 3),

              SafeArea(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        // Daily Quote Card
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.pinkAccent.withOpacity(0.2),
                                    Colors.purpleAccent.withOpacity(0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.pinkAccent.withOpacity(0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.wb_sunny_outlined,
                                        color: Colors.amber,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Daily Unmotivation',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white.withOpacity(0.9),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    dailyQuote,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontStyle: FontStyle.italic,
                                      color: Colors.white.withOpacity(0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Main Quote Card
                        ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                            child: Container(
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withOpacity(0.15),
                                    Colors.white.withOpacity(0.05),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.2),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  // Title
                                  ShaderMask(
                                    shaderCallback: (bounds) => LinearGradient(
                                      colors: [
                                        Colors.tealAccent,
                                        Colors.cyanAccent,
                                      ],
                                    ).createShader(bounds),
                                    child: Text(
                                      'UnMotivateMe 💀',
                                      style: GoogleFonts.poppins(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 20),

                                  // Mood Selector
                                  Text(
                                    'Choose Your Mood 🎭',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    alignment: WrapAlignment.center,
                                    children: moodQuotes.keys.map((mood) {
                                      final isSelected = selectedMood == mood;
                                      return GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            selectedMood = mood;
                                            currentQuote =
                                                "Tap 'Demotivate Me' for your $mood mood 🎭";
                                          });
                                          HapticFeedback.lightImpact();
                                        },
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            gradient: isSelected
                                                ? LinearGradient(
                                                    colors: [
                                                      Colors
                                                          .tealAccent
                                                          .shade700,
                                                      Colors
                                                          .tealAccent
                                                          .shade400,
                                                    ],
                                                  )
                                                : null,
                                            color: isSelected
                                                ? null
                                                : Colors.white.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            border: Border.all(
                                              color: isSelected
                                                  ? Colors.tealAccent
                                                  : Colors.white.withOpacity(
                                                      0.2,
                                                    ),
                                              width: isSelected ? 2 : 1,
                                            ),
                                          ),
                                          child: Text(
                                            mood,
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? Colors.black
                                                  : Colors.white.withOpacity(
                                                      0.9,
                                                    ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),

                                  const SizedBox(height: 24),

                                  // Quote Display
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 600),
                                    transitionBuilder: (child, animation) {
                                      return FadeTransition(
                                        opacity: animation,
                                        child: SlideTransition(
                                          position: Tween<Offset>(
                                            begin: const Offset(0, 0.3),
                                            end: Offset.zero,
                                          ).animate(animation),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: Container(
                                      key: ValueKey<String>(currentQuote),
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.1),
                                        ),
                                      ),
                                      child: Text(
                                        currentQuote,
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          fontSize: 18,
                                          fontStyle: FontStyle.italic,
                                          color: Colors.white.withOpacity(0.95),
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 24),

                                  // Action Buttons
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Save Quote Button
                                      Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.pinkAccent.shade700,
                                              Colors.pinkAccent.shade400,
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.pinkAccent
                                                  .withOpacity(0.3),
                                              blurRadius: 15,
                                              offset: const Offset(0, 5),
                                            ),
                                          ],
                                        ),
                                        child: ElevatedButton.icon(
                                          onPressed: saveQuote,
                                          icon: const Icon(
                                            Icons.favorite,
                                            size: 20,
                                          ),
                                          label: Text(
                                            "Save",
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            foregroundColor: Colors.white,
                                            shadowColor: Colors.transparent,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 12),

                                      // Next Quote Button
                                      Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.tealAccent.shade700,
                                              Colors.tealAccent.shade400,
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.tealAccent
                                                  .withOpacity(0.3),
                                              blurRadius: 15,
                                              offset: const Offset(0, 5),
                                            ),
                                          ],
                                        ),
                                        child: ElevatedButton.icon(
                                          onPressed: generateQuote,
                                          icon: const Icon(
                                            Icons.sentiment_dissatisfied,
                                            size: 20,
                                          ),
                                          label: Text(
                                            "Next Quote",
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            foregroundColor: Colors.black,
                                            shadowColor: Colors.transparent,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
