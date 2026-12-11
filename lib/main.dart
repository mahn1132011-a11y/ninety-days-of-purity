import 'dart:async';
import 'dart:convert';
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

// ============================================================================
// 1. نقطة البداية والتشغيل
// ============================================================================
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
    Widget afterWelcomeDestination;

    if (!onboardingDone) {
      afterWelcomeDestination = OnboardingScreen(
        onCompleteDestination: (_) => const BiometricGateScreen(),
      );
    } else if (disguiseEnabled) {
      afterWelcomeDestination = CalculatorDisguiseScreen(
        onUnlockDestination: (_) => const BiometricGateScreen(),
      );
    } else {
      afterWelcomeDestination = const BiometricGateScreen();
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
        nextDestination: (_) => afterWelcomeDestination,
      ),
    );
  }
}

// ============================================================================
// 2. الهوية البصرية الفاخرة فائقة الدقة
// ============================================================================
class AppColors {
  static const Color obsidian = Color(0xFF060A12);
  static const Color midnight = Color(0xFF0D1526);
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldGlow = Color(0xFF34D399);
  static const Color gold = Color(0xFFD4AF37);
  static const Color crimson = Color(0xFFE11D48);
  static const Color ivory = Color(0xFFF8FAFC);
  static const Color mutedText = Color(0xFF94A3B8);

  static const Color glassFill = Color(0x14FFFFFF);
  static const Color glassBorder = Color(0x26FFFFFF);
}

class AppTheme {
  static ThemeData get darkLuxuryTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.obsidian,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.emerald,
        secondary: AppColors.gold,
        error: AppColors.crimson,
        surface: AppColors.midnight,
      ),
      textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(base.textTheme).apply(
        bodyColor: AppColors.ivory,
        displayColor: AppColors.ivory,
      ),
    );
  }
}

class LuxuryBackground extends StatelessWidget {
  final Widget child;
  const LuxuryBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.obsidian, AppColors.midnight, Color(0xFF05080F)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.emerald.withValues(alpha: 0.16),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            left: -90,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.gold.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class LuxuryGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final double borderRadius;

  const LuxuryGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderColor,
    this.borderRadius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AppColors.glassFill,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor ?? AppColors.glassBorder,
              width: 1.0,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ============================================================================
// 3. محتوى الحصن اليومي (طبي + علمي + ديني)
// ============================================================================
class DailyFortressItem {
  final String medicalFact;
  final String actionStep;
  final String faithVerse;
  final String faithRef;

  const DailyFortressItem({
    required this.medicalFact,
    required this.actionStep,
    required this.faithVerse,
    required this.faithRef,
  });
}

class FortressContent {
  static DailyFortressItem getDailyCard({
    required int dayIndex,
    required String gender,
    required String stage,
  }) {
    final gVerse = gender == 'female'
        ? '﴿وَقُل لِّلْمُؤْمِنَاتِ يَغْضُضْنَ مِنْ أَبْصَارِهِنَّ وَيَحْفَظْنَ فُرُوجَهُنَّ﴾'
        : '﴿قُل لِّلْمُؤْمِنِينَ يَغْضُّوا مِنْ أَبْصَارِهِمْ وَيَحْفَظُوا فُرُوجَهُمْ﴾';

    final stageAction = switch (stage) {
      'teen' => 'أغلق أي تطبيق يثير الفضول قبل الدراسة بـ 30 دقيقة، واجعل هاتفك بعيداً عن السرير.',
      'married' => 'خصّص وقتاً هادئاً للتواصل الحقيقي والودّي بعيداً عن الشاشات والمشتتات الرقمية.',
      _ => 'استثمر طاقتك اليوم في 20 دقيقة رياضة أو مشي سريع لتفريغ التوتر وتحفيز الدوبامين الطبيعي.',
    };

    final items = [
      DailyFortressItem(
        medicalFact:
            'الابتعاد عن الإباحية يقلّل من فرط التحفيز الصناعي لمستقبلات الدوبامين، مما يعيد لذهنك صفاءه وقدرته على الاستمتاع بالحياة الطبيعية.',
        actionStep: stageAction,
        faithVerse: gVerse,
        faithRef: 'سورة النور',
      ),
      const DailyFortressItem(
        medicalFact:
            'الأيام الـ 14 الأولى تشهد تقلبات مزاجية مؤقتة؛ هذا ليس ضعفاً بل هو علامة علمية على بدء الدماغ بإعادة ضبط توازنه الكيميائي.',
        actionStep: 'عند أول شعور بالملل ليلاً، بدّل مكانك فوراً ولا تبقَ وحدك في غرفة مغلقة.',
        faithVerse: '﴿وَالَّذِينَ جَاهَدُوا فِينَا لَنَهْدِيَنَّهُمْ سُبُلَنَا﴾',
        faithRef: 'سورة العنكبوت: 69',
      ),
      const DailyFortressItem(
        medicalFact:
            'الإجهاد وقلة النوم يضعفان قشرة الفص الجبهي المسؤولة عن ضبط النفس واتخاذ القرار، مما يرفع احتمالية الانتكاس.',
        actionStep: 'التزم بالنوم مبكراً اليوم وضع الهاتف خارج متناول يدك قبل النوم بـ 20 دقيقة.',
        faithVerse: '﴿وَأَمَّا مَنْ خَافَ مَقَامَ رَبِّهِ وَنَهَى النَّفْسَ عَنِ الْهَوَىٰ * فَإِنَّ الْجَنَّةَ هِيَ الْمَأْوَىٰ﴾',
        faithRef: 'سورة النازعات: 40-41',
      ),
      const DailyFortressItem(
        medicalFact:
            'التمرن على تأجيل الرغبة لـ 10 دقائق فقط يكسر موجة الاندفاع العصبي التي تبلغ ذروتها ثم تنخفض تلقائياً.',
        actionStep: 'إذا شعرت برغبة مفاجئة، افتح غرفة الإنقاذ SOS واستخدم تمرين التنفس لـ 60 ثانية.',
        faithVerse: '﴿إِنَّ الصَّلَاةَ تَنْهَىٰ عَنِ الْفَحْشَاءِ وَالْمُنكَرِ﴾',
        faithRef: 'سورة العنكبوت: 45',
      ),
      const DailyFortressItem(
        medicalFact:
            'الرياضة والوضوء يخفضان هرمون التوتر (الكورتيزول) خلال دقائق ويمنحان الدماغ مكافأة صحية متوازنة.',
        actionStep: 'اشرب كوب ماء بارد وامشِ في البيت أو الخارج 5 دقائق فور شعورك بالضغط.',
        faithVerse: '﴿وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا﴾',
        faithRef: 'سورة الطلاق: 2',
      ),
    ];

    return items[dayIndex % items.length];
  }

  static const List<String> sosDistractionTasks = [
    'قم الآن وتوضأ بماء بارد، ثم صلِّ ركعتين بخشوع.',
    'ابدأ فوراً بـ 15 تمرين ضغط أو 30 ثانية قفز في مكانك لتفريغ الشحنة العصبية.',
    'اخرج من غرفتك الآن واجلس مع أهلك أو في مكان مفتوح لـ 10 دقائق.',
    'اشرب كوباً كبيراً من الماء البارد واغسل وجهك، ثم افتح نافذة الغرفة.',
    'ضع الهاتف جانباً واكتب في ورقة 3 أشياء تطمح لتحقيقها خلال 90 يوماً.',
  ];

  static const List<String> boredomBusters = [
    'اقرأ 5 صفحات من كتاب ورقي أو استمع لبودكاست هادف يطور مهاراتك.',
    'رتّب مكتبك أو غرفتك في تحدي سرعة لـ 7 دقائق.',
    'اتصل بصديق صالح أو أحد والديك واطمئن عليهما.',
    'تدرّب على مهارة جديدة أو احفظ نصف صفحة من القرآن الكريم.',
    'حضّر مشروباً دافئاً صحياً وخطّط ليومك القادم.',
  ];
}

// ============================================================================
// 4. شاشة الترحيب بالموسيقى (5 ثوانٍ + تلاشي ناعم + كلمة Welcome)
// ============================================================================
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

  static const List<String> _quotes = [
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
    final playWelcome = prefs.getBool('welcome_audio_enabled') ?? true;

    if (!playWelcome) {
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
                  child: const Text(
                    'تخطي',
                    style: TextStyle(color: AppColors.mutedText),
                  ),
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
                          colors: [
                            AppColors.gold,
                            Color(0xFFFFF3C4),
                            AppColors.emeraldGlow,
                          ],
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
                          border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
                          color: Colors.black.withValues(alpha: 0.3),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'NINETY DAYS OF PURITY',
                            style: TextStyle(
                              color: AppColors.gold,
                              letterSpacing: 2.2,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 36),
                      LuxuryGlassCard(
                        borderColor: AppColors.emerald.withValues(alpha: 0.35),
                        child: Text(
                          _quote,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.amiri(
                            fontSize: 22,
                            height: 1.8,
                            color: AppColors.ivory,
                          ),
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

// ============================================================================
// 5. بوابة البصمة (تعمل إذا فُعّلت من الإعدادات)
// ============================================================================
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
    final enabled = prefs.getBool('biometric_enabled') ?? false;
    if (!enabled) {
      if (mounted) setState(() => _unlocked = true);
      return;
    }

    try {
      final ok = await _auth.authenticate(
        localizedReason: 'تحقق ببصمتك لفتح Ninety Days of Purity',
        options: const AuthenticationOptions(stickyAuth: true),
      );
      if (mounted) {
        setState(() {
          _unlocked = ok;
          _checking = false;
        });
      }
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
                  const Text(
                    'التطبيق محمي بالبصمة',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (!_checking)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        foregroundColor: Colors.black,
                      ),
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

// ============================================================================
// 6. الآلة الحاسبة المموهة (تعمل كآلة حاسبة حقيقية + رمز سري للفتح)
// ============================================================================
class CalculatorDisguiseScreen extends StatefulWidget {
  final WidgetBuilder onUnlockDestination;
  const CalculatorDisguiseScreen({super.key, required this.onUnlockDestination});

  @override
  State<CalculatorDisguiseScreen> createState() =>
      _CalculatorDisguiseScreenState();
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
      setState(() {
        _display = '0';
        _firstOperand = null;
        _operator = null;
        _shouldReset = false;
      });
      return;
    }

    if (value == '⌫') {
      setState(() {
        _display = _display.length > 1
            ? _display.substring(0, _display.length - 1)
            : '0';
      });
      return;
    }

    if (value == '+' || value == '-' || value == '×' || value == '÷') {
      setState(() {
        _firstOperand = double.tryParse(_display);
        _operator = value;
        _shouldReset = true;
      });
      return;
    }

    if (value == '=') {
      if (_display == _secretPin && _operator == null) {
        setState(() => _display = '0');
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (_, __, ___) => widget.onUnlockDestination(context),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
        return;
      }

      if (_firstOperand != null && _operator != null) {
        final second = double.tryParse(_display) ?? 0;
        double result = 0;
        switch (_operator) {
          case '+':
            result = _firstOperand! + second;
            break;
          case '-':
            result = _firstOperand! - second;
            break;
          case '×':
            result = _firstOperand! * second;
            break;
          case '÷':
            result = second == 0 ? 0 : _firstOperand! / second;
            break;
        }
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
                    child: Text(
                      _display,
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w300,
                        color: AppColors.ivory,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                ...rows.map((row) {
                  return Padding(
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
                              color: btn == '='
                                  ? AppColors.emerald
                                  : isOp
                                      ? const Color(0xFF1E293B)
                                      : isUtil
                                          ? const Color(0xFF334155)
                                          : const Color(0xFF141B29),
                              borderRadius: BorderRadius.circular(22),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(22),
                                onTap: () => _onButtonPressed(btn),
                                child: Container(
                                  height: 72,
                                  alignment: Alignment.center,
                                  child: Text(
                                    btn,
                                    style: TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w500,
                                      color: btn == '='
                                          ? Colors.black
                                          : isOp
                                              ? AppColors.emeraldGlow
                                              : AppColors.ivory,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 7. شاشة الإعداد الأولي المجهول
// ============================================================================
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
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: widget.onCompleteDestination),
    );
  }

  void _nextStep() {
    if (_step < 3) {
      setState(() => _step++);
      _pageController.animateToPage(
        _step,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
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
                children: List.generate(4, (i) {
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: i <= _step
                            ? AppColors.emerald
                            : Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildGenderStep(),
                    _buildStageStep(),
                    _buildWhyAndDangerStep(),
                    _buildPinStep(),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: _nextStep,
                  child: Text(
                    _step == 3 ? 'ابدأ رحلة التسعين يوماً الآن' : 'التالي',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'أهلاً بك في Ninety Days of Purity',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text(
          'رحلتك سرية ومجهولة 100% بدون بريد إلكتروني أو اسم حقيقي. اختر جنسك لتخصيص المحتوى الطبي والديني وفصل المجتمع تماماً:',
          style: TextStyle(color: AppColors.mutedText, height: 1.6),
        ),
        const SizedBox(height: 24),
        _optionCard(
          title: 'ذكر',
          subtitle: 'محتوى ومجتمع وتحديات مخصصة للشباب والرجال فقط',
          selected: _gender == 'male',
          icon: Icons.shield_outlined,
          onTap: () => setState(() => _gender = 'male'),
        ),
        const SizedBox(height: 14),
        _optionCard(
          title: 'أنثى',
          subtitle: 'محتوى ومجتمع منفصل تماماً ومخصص للفتيات والنساء فقط',
          selected: _gender == 'female',
          icon: Icons.verified_user_outlined,
          onTap: () => setState(() => _gender = 'female'),
        ),
      ],
    );
  }

  Widget _buildStageStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'حدد مرحلتك الحالية',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text(
          'تتغير النصائح الطبية والنفسية والشرعية حسب مرحلتك لتلامس واقعك بدقة:',
          style: TextStyle(color: AppColors.mutedText, height: 1.6),
        ),
        const SizedBox(height: 22),
        _optionCard(
          title: 'مراهق / طالب',
          subtitle: 'حماية الدماغ في طور النمو والدراسة وضبط الفراغ',
          selected: _stage == 'teen',
          icon: Icons.school_outlined,
          onTap: () => setState(() => _stage = 'teen'),
        ),
        const SizedBox(height: 12),
        _optionCard(
          title: 'شاب / بالغ غير متزوج',
          subtitle: 'إعادة ضبط الدوبامين، الرياضة، وغض البصر والطاقات',
          selected: _stage == 'single',
          icon: Icons.bolt_outlined,
          onTap: () => setState(() => _stage = 'single'),
        ),
        const SizedBox(height: 12),
        _optionCard(
          title: 'متزوج',
          subtitle: 'استعادة التوازن الفطري والعلاقة الصحية السليمة',
          selected: _stage == 'married',
          icon: Icons.favorite_border,
          onTap: () => setState(() => _stage = 'married'),
        ),
      ],
    );
  }

  Widget _buildWhyAndDangerStep() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'رسالتك لنفسك في لحظة القوة',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'سنظهر هذه الرسالة أمامك فوراً في غرفة الطوارئ SOS عندما تضعف:',
            style: TextStyle(color: AppColors.mutedText, height: 1.5),
          ),
          const SizedBox(height: 16),
          LuxuryGlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _whyController,
              maxLines: 4,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'مثال: أريد أن أقف أمام الله وضميري مطمئناً، وأن أستعيد تركيزي...',
                hintStyle: TextStyle(color: AppColors.mutedText, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'متى تبدأ ساعات الخطر لديك ليلاً؟',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          LuxuryGlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('تفعيل الحارس الليلي الساعة:'),
                DropdownButton<int>(
                  value: _dangerStartHour,
                  dropdownColor: AppColors.midnight,
                  items: [21, 22, 23, 0, 1]
                      .map((h) => DropdownMenuItem(
                            value: h,
                            child: Text(
                              '${h == 0 ? 12 : h > 12 ? h - 12 : h}:00 ${h >= 12 ? "م" : "ص"}',
                            ),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _dangerStartHour = v);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'رمز فتح الآلة الحاسبة السري',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text(
          'سيظهر التطبيق كآلة حاسبة حقيقية. لفتحه اكتب هذا الرمز واضغط على (=):',
          style: TextStyle(color: AppColors.mutedText, height: 1.6),
        ),
        const SizedBox(height: 24),
        LuxuryGlassCard(
          child: TextField(
            controller: _pinController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: 8,
              color: AppColors.gold,
            ),
            decoration: const InputDecoration(border: InputBorder.none),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          '• يمكنك تغيير الرمز أو إيقاف التمويه لاحقاً من الإعدادات.\n• التطبيق مجاني بالكامل (صدقة جارية لوجه الله).',
          style: TextStyle(color: AppColors.emeraldGlow, height: 1.7),
        ),
      ],
    );
  }

  Widget _optionCard({
    required String title,
    required String subtitle,
    required bool selected,
    required IconData icon,
    required VoidCallback onTap,
  }) {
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
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: AppColors.mutedText, fontSize: 13)),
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

// ============================================================================
// 8. هيكل التنقل الزجاجي ذو الـ 5 تبويبات (بدون أي عجقة)
// ============================================================================
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  int _refreshTick = 0;

  void _openTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        key: ValueKey('home_$_refreshTick'),
        onOpenSos: () => _openTab(1),
        onOpenNightGuard: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const NightGuardScreen()),
          );
        },
      ),
      SosEmergencyScreen(
        key: ValueKey('sos_$_refreshTick'),
        onOpenAiCoach: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AiCoachScreen()),
          );
        },
      ),
      HealingProgressScreen(
        key: ValueKey('prog_$_refreshTick'),
        onCounterReset: () => setState(() => _refreshTick++),
      ),
      ChallengesHabitsScreen(
        key: ValueKey('chal_$_refreshTick'),
      ),
      SettingsHubScreen(
        onSettingsChanged: () => setState(() => _refreshTick++),
      ),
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
              decoration: BoxDecoration(
                color: const Color(0xCC0D1526),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppColors.glassBorder),
              ),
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
      onTap: () => _openTab(index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: active ? AppColors.emeraldGlow : AppColors.mutedText,
            size: active ? 26 : 22,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
              color: active ? AppColors.emeraldGlow : AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 9. التبويب 1: الشاشة الرئيسية الكريستالية الهادئة
// ============================================================================
class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenSos;
  final VoidCallback onOpenNightGuard;

  const HomeScreen({
    super.key,
    required this.onOpenSos,
    required this.onOpenNightGuard,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _startTime = DateTime.now();
  Duration _elapsed = Duration.zero;
  Timer? _timer;

  String _gender = 'male';
  String _stage = 'single';
  List<bool> _tasksDone = [false, false, false];

  final List<String> _dailyTasks = const [
    'غض البصر وحماية التصفح اليوم',
    '20 دقيقة نشاط بدني أو مشي',
    'ترك الهاتف خارج السرير ليلاً',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _elapsed = DateTime.now().difference(_startTime));
      }
    });
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final iso = prefs.getString('recovery_start_iso');
    final now = DateTime.now();
    final todayKey = 'tasks_${now.year}_${now.month}_${now.day}';

    if (!mounted) return;
    setState(() {
      _startTime = iso != null ? DateTime.parse(iso) : now;
      _elapsed = now.difference(_startTime);
      _gender = prefs.getString('user_gender') ?? 'male';
      _stage = prefs.getString('user_stage') ?? 'single';
      _tasksDone = [
        prefs.getBool('${todayKey}_0') ?? false,
        prefs.getBool('${todayKey}_1') ?? false,
        prefs.getBool('${todayKey}_2') ?? false,
      ];
    });
  }

  Future<void> _toggleTask(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayKey = 'tasks_${now.year}_${now.month}_${now.day}';
    setState(() => _tasksDone[index] = !_tasksDone[index]);
    await prefs.setBool('${todayKey}_$index', _tasksDone[index]);
  }

  String _rankForDays(int days) {
    if (days >= 90) return 'حُرّ Ninety Days of Purity';
    if (days >= 60) return 'قائد الذات';
    if (days >= 30) return 'المحارب المتزن';
    if (days >= 14) return 'الصامد الثابت';
    if (days >= 7) return 'المتحدي القوي';
    return 'بداية النقاء';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final days = _elapsed.inDays;
    final hours = _elapsed.inHours % 24;
    final minutes = _elapsed.inMinutes % 60;
    final seconds = _elapsed.inSeconds % 60;
    final progress = (days / 90.0).clamp(0.0, 1.0);
    final fortress = FortressContent.getDailyCard(
      dayIndex: days,
      gender: _gender,
      stage: _stage,
    );

    return LuxuryBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          'Ninety Days of Purity',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.4,
                            color: AppColors.ivory,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'الرتبة: ${_rankForDays(days)}',
                        style: const TextStyle(fontSize: 12.5, color: AppColors.gold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'الحارس الليلي',
                      onPressed: widget.onOpenNightGuard,
                      style: IconButton.styleFrom(backgroundColor: AppColors.glassFill),
                      icon: const Icon(Icons.nights_stay_outlined, color: AppColors.gold),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: widget.onOpenSos,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.crimson,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.emergency_outlined, size: 18),
                      label: const Text('SOS', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),

            LuxuryGlassCard(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              child: Column(
                children: [
                  SizedBox(
                    width: 220,
                    height: 220,
                    child: CustomPaint(
                      painter: _UltraRingPainter(progress: progress),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$days',
                              style: const TextStyle(
                                fontSize: 54,
                                fontWeight: FontWeight.bold,
                                color: AppColors.ivory,
                                height: 1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'يوماً من 90',
                              style: TextStyle(
                                color: AppColors.emeraldGlow,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${hours.toString().padLeft(2, '0')}س : ${minutes.toString().padLeft(2, '0')}د : ${seconds.toString().padLeft(2, '0')}ث',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.mutedText,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'تعافي الدوبامين: ${(progress * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(color: AppColors.mutedText, fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            LuxuryGlassCard(
              borderColor: AppColors.gold.withValues(alpha: 0.35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: AppColors.gold, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'بطاقة الحصن اليومي',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '🧠 علمياً وطبياً: ${fortress.medicalFact}',
                    style: const TextStyle(fontSize: 13.5, height: 1.6, color: AppColors.ivory),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '⚡ خطوة اليوم: ${fortress.actionStep}',
                    style: const TextStyle(fontSize: 13.5, height: 1.6, color: AppColors.emeraldGlow),
                  ),
                  const Divider(height: 20, color: AppColors.glassBorder),
                  Text(
                    fortress.faithVerse,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      height: 1.7,
                      color: AppColors.ivory,
                    ),
                  ),
                  Text(
                    fortress.faithRef,
                    style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            LuxuryGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'مهام اليوم الثلاث',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(_dailyTasks.length, (i) {
                    final done = _tasksDone[i];
                    return InkWell(
                      onTap: () => _toggleTask(i),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Icon(
                              done ? Icons.check_circle : Icons.radio_button_unchecked,
                              color: done ? AppColors.emerald : AppColors.mutedText,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _dailyTasks[i],
                                style: TextStyle(
                                  fontSize: 14,
                                  decoration: done ? TextDecoration.lineThrough : null,
                                  color: done ? AppColors.mutedText : AppColors.ivory,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UltraRingPainter extends CustomPainter {
  final double progress;
  _UltraRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 12;

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;

    canvas.drawCircle(center, radius, trackPaint);

    final sweepAngle = 2 * math.pi * math.max(progress, 0.02);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final gradientPaint = Paint()
      ..shader = const SweepGradient(
        colors: [AppColors.emerald, AppColors.emeraldGlow, AppColors.gold, AppColors.emerald],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 12;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-math.pi / 2);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawArc(rect, 0, sweepAngle, false, gradientPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _UltraRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ============================================================================
// 10. التبويب 2: غرفة الإنقاذ الفوري SOS
// ============================================================================
class SosEmergencyScreen extends StatefulWidget {
  final VoidCallback onOpenAiCoach;
  const SosEmergencyScreen({super.key, required this.onOpenAiCoach});

  @override
  State<SosEmergencyScreen> createState() => _SosEmergencyScreenState();
}

class _SosEmergencyScreenState extends State<SosEmergencyScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathCtrl;
  String _whyNote = '';
  String _currentTask = FortressContent.sosDistractionTasks.first;

  @override
  void initState() {
    super.initState();
    _breathCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _loadNote();
  }

  Future<void> _loadNote() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _whyNote = prefs.getString('why_started_note') ??
          'تذكّر لماذا بدأت رحلة Ninety Days of Purity.. لا تبع مستقبلك بلحظة عابرة!';
    });
  }

  void _pickRandomTask({bool boredom = false}) {
    HapticFeedback.mediumImpact();
    final list = boredom
        ? FortressContent.boredomBusters
        : FortressContent.sosDistractionTasks;
    setState(() {
      _currentTask = list[math.Random().nextInt(list.length)];
    });
  }

  @override
  void dispose() {
    _breathCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LuxuryBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'غرفة الإنقاذ الفوري (SOS)',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'الرغبة موجة مؤقتة تنكسر خلال دقائق. تنفس بهدوء الآن:',
              style: TextStyle(color: AppColors.mutedText),
            ),
            const SizedBox(height: 22),

            LuxuryGlassCard(
              borderColor: AppColors.emerald.withValues(alpha: 0.4),
              child: AnimatedBuilder(
                animation: _breathCtrl,
                builder: (_, __) {
                  final v = _breathCtrl.value;
                  double scale;
                  String phase;
                  if (v < 0.35) {
                    scale = 0.65 + (v / 0.35) * 0.35;
                    phase = 'شهيق عميق بهدوء...';
                  } else if (v < 0.55) {
                    scale = 1.0;
                    phase = 'احبس النفس...';
                  } else {
                    scale = 1.0 - ((v - 0.55) / 0.45) * 0.35;
                    phase = 'زفير طويل ومريح...';
                  }
                  return Column(
                    children: [
                      SizedBox(
                        height: 170,
                        child: Center(
                          child: Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.emeraldGlow.withValues(alpha: 0.85),
                                    AppColors.emerald.withValues(alpha: 0.25),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.emerald.withValues(alpha: 0.35),
                                    blurRadius: 30,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.air, size: 42, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        phase,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.emeraldGlow,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            LuxuryGlassCard(
              borderColor: AppColors.gold.withValues(alpha: 0.45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'رسالتك لنفسك في لحظة القوة:',
                    style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('"$_whyNote"', style: const TextStyle(fontSize: 15, height: 1.6)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            LuxuryGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'خطة كسر الرغبة الفورية:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _currentTask,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.emeraldGlow,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickRandomTask(boredom: false),
                          icon: const Icon(Icons.flash_on),
                          label: const Text('تشتيت فوري'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickRandomTask(boredom: true),
                          icon: const Icon(Icons.lightbulb_outline),
                          label: const Text('كاسر الملل'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: widget.onOpenAiCoach,
                icon: const Icon(Icons.psychology_outlined),
                label: const Text(
                  'تحدث مع المدرب الذكي الآن',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 11. التبويب 3: خريطة الشفاء والطب ومحلل المحفزات
// ============================================================================
class HealingProgressScreen extends StatefulWidget {
  final VoidCallback onCounterReset;
  const HealingProgressScreen({super.key, required this.onCounterReset});

  @override
  State<HealingProgressScreen> createState() => _HealingProgressScreenState();
}

class _HealingProgressScreenState extends State<HealingProgressScreen> {
  int _days = 0;
  int _dangerHour = 23;
  Map<String, int> _triggerCounts = {};

  final List<_BrainMilestone> _milestones = const [
    _BrainMilestone(
      day: 3,
      title: 'تجاوز ذروة الانسحاب الأولى',
      detail: 'تبدأ نوبات التوتر الأولية بالانخفاض مع التزامك بـ 72 ساعة من النقاء.',
    ),
    _BrainMilestone(
      day: 7,
      title: 'استقرار الطاقة والنوم',
      detail: 'تحسن ملحوظ في جودة النوم وتخفيف الإجهاد العصبي الناتج عن السهر.',
    ),
    _BrainMilestone(
      day: 14,
      title: 'بداية إعادة ضبط الدوبامين',
      detail: 'تبدأ مستقبلات الدوبامين بالاستجابة للمتعة الطبيعية والنشاطات اليومية.',
    ),
    _BrainMilestone(
      day: 30,
      title: 'انحسار الضباب الذهني',
      detail: 'وضوح أكبر في التفكير، تحسن التركيز في الدراسة والعمل، وارتفاع الثقة بالنفس.',
    ),
    _BrainMilestone(
      day: 60,
      title: 'قوة القشرة الجبهية',
      detail: 'تعزيز قدرة الدماغ على ضبط الاندفاعات والسيطرة على المشاعر بسهولة.',
    ),
    _BrainMilestone(
      day: 90,
      title: 'إتمام رحلة Ninety Days of Purity',
      detail: 'تشكّل مسارات عصبية صحية جديدة وتحوّل التعافي إلى أسلوب حياة ثابت.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    final iso = prefs.getString('recovery_start_iso');
    final start = iso != null ? DateTime.parse(iso) : DateTime.now();
    final rawTriggers = prefs.getString('relapse_triggers_json');

    Map<String, int> loadedTriggers = {};
    if (rawTriggers != null) {
      final decoded = jsonDecode(rawTriggers) as Map<String, dynamic>;
      loadedTriggers = decoded.map((k, v) => MapEntry(k, v as int));
    }

    if (!mounted) return;
    setState(() {
      _days = DateTime.now().difference(start).inDays;
      _dangerHour = prefs.getInt('danger_start_hour') ?? 23;
      _triggerCounts = loadedTriggers;
    });
  }

  String _formatHour(int h) {
    final display = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '$display:00 ${h >= 12 ? "مساءً" : "صباحاً"}';
  }

  Future<void> _openRelapseDebriefDialog() async {
    String selectedTrigger = 'الملل والفراغ';
    final triggers = [
      'الملل والفراغ',
      'السهر والوحدة',
      'التوتر والضغط النفسي',
      'التصفح العشوائي (تيك توك/إنستغرام)',
      'رؤية مثير مفاجئ',
    ];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              backgroundColor: AppColors.midnight,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: AppColors.glassBorder),
              ),
              title: const Text('تحليل الموقف بدون جلد الذات'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الزلة درس وليست نهاية الطريق. ما السبب الرئيسي الذي سبقها لنحذر منه مستقبلاً؟',
                    style: TextStyle(color: AppColors.mutedText, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  ...triggers.map((t) {
                    final active = selectedTrigger == t;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        active ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                        color: active ? AppColors.emerald : AppColors.mutedText,
                      ),
                      title: Text(t, style: const TextStyle(fontSize: 14)),
                      onTap: () => setLocal(() => selectedTrigger = t),
                    );
                  }),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('حفظ الدرس والنهوض فوراً'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      _triggerCounts[selectedTrigger] = (_triggerCounts[selectedTrigger] ?? 0) + 1;
      await prefs.setString('relapse_triggers_json', jsonEncode(_triggerCounts));
      await prefs.setString('recovery_start_iso', DateTime.now().toIso8601String());
      await _loadStats();
      widget.onCounterReset();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.midnight,
          content: Text(
            'تم تسجيل السبب وحماية خطتك. استغفر الله وتوضأ ولا تسمح لـ"أثر المطاردة" بسحبك!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final savedHours = (_days * 1.25).toStringAsFixed(1);
    final booksEquivalent = ((_days * 1.25) / 6).floor();
    final topTrigger = _triggerCounts.entries.isEmpty
        ? 'لم تُسجّل محفزات بعد (ممتاز!)'
        : (_triggerCounts.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value)))
            .first
            .key;

    return LuxuryBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'خريطة الشفاء والتحليل الطبي',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            LuxuryGlassCard(
              borderColor: AppColors.gold.withValues(alpha: 0.4),
              child: Row(
                children: [
                  const Icon(Icons.radar, color: AppColors.gold, size: 32),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'رادار الحماية الذكي',
                          style: TextStyle(
                            color: AppColors.gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ساعة الخطر المحددة: ${_formatHour(_dangerHour)}\nأعلى محفّز مرصود: $topTrigger',
                          style: const TextStyle(fontSize: 13, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            LuxuryGlassCard(
              borderColor: AppColors.emerald.withValues(alpha: 0.35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'العمر والطاقة المستعادة',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _metricBox('$savedHours س', 'وقت مُنقَذ من الضياع')),
                      const SizedBox(width: 12),
                      Expanded(child: _metricBox('$booksEquivalent كتب', 'ما يعادل إنجازاً علمياً')),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            const Text(
              'الخط الزمني لشفاء الدماغ (90 يوماً)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            ..._milestones.map((m) {
              final unlocked = _days >= m.day;
              final progress = (_days / m.day).clamp(0.0, 1.0);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LuxuryGlassCard(
                  padding: const EdgeInsets.all(16),
                  borderColor: unlocked
                      ? AppColors.emerald.withValues(alpha: 0.55)
                      : AppColors.glassBorder,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'اليوم ${m.day}: ${m.title}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: unlocked ? AppColors.emeraldGlow : AppColors.ivory,
                              ),
                            ),
                          ),
                          Icon(
                            unlocked ? Icons.verified : Icons.lock_clock_outlined,
                            color: unlocked ? AppColors.emerald : AppColors.mutedText,
                            size: 20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        m.detail,
                        style: const TextStyle(color: AppColors.mutedText, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            unlocked ? AppColors.emerald : AppColors.gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            if (_triggerCounts.isNotEmpty) ...[
              const SizedBox(height: 10),
              LuxuryGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'خريطة المحفزات المسجلة',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    ..._triggerCounts.entries.map((e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(e.key, style: const TextStyle(fontSize: 13)),
                              Text(
                                '${e.value} مرة',
                                style: const TextStyle(color: AppColors.crimson),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            TextButton.icon(
              onPressed: _openRelapseDebriefDialog,
              icon: const Icon(Icons.refresh, color: AppColors.mutedText),
              label: const Text(
                'حدثت زلة؟ سجّل السبب وانهض فوراً من جديد',
                style: TextStyle(color: AppColors.mutedText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.emeraldGlow,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}

class _BrainMilestone {
  final int day;
  final String title;
  final String detail;
  const _BrainMilestone({
    required this.day,
    required this.title,
    required this.detail,
  });
}

// ============================================================================
// 12. المدرب الذكي + وضع الحارس الليلي
// ============================================================================
class AiCoachScreen extends StatefulWidget {
  const AiCoachScreen({super.key});

  @override
  State<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends State<AiCoachScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMessage> _messages = [];
  String _stage = 'single';

  final List<String> _quickPrompts = const [
    'أشعر برغبة شديدة الآن!',
    'أعاني من الملل والوحدة',
    'انتكست وأشعر بالإحباط',
    'كيف أسيطر على السهر؟',
  ];

  @override
  void initState() {
    super.initState();
    _initCoach();
  }

  Future<void> _initCoach() async {
    final prefs = await SharedPreferences.getInstance();
    _stage = prefs.getString('user_stage') ?? 'single';
    if (!mounted) return;
    setState(() {
      _messages.add(
        const _ChatMessage(
          isUser:
