// Hydroquest - hydration habit tracking application
// Author: Mohammad Rahim (Student ID 21030244)
// All Dart code in this file authored by the researcher.
// Third-party packages used: flutter_local_notifications,
// shared_preferences, table_calendar (see pubspec.yaml).

import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize();
  runApp(const MyApp());
}

// notification service
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static const int _reminderId = 1;

  static Future<void> initialize() async {
    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: androidSettings),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> scheduleReminder() async {
    await _plugin.cancel(_reminderId);

    await _plugin.zonedSchedule(
      _reminderId,
      'Hydroquest',
      "Don't forget to log your glass of water!",
      tz.TZDateTime.now(tz.local).add(const Duration(hours: 8)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'hydroquest_reminder',
          'Water Reminders',
          channelDescription: 'Reminds you to log your water intake',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hydroquest',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightBlueAccent),
      ),
      home: const WelcomePage(),
    );
  }
}


// welcome page
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _enter() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) => MyHomePage(),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animation,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE3F2FD),
              Color(0xFFBBDEFB),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Text(
                    'Hydroquest',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[900],
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Image.asset(
                    'assets/images/logo.png',
                    width: 220,
                    height: 220,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.water_drop,
                      size: 160,
                      color: Colors.blue[300],
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _enter,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightBlue[300],
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Enter',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// navigation
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}


class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    NotificationService.scheduleReminder();
    _screens = [
      HomeScreen(),
      HistoryScreen(),
      BadgesScreen(),
      ShopScreen(),
    ];
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      NotificationService.scheduleReminder();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.stars),
            label: 'Badges',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Shop',
          ),
        ],
      ),
    );
  }
}

// completed days tracker
class CompletedDaysTracker {
  static final Set<DateTime> _completedDays = {};

  static void markDayComplete(DateTime day) {
    final dateOnly = DateUtils.dateOnly(day);
    _completedDays.add(dateOnly);
  }

  static bool isDayComplete(DateTime day) {
    final dateOnly = DateUtils.dateOnly(day);
    return _completedDays.contains(dateOnly);
  }

  static Set<DateTime> get completedDays => _completedDays;
}

// dew drops tracker
class DewDropsTracker {
  static const String _totalDewDropsKey = 'total_dew_drops';

  static final ValueNotifier<int> totalNotifier = ValueNotifier(0);

  static Future<int> getTotalDewDrops() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalDewDropsKey) ?? 0;
  }

  static Future<void> addDewDrops(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getTotalDewDrops();
    final next = current + amount;
    await prefs.setInt(_totalDewDropsKey, next);
    totalNotifier.value = next;
  }

  static Future<bool> spendDewDrops(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getTotalDewDrops();
    if (current >= amount) {
      final next = current - amount;
      await prefs.setInt(_totalDewDropsKey, next);
      totalNotifier.value = next;
      return true;
    }
    return false;
  }
}

// cosmetics tracker
class CosmeticsTracker {
  static const String _hatPurchasedKey = 'cosmetic_hat_purchased';
  static const String _sunglassesPurchasedKey = 'cosmetic_sunglasses_purchased';
  static const String _equippedCosmeticKey = 'equipped_cosmetic';

  static final ValueNotifier<String?> equippedNotifier = ValueNotifier(null);

  static Future<bool> isHatPurchased() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hatPurchasedKey) ?? false;
  }

  static Future<bool> isSunglassesPurchased() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sunglassesPurchasedKey) ?? false;
  }

  static Future<String?> getEquippedCosmetic() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_equippedCosmeticKey);
  }

  static Future<void> purchaseHat() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hatPurchasedKey, true);
  }

  static Future<void> purchaseSunglasses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sunglassesPurchasedKey, true);
  }

  static Future<void> equipCosmetic(String? cosmeticName) async {
    final prefs = await SharedPreferences.getInstance();
    if (cosmeticName == null) {
      await prefs.remove(_equippedCosmeticKey);
    } else {
      await prefs.setString(_equippedCosmeticKey, cosmeticName);
    }
    equippedNotifier.value = cosmeticName;
  }
}

// dew drops pill
class _DewDropsPill extends StatelessWidget {
  const _DewDropsPill();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: ValueListenableBuilder<int>(
        valueListenable: DewDropsTracker.totalNotifier,
        builder: (_, total, _) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blue[900],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('💧', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              Text(
                '$total',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// badge unlock popup
void showBadgeUnlocked(BuildContext context, String name, String emoji) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _BadgeUnlockPopup(
      name: name,
      emoji: emoji,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _BadgeUnlockPopup extends StatefulWidget {
  final String name;
  final String emoji;
  final VoidCallback onDone;

  const _BadgeUnlockPopup({required this.name, required this.emoji, required this.onDone});

  @override
  State<_BadgeUnlockPopup> createState() => _BadgeUnlockPopupState();
}

class _BadgeUnlockPopupState extends State<_BadgeUnlockPopup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slide = Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _controller.forward();
    Future.delayed(const Duration(seconds: 2), _dismiss);
  }

  void _dismiss() async {
    if (!mounted) return;
    await _controller.reverse();
    widget.onDone();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 24,
      right: 24,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _fade,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(16),
            color: Colors.blue[900],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Text(widget.emoji, style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Badge Unlocked!',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        widget.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// achievements tracker
class AchievementsTracker {
  static const String _firstDropKey = 'achievement_first_drop';
  static const String _firstDewDropKey = 'achievement_first_dew_drop';
  static const String _firstDayKey = 'achievement_first_day';

  static Future<bool> isFirstDropUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_firstDropKey) ?? false;
  }

  static Future<bool> isFirstDewDropUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_firstDewDropKey) ?? false;
  }

  static Future<bool> isFirstDayUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_firstDayKey) ?? false;
  }

  static Future<void> unlockFirstDrop() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstDropKey, true);
  }

  static Future<void> unlockFirstDewDrop() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstDewDropKey, true);
  }

  static Future<void> unlockFirstDay() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstDayKey, true);
  }

  static Future<int> getUnlockedCount() async {
    int count = 0;
    if (await isFirstDropUnlocked()) count++;
    if (await isFirstDewDropUnlocked()) count++;
    if (await isFirstDayUnlocked()) count++;
    return count;
  }
}

// home page
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _AnimatedCounterButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget child;
  final double size;
  final Color color;
  final double elevation;

  const _AnimatedCounterButton({
    required this.onPressed,
    required this.child,
    required this.size,
    required this.color,
    this.elevation = 2,
  });

  @override
  State<_AnimatedCounterButton> createState() => _AnimatedCounterButtonState();
}

class _AnimatedCounterButtonState extends State<_AnimatedCounterButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _shake;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 25),
      TweenSequenceItem(tween: ConstantTween(1.2), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _shake = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -6.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: -4.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: -4.0, end: 0.0), weight: 30),
    ]).animate(_controller);
  }

  void _onPressed() {
    widget.onPressed();
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) => Transform.translate(
        offset: Offset(_shake.value, 0),
        child: Transform.scale(scale: _scale.value, child: child),
      ),
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: ElevatedButton(
          onPressed: _onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.color,
            shape: const CircleBorder(),
            elevation: widget.elevation,
            padding: EdgeInsets.zero,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _HomeScreenState extends State<HomeScreen> {
  int _glassesToday = 0;
  int _maxGlassesToday = 0;
  int _streakDays = 0;
  bool _streakAwardedForToday = false;
  DateTime _lastUpdatedDay = DateUtils.dateOnly(DateTime.now());
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    CosmeticsTracker.equippedNotifier.addListener(_onEquippedChanged);
    _loadState();
  }

  @override
  void dispose() {
    CosmeticsTracker.equippedNotifier.removeListener(_onEquippedChanged);
    super.dispose();
  }

  void _onEquippedChanged() => setState(() {});

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final totalDewDrops = await DewDropsTracker.getTotalDewDrops();
    DewDropsTracker.totalNotifier.value = totalDewDrops;
    final equipped = await CosmeticsTracker.getEquippedCosmetic();
    CosmeticsTracker.equippedNotifier.value = equipped;
    setState(() {
      _glassesToday = prefs.getInt('glassesToday') ?? 0;
      _maxGlassesToday = prefs.getInt('maxGlassesToday') ?? 0;
      _streakDays = prefs.getInt('streakDays') ?? 0;
      _streakAwardedForToday = prefs.getBool('streakAwardedForToday') ?? false;

      final lastUpdatedMillis = prefs.getInt('lastUpdatedDay');
      if (lastUpdatedMillis != null) {
        _lastUpdatedDay = DateTime.fromMillisecondsSinceEpoch(lastUpdatedMillis);
      }

      _ensureToday();
      _isLoading = false;
    });
    
    if (_glassesToday >= 1) {
      if (!(await AchievementsTracker.isFirstDropUnlocked())) {
        await AchievementsTracker.unlockFirstDrop();
        if (mounted) showBadgeUnlocked(context, 'First Drop', '💧');
      }
      if (!(await AchievementsTracker.isFirstDewDropUnlocked())) {
        await AchievementsTracker.unlockFirstDewDrop();
        if (mounted) showBadgeUnlocked(context, 'First Dew Drop', '✨');
      }
    }
    if (_streakDays >= 1) {
      if (!(await AchievementsTracker.isFirstDayUnlocked())) {
        await AchievementsTracker.unlockFirstDay();
        if (mounted) showBadgeUnlocked(context, 'First Day', '🔥');
      }
    }
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('glassesToday', _glassesToday);
    await prefs.setInt('maxGlassesToday', _maxGlassesToday);
    await prefs.setInt('streakDays', _streakDays);
    await prefs.setBool('streakAwardedForToday', _streakAwardedForToday);
    await prefs.setInt('lastUpdatedDay', _lastUpdatedDay.millisecondsSinceEpoch);
  }

  void _ensureToday() {
    final today = DateUtils.dateOnly(DateTime.now());
    if (!DateUtils.isSameDay(_lastUpdatedDay, today)) {
      _lastUpdatedDay = today;
      _glassesToday = 0;
      _maxGlassesToday = 0;
      _streakAwardedForToday = false;
      _saveState();
    }
  }

  void _increment() async {
    if (_glassesToday >= 8) return;
    _ensureToday();
    final isNewHigh = _glassesToday >= _maxGlassesToday;
    if (isNewHigh) await DewDropsTracker.addDewDrops(5);
    bool shouldUnlockFirstDay = false;
    setState(() {
      _glassesToday += 1;
      if (_glassesToday > _maxGlassesToday) _maxGlassesToday = _glassesToday;
      if (_glassesToday == 8 && !_streakAwardedForToday) {
        _streakDays += 1;
        _streakAwardedForToday = true;
        CompletedDaysTracker.markDayComplete(DateTime.now());
        if (_streakDays == 1) shouldUnlockFirstDay = true;
      }
      _saveState();
    });

    if (shouldUnlockFirstDay && !(await AchievementsTracker.isFirstDayUnlocked())) {
      await AchievementsTracker.unlockFirstDay();
      if (mounted) showBadgeUnlocked(context, 'First Day', '🔥');
    }

    if (_glassesToday == 1) {
      if (!(await AchievementsTracker.isFirstDropUnlocked())) {
        await AchievementsTracker.unlockFirstDrop();
        if (mounted) showBadgeUnlocked(context, 'First Drop', '💧');
      }
      if (!(await AchievementsTracker.isFirstDewDropUnlocked())) {
        await AchievementsTracker.unlockFirstDewDrop();
        if (mounted) showBadgeUnlocked(context, 'First Dew Drop', '✨');
      }
    }
  }

  void _decrement() {
    if (_glassesToday <= 0) return;
    _ensureToday();
    setState(() {
      _glassesToday -= 1;
      _saveState();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hydroquest'), actions: const [_DewDropsPill()]),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    _ensureToday();

    final counterText = '$_glassesToday/8';

    return Scaffold(
      backgroundColor: const Color(0xFFBBDEFB),
      appBar: AppBar(
        title: const Text('Hydroquest'),
        actions: const [_DewDropsPill()],
      ),
      body: SizedBox.expand(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFE3F2FD),
                Color(0xFFBBDEFB),
              ],
            ),
          ),
          child: SafeArea(bottom: false,
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        CosmeticsTracker.equippedNotifier.value == 'hat'
                            ? 'assets/images/hat.png'
                            : _glassesToday <= 3
                                ? 'assets/images/sad.png'
                                : _glassesToday <= 6
                                    ? 'assets/images/meh.png'
                                    : 'assets/images/logo.png',
                        width: 150,
                        height: 150,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              color: Colors.blue[100],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.image,
                              size: 50,
                              color: Colors.blue[300],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        counterText,
                        style: TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          color: Colors.blue[900],
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'glasses today',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.blueGrey[700],
                        ),
                      ),
                      SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _AnimatedCounterButton(
                            onPressed: _increment,
                            size: 70,
                            color: Colors.blue[900]!,
                            elevation: 3,
                            child: const Icon(Icons.add, size: 32, color: Colors.white),
                          ),
                          const SizedBox(width: 16),
                          _AnimatedCounterButton(
                            onPressed: _decrement,
                            size: 56,
                            color: Colors.grey[300]!,
                            elevation: 1,
                            child: const Icon(Icons.remove, size: 24, color: Colors.black87),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        constraints: BoxConstraints(maxWidth: 360),
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.local_fire_department, color: Colors.orange[700], size: 20),
                                SizedBox(width: 6),
                                Text(
                                  'Streak',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.blue[900],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              '$_streakDays ${_streakDays == 1 ? 'Day' : 'Days'}',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.blue[900],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        constraints: BoxConstraints(maxWidth: 360),
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Daily Goal',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.blue[900],
                                  ),
                                ),
                                Text(
                                  '$_glassesToday / 8',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue[700],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: _glassesToday / 8),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                              builder: (context, fill, _) {
                                return Container(
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: Colors.blue[100],
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(11),
                                    child: Stack(
                                      children: [
                                        FractionallySizedBox(
                                          alignment: Alignment.centerLeft,
                                          widthFactor: fill,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Color(0xFF64B5F6),
                                                  Color(0xFF1565C0),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (fill > 0 && fill < 1)
                                          FractionallySizedBox(
                                            alignment: Alignment.centerLeft,
                                            widthFactor: fill,
                                            child: Align(
                                              alignment: Alignment.centerRight,
                                              child: Container(
                                                width: 3,
                                                decoration: BoxDecoration(
                                                  color: Colors.white.withValues(alpha: 0.5),
                                                  borderRadius: BorderRadius.circular(2),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  }
}

// History Screen (with calendar)
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History'), actions: const [_DewDropsPill()]),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE3F2FD),
              Color(0xFFBBDEFB),
            ],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onPageChanged: (focusedDay) {
              setState(() {
                _focusedDay = focusedDay;
              });
            },
            eventLoader: (day) {
              if (CompletedDaysTracker.isDayComplete(day)) {
                return [1];
              }
              return [];
            },
            calendarStyle: CalendarStyle(
              selectedDecoration: BoxDecoration(
                color: Colors.blue[700],
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: Colors.blue[300],
                shape: BoxShape.circle,
              ),
              weekendDecoration: BoxDecoration(
                color: Colors.blue[50],
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: Colors.green[600],
                shape: BoxShape.circle,
              ),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                if (CompletedDaysTracker.isDayComplete(date)) {
                  return Positioned(
                    bottom: 1,
                    child: Icon(
                      Icons.check_circle,
                      size: 16,
                      color: Colors.green[600],
                    ),
                  );
                }
                return null;
              },
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue[900],
              ),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: TextStyle(color: Colors.blue[900]),
              weekendStyle: TextStyle(color: Colors.blue[700]),
            ),
          ),
        ),
      ),
    );
  }
}

// Badges Screen (with achievements)
class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  bool _firstDrop = false;
  bool _firstDewDrop = false;
  bool _firstDay = false;
  int _unlockedCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  Future<void> _loadAchievements() async {
    final firstDrop = await AchievementsTracker.isFirstDropUnlocked();
    final firstDewDrop = await AchievementsTracker.isFirstDewDropUnlocked();
    final firstDay = await AchievementsTracker.isFirstDayUnlocked();
    final unlockedCount = await AchievementsTracker.getUnlockedCount();

    if (mounted) {
      setState(() {
        _firstDrop = firstDrop;
        _firstDewDrop = firstDewDrop;
        _firstDay = firstDay;
        _unlockedCount = unlockedCount;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoading) {
      Future.microtask(() => _loadAchievements());
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Badges'), actions: const [_DewDropsPill()]),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE3F2FD),
              Color(0xFFBBDEFB),
            ],
          ),
        ),
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Achievements',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[900],
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '$_unlockedCount / 3 unlocked',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blueGrey[700],
                      ),
                    ),
                    SizedBox(height: 24),
                    Expanded(
                      child: ListView(
                        children: [
                          _buildAchievementCard(
                            'First Drop',
                            'Log your first glass of water',
                            _firstDrop,
                          ),
                          SizedBox(height: 16),
                          _buildAchievementCard(
                            'First Dew Drop',
                            'Collect your first dew drop',
                            _firstDewDrop,
                          ),
                          SizedBox(height: 16),
                          _buildAchievementCard(
                            'First Day',
                            'Complete your first day streak',
                            _firstDay,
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

  Widget _buildAchievementCard(String title, String description, bool unlocked) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: unlocked ? Color(0xFFFFF9C4) : Colors.grey[300],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: unlocked ? Colors.amber[200]! : Colors.grey[400]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
            ),
          ),
          SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.blueGrey[700],
            ),
          ),
        ],
      ),
    );
  }
}

// Shop Screen (with cosmetics)
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  int _totalDewDrops = 0;
  bool _hatPurchased = false;
  bool _sunglassesPurchased = false;
  String? _equippedCosmetic;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadShopState();
  }

  Future<void> _loadShopState() async {
    final dewDrops = await DewDropsTracker.getTotalDewDrops();
    final hatPurchased = await CosmeticsTracker.isHatPurchased();
    final sunglassesPurchased = await CosmeticsTracker.isSunglassesPurchased();
    final equipped = await CosmeticsTracker.getEquippedCosmetic();

    if (mounted) {
      setState(() {
        _totalDewDrops = dewDrops;
        _hatPurchased = hatPurchased;
        _sunglassesPurchased = sunglassesPurchased;
        _equippedCosmetic = equipped;
        _isLoading = false;
      });
    }
  }

  Future<void> _purchaseHat() async {
    const cost = 25;
    if (_totalDewDrops >= cost) {
      final success = await DewDropsTracker.spendDewDrops(cost);
      if (success) {
        await CosmeticsTracker.purchaseHat();
        await _loadShopState();
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Not enough dew drops! Need $cost, have $_totalDewDrops')),
        );
      }
    }
  }

  Future<void> _purchaseSunglasses() async {
    const cost = 50;
    if (_totalDewDrops >= cost) {
      final success = await DewDropsTracker.spendDewDrops(cost);
      if (success) {
        await CosmeticsTracker.purchaseSunglasses();
        await _loadShopState();
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Not enough dew drops! Need $cost, have $_totalDewDrops')),
        );
      }
    }
  }

  Future<void> _equipCosmetic(String cosmeticName) async {
    if (_equippedCosmetic == cosmeticName) {
      await CosmeticsTracker.equipCosmetic(null);
    } else {
      await CosmeticsTracker.equipCosmetic(cosmeticName);
    }
    await _loadShopState();
  }

  @override
  Widget build(BuildContext context) {
    // Reload state when screen becomes visible
    if (!_isLoading) {
      Future.microtask(() => _loadShopState());
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Shop'), actions: const [_DewDropsPill()]),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE3F2FD),
              Color(0xFFBBDEFB),
            ],
          ),
        ),
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ListView(
                        children: [
                          _buildCosmeticCard(
                            'Hat',
                            Icons.checkroom,
                            25,
                            _hatPurchased,
                            _equippedCosmetic == 'hat',
                            _purchaseHat,
                            () => _equipCosmetic('hat'),
                          ),
                          SizedBox(height: 16),
                          _buildCosmeticCard(
                            'Sunglasses',
                            Icons.wb_sunny,
                            50,
                            _sunglassesPurchased,
                            _equippedCosmetic == 'sunglasses',
                            _purchaseSunglasses,
                            () => _equipCosmetic('sunglasses'),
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

  Widget _buildCosmeticCard(
    String name,
    IconData icon,
    int cost,
    bool purchased,
    bool equipped,
    VoidCallback onPurchase,
    VoidCallback onEquip,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: equipped ? Colors.blue[400]! : Colors.grey[300]!,
          width: equipped ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 48, color: Colors.blue[900]),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[900],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '$cost Dew Drops',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blueGrey[700],
                  ),
                ),
                if (equipped)
                  Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'Equipped',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8),
          purchased
              ? ElevatedButton(
                  onPressed: onEquip,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: equipped ? Colors.green[600] : Colors.blue[600],
                    foregroundColor: Colors.white,
                  ),
                  child: Text(equipped ? 'Unequip' : 'Equip'),
                )
              : ElevatedButton(
                  onPressed: _totalDewDrops >= cost ? onPurchase : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Purchase'),
                ),
        ],
      ),
    );
  }
}