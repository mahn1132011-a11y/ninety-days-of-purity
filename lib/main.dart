import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final onboardingDone = prefs.getBool('onboarding_done') ?? false;
  final disguiseEnabled = prefs.getBool('disguise_enabled') ?? true;

  runApp(NinetyDaysOfPurityApp(
    onboardingDone: onboardingDone,
    disguiseEnabled: disguiseEnabled,
  ));
}

class NinetyDaysOfPurityApp extends StatelessWidget {
  final bool onboardingDone;
  final bool disguiseEnabled;

  const NinetyDaysOfPurityApp({
    super.key,
    required this.onboardingDone,
    required this.disguiseEnabled,
  });

  @override
  Widget build(BuildContext context) {
    Widget afterWelcome;
    if (!onboardingDone) {
      afterWelcome = OnboardingScreen(
        onCompleteDestination: (_) => const BiometricGateScreen(),
      );
    } else if (disguiseEnabled) {
      afterWelcome = CalculatorDisguiseScreen(
        onUnlockDestination: (_) => const BiometricGateScreen(),
      );
    } else {
      afterWelcome = const BiometricGateScreen();
    }

    return MaterialApp(
      title: 'Ninety Days of Purity',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkLuxuryTheme,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: WelcomeAudioSplashScreen(
        nextDestination: (_) => afterWelcome,
      ),
    );
  }
}

class WelcomeAudioSplashScreen extends StatefulWidget {
  final WidgetBuilder nextDestination;
  const WelcomeAudioSplashScreen({super.key, required this.nextDestination});
  @override
  State<WelcomeAudioSplashScreen> createState() =>
      _WelcomeAudioSplashScreenState();
}

class _WelcomeAudioSplashScreenState extends State<WelcomeAudioSplashScreen>
    with SingleTickerProviderStateMixin {
  final AudioPlayer _player = AudioPlayer();
  late final AnimationController _animCtrl;
  Timer? _finishTimer;
  Timer? _fadeTimer;
  Timer? _fadeStepTimer;
  bool _navigated = false;
  late String _quote;

  static const _quotes = [
    '«من ترك شيئاً لله عوّضه الله خيراً منه.. استعد قوتك وابدأ من جديد»',
    '«تسعون يوماً من الصمود تصنع إنساناً حراً يملك زمام نفسه وعقله»',
    '«كل لحظة تغلب فيها هواك، تبني بها مساراً جديداً من النقاء والقوة»',
    '«أنت أقوى من لحظة ضعف عابرة.. مرحباً بك في رحلة التحول الحقيقي»',
  ];

  @override
  void initState() {
    super.initState();
    _quote = _quotes[math.Random().nextInt(_quotes.length)];
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();
    _startFiveSecondExperience();
  }

  Future<void> _startFiveSecondExperience() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('welcome_audio_enabled') ?? true)) {
      _finishTimer = Timer(const Duration(milliseconds: 1200), _goNext);
      return;
    }
    try {
      await _player.setVolume(1.0);
      await _player.play(AssetSource('audio/welcome_theme.mp3'));
    } catch (_) {}

    _fadeTimer = Timer(const Duration(seconds: 4), () {
      double vol = 1.0;
      _fadeStepTimer = Timer.periodic(const Duration(milliseconds: 100), (t) {
        if (_navigated || !mounted) {
          t.cancel();
          return;
        }
        vol = (vol - 0.1).clamp(0.0, 1.0);
        _player.setVolume(vol).catchError((_) {});
        if (vol <= 0.0) t.cancel();
      });
    });

    _finishTimer = Timer(const Duration(seconds: 5), _goNext);
  }

  void _goNext() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _player.stop().catchError((_) {});
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => widget.nextDestination(context),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _finishTimer?.cancel();
    _fadeTimer?.cancel();
    _fadeStepTimer?.cancel();
    _player.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LuxuryBackground(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: TextButton(
                  onPressed: _goNext,
                  child: const Text('تخطي', style: TextStyle(color: AppColors.mutedText)),
                ),
              ),
              const Spacer(),
              FadeTransition(
                opacity: CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.90, end: 1.0).animate(
                    CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic),
                  ),
                  child: Column(
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [AppColors.gold, Color(0xFFFFF3C4), AppColors.emeraldGlow],
                        ).createShader(bounds),
                        child: Text(
                          'Welcome',
                          style: GoogleFonts.cinzelDecorative(
                            fontSize: 52,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.gold.withOpacity(0.45)),
                          color: Colors.black.withOpacity(0.3),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'NINETY DAYS OF PURITY',
                            style: TextStyle(color: AppColors.gold, letterSpacing: 2.2, fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                      LuxuryGlassCard(
                        borderColor: AppColors.emerald.withOpacity(0.35),
                        child: Text(
                          _quote,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.amiri(fontSize: 22, height: 1.8, color: AppColors.ivory),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class BiometricGateScreen extends StatefulWidget {
  const BiometricGateScreen({super.key});
  @override
  State<BiometricGateScreen> createState() => _BiometricGateScreenState();
}

class _BiometricGateScreenState extends State<BiometricGateScreen> {
  final LocalAuthentication _auth = LocalAuthentication();
  bool _checking = true;
  bool _unlocked = false;

  @override
  void initState() {
    super.initState();
    _verify();
  }

  Future<void> _verify() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('biometric_enabled') ?? false)) {
      if (mounted) setState(() => _unlocked = true);
      return;
    }
    try {
      final ok = await _auth.authenticate(
        localizedReason: 'تحقق ببصمتك لفتح Ninety Days of Purity',
        options: const AuthenticationOptions(stickyAuth: true),
      );
      if (mounted) setState(() { _unlocked = ok; _checking = false; });
    } catch (_) {
      if (mounted) setState(() => _unlocked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_unlocked) return const MainShellScreen();
    return Scaffold(
      body: LuxuryBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: LuxuryGlassCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.fingerprint, size: 64, color: AppColors.emeraldGlow),
                  const SizedBox(height: 16),
                  const Text('التطبيق محمي بالبصمة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  if (!_checking)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, foregroundColor: Colors.black),
                      onPressed: _verify,
                      child: const Text('إعادة المحاولة'),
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

class CalculatorDisguiseScreen extends StatefulWidget {
  final WidgetBuilder onUnlockDestination;
  const CalculatorDisguiseScreen({super.key, required this.onUnlockDestination});
  @override
  State<CalculatorDisguiseScreen> createState() => _CalculatorDisguiseScreenState();
}

class _CalculatorDisguiseScreenState extends State<CalculatorDisguiseScreen> {
  final _storage = const FlutterSecureStorage();
  String _display = '0';
  double? _firstOperand;
  String? _operator;
  bool _shouldReset = false;
  String _secretPin = '9090';

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final savedPin = await _storage.read(key: 'secret_pin');
    if (savedPin != null && savedPin.isNotEmpty && mounted) {
      setState(() => _secretPin = savedPin);
    }
  }

  void _onButtonPressed(String value) {
    HapticFeedback.lightImpact();
    if (value == 'C') {
      setState(() { _display = '0'; _firstOperand = null; _operator = null; _shouldReset = false; });
      return;
    }
    if (value == '⌫') {
      setState(() => _display = _display.length > 1 ? _display.substring(0, _display.length - 1) : '0');
      return;
    }
    if (value == '+' || value == '-' || value == '×' || value == '÷') {
      setState(() { _firstOperand = double.tryParse(_display); _operator = value; _shouldReset = true; });
      return;
    }
    if (value == '=') {
      if (_display == _secretPin && _operator == null) {
        setState(() => _display = '0');
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (_, __, ___) => widget.onUnlockDestination(context),
            transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
          ),
        );
        return;
      }
      if (_firstOperand != null && _operator != null) {
        final second = double.tryParse(_display) ?? 0;
        double result = 0;
        if (_operator == '+') result = _firstOperand! + second;
        if (_operator == '-') result = _firstOperand! - second;
        if (_operator == '×') result = _firstOperand! * second;
        if (_operator == '÷') result = second == 0 ? 0 : _firstOperand! / second;
        setState(() {
          _display = result % 1 == 0
              ? result.toInt().toString()
              : result.toStringAsFixed(4).replaceAll(RegExp(r'0+$'), '');
          _firstOperand = null;
          _operator = null;
          _shouldReset = true;
        });
      }
      return;
    }
    setState(() {
      if (_shouldReset || _display == '0') {
        _display = value == '.' ? '0.' : value;
        _shouldReset = false;
      } else {
        if (value == '.' && _display.contains('.')) return;
        if (_display.length < 12) _display += value;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final rows = [
      ['C', '⌫', '÷', '×'],
      ['7', '8', '9', '-'],
      ['4', '5', '6', '+'],
      ['1', '2', '3', '='],
      ['0', '.'],
    ];
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0D14),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Spacer(),
                Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(_display, style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w300, color: AppColors.ivory)),
                  ),
                ),
                const SizedBox(height: 28),
                ...rows.map((row) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: row.map((btn) {
                          final isOp = ['+', '-', '×', '÷', '='].contains(btn);
                          final isUtil = ['C', '⌫'].contains(btn);
                          return Expanded(
                            flex: btn == '0' ? 2 : 1,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: Material(
                                color: btn == '=' ? AppColors.emerald : (isOp ? const Color(0xFF1E293B) : (isUtil ? const Color(0xFF334155) : const Color(0xFF141B29))),
                                borderRadius: BorderRadius.circular(22),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(22),
                                  onTap: () => _onButtonPressed(btn),
                                  child: Container(
                                    height: 72,
                                    alignment: Alignment.center,
                                    child: Text(btn, style: TextStyle(fontSize: 26, color: btn == '=' ? Colors.black : (isOp ? AppColors.emeraldGlow : AppColors.ivory))),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  final WidgetBuilder onCompleteDestination;
  const OnboardingScreen({super.key, required this.onCompleteDestination});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  final _whyController = TextEditingController();
  final _pinController = TextEditingController(text: '9090');
  int _step = 0;
  String _gender = 'male';
  String _stage = 'single';
  int _dangerStartHour = 23;

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    const secure = FlutterSecureStorage();
    await prefs.setBool('onboarding_done', true);
    await prefs.setString('user_gender', _gender);
    await prefs.setString('user_stage', _stage);
    await prefs.setInt('danger_start_hour', _dangerStartHour);
    await prefs.setString(
      'why_started_note',
      _whyController.text.trim().isEmpty
          ? 'قررت أن أستعيد حريتي وتركيزي وقلبي، ولن أستسلم للحظة ضعف عابرة.'
          : _whyController.text.trim(),
    );
    await prefs.setString('recovery_start_iso', DateTime.now().toIso8601String());
    final pin = _pinController.text.trim();
    await secure.write(key: 'secret_pin', value: pin.isEmpty ? '9090' : pin);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: widget.onCompleteDestination));
  }

  void _nextStep() {
    if (_step < 3) {
      setState(() => _step++);
      _pageController.animateToPage(_step, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LuxuryBackground(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: List.generate(4, (i) => Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: i <= _step ? AppColors.emerald : Colors.white.withOpacity(0.12)),
                  ),
                )),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('أهلاً بك في Ninety Days of Purity', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        const Text('رحلتك سرية ومجهولة 100%. اختر جنسك لتخصيص المحتوى وفصل المجتمع تماماً:', style: TextStyle(color: AppColors.mutedText, height: 1.6)),
                        const SizedBox(height: 24),
                        _optionCard('ذكر', 'محتوى ومجتمع للشباب والرجال فقط', _gender == 'male', Icons.shield_outlined, () => setState(() => _gender = 'male')),
                        const SizedBox(height: 14),
                        _optionCard('أنثى', 'محتوى ومجتمع منفصل للفتيات والنساء فقط', _gender == 'female', Icons.verified_user_outlined, () => setState(() => _gender = 'female')),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('حدد مرحلتك الحالية', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        _optionCard('مراهق / طالب', 'حماية الدماغ والدراسة وضبط الفراغ', _stage == 'teen', Icons.school_outlined, () => setState(() => _stage = 'teen')),
                        const SizedBox(height: 12),
                        _optionCard('شاب / بالغ غير متزوج', 'إعادة ضبط الدوبامين والرياضة وغض البصر', _stage == 'single', Icons.bolt_outlined, () => setState(() => _stage = 'single')),
                        const SizedBox(height: 12),
                        _optionCard('متزوج', 'استعادة التوازن الفطري والعلاقة الصحية', _stage == 'married', Icons.favorite_border, () => setState(() => _stage = 'married')),
                      ],
                    ),
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('رسالتك لنفسك في لحظة القوة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 14),
                          LuxuryGlassCard(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: TextField(controller: _whyController, maxLines: 4, decoration: const InputDecoration(border: InputBorder.none, hintText: 'اكتب سبب رغبتك في التعافي...')),
                          ),
                          const SizedBox(height: 18),
                          LuxuryGlassCard(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('تفعيل الحارس الليلي الساعة:'),
                                DropdownButton<int>(
                                  value: _dangerStartHour,
                                  dropdownColor: AppColors.midnight,
                                  items: [21, 22, 23, 0, 1].map((h) => DropdownMenuItem(value: h, child: Text('${h == 0 ? 12 : h > 12 ? h - 12 : h}:00 ${h >= 12 ? "م" : "ص"}'))).toList(),
                                  onChanged: (v) { if (v != null) setState(() => _dangerStartHour = v); },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('رمز فتح الآلة الحاسبة السري', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        const Text('اكتب هذا الرمز في الحاسبة ثم اضغط (=) لفتح البرنامج:', style: TextStyle(color: AppColors.mutedText)),
                        const SizedBox(height: 24),
                        LuxuryGlassCard(
                          child: TextField(
                            controller: _pinController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 8, color: AppColors.gold),
                            decoration: const InputDecoration(border: InputBorder.none),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                  onPressed: _nextStep,
                  child: Text(_step == 3 ? 'ابدأ رحلة التسعين يوماً الآن' : 'التالي', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _optionCard(String title, String sub, bool selected, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: LuxuryGlassCard(
        borderColor: selected ? AppColors.emerald : AppColors.glassBorder,
        child: Row(
          children: [
            Icon(icon, color: selected ? AppColors.emerald : AppColors.mutedText, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  Text(sub, style: const TextStyle(color: AppColors.mutedText, fontSize: 13)),
                ],
              ),
            ),
            if (selected) const Icon(Icons.check_circle, color: AppColors.emerald),
          ],
        ),
      ),
    );
  }
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});
  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  int _refreshTick = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        key: ValueKey('home_$_refreshTick'),
        onOpenSos: () => setState(() => _currentIndex = 1),
        onOpenNightGuard: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NightGuardScreen())),
      ),
      SosEmergencyScreen(
        key: ValueKey('sos_$_refreshTick'),
        onOpenAiCoach: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AiCoachScreen())),
      ),
      HealingProgressScreen(
        key: ValueKey('prog_$_refreshTick'),
        onCounterReset: () => setState(() => _refreshTick++),
      ),
      ChallengesHabitsScreen(key: ValueKey('chal_$_refreshTick')),
      SettingsHubScreen(onSettingsChanged: () => setState(() => _refreshTick++)),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: 68,
              decoration: BoxDecoration(color: const Color(0xCC0D1526), borderRadius: BorderRadius.circular(26), border: Border.all(color: AppColors.glassBorder)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navItem(0, Icons.home_rounded, 'الرئيسية'),
                  _navItem(1, Icons.shield_outlined, 'الإنقاذ'),
                  _navItem(2, Icons.insights_rounded, 'الشفاء'),
                  _navItem(3, Icons.groups_2_outlined, 'التحديات'),
                  _navItem(4, Icons.tune_rounded, 'الإعدادات'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final active = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: active ? AppColors.emeraldGlow : AppColors.mutedText, size: active ? 26 : 22),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.bold : FontWeight.normal, color: active ? AppColors.emeraldGlow : AppColors.mutedText)),
        ],
      ),
    );
  }
}
