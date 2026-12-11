import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
                  colors: [AppColors.emerald.withOpacity(0.16), Colors.transparent],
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
                  colors: [AppColors.gold.withOpacity(0.10), Colors.transparent],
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
            border: Border.all(color: borderColor ?? AppColors.glassBorder, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}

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
      'married' => 'خصّص وقتاً هادئاً للتواصل الحقيقي والودّي بعيداً عن الشاشات والمشتتات.',
      _ => 'استثمر طاقتك اليوم في 20 دقيقة رياضة أو مشي سريع لتفريغ التوتر وتحفيز الدوبامين الطبيعي.',
    };

    final items = [
      DailyFortressItem(
        medicalFact: 'الابتعاد عن الإباحية يقلّل من فرط التحفيز الصناعي لمستقبلات الدوبامين، ويعيد لذهنك صفاءه.',
        actionStep: stageAction,
        faithVerse: gVerse,
        faithRef: 'سورة النور',
      ),
      const DailyFortressItem(
        medicalFact: 'الأيام الـ 14 الأولى تشهد تقلبات مزاجية مؤقتة؛ وهي علامة علمية على بدء الدماغ بإعادة التوازن.',
        actionStep: 'عند أول شعور بالملل ليلاً، بدّل مكانك فوراً ولا تبقَ وحدك في غرفة مغلقة.',
        faithVerse: '﴿وَالَّذِينَ جَاهَدُوا فِينَا لَنَهْدِيَنَّهُمْ سُبُلَنَا﴾',
        faithRef: 'سورة العنكبوت: 69',
      ),
      const DailyFortressItem(
        medicalFact: 'قلة النوم تضعف قشرة الفص الجبهي المسؤولة عن ضبط النفس واتخاذ القرار.',
        actionStep: 'التزم بالنوم مبكراً اليوم وضع الهاتف خارج متناول يدك قبل النوم بـ 20 دقيقة.',
        faithVerse: '﴿وَأَمَّا مَنْ خَافَ مَقَامَ رَبِّهِ وَنَهَى النَّفْسَ عَنِ الْهَوَىٰ * فَإِنَّ الْجَنَّةَ هِيَ الْمَأْوَىٰ﴾',
        faithRef: 'سورة النازعات: 40-41',
      ),
      const DailyFortressItem(
        medicalFact: 'تأجيل الرغبة لـ 10 دقائق فقط يكسر موجة الاندفاع العصبي التي تنخفض بعدها تلقائياً.',
        actionStep: 'عند الشعور برغبة مفاجئة، افتح غرفة الإنقاذ SOS واستخدم تمرين التنفس لـ 60 ثانية.',
        faithVerse: '﴿إِنَّ الصَّلَاةَ تَنْهَىٰ عَنِ الْفَحْشَاءِ وَالْمُنكَرِ﴾',
        faithRef: 'سورة العنكبوت: 45',
      ),
      const DailyFortressItem(
        medicalFact: 'الرياضة والوضوء يخفضان هرمون التوتر (الكورتيزول) خلال دقائق ويمنحان طاقة متوازنة.',
        actionStep: 'اشرب كوب ماء بارد وامشِ 5 دقائق فور شعورك بالضغط.',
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
    'اقرأ 5 صفحات من كتاب ورقي أو استمع لبودكاست هادف.',
    'رتّب مكتبك أو غرفتك في تحدي سرعة لـ 7 دقائق.',
    'اتصل بصديق صالح أو أحد والديك واطمئن عليهما.',
    'تدرّب على مهارة جديدة أو احفظ نصف صفحة من القرآن الكريم.',
    'حضّر مشروباً دافئاً صحياً وخطّط ليومك القادم.',
  ];
}

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenSos;
  final VoidCallback onOpenNightGuard;
  const HomeScreen({super.key, required this.onOpenSos, required this.onOpenNightGuard});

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
  final _dailyTasks = const [
    'غض البصر وحماية التصفح اليوم',
    '20 دقيقة نشاط بدني أو مشي',
    'ترك الهاتف خارج السرير ليلاً',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed = DateTime.now().difference(_startTime));
    });
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final iso = prefs.getString('recovery_start_iso');
    final now = DateTime.now();
    final key = 'tasks_${now.year}_${now.month}_${now.day}';
    if (!mounted) return;
    setState(() {
      _startTime = iso != null ? DateTime.parse(iso) : now;
      _elapsed = now.difference(_startTime);
      _gender = prefs.getString('user_gender') ?? 'male';
      _stage = prefs.getString('user_stage') ?? 'single';
      _tasksDone = [
        prefs.getBool('${key}_0') ?? false,
        prefs.getBool('${key}_1') ?? false,
        prefs.getBool('${key}_2') ?? false,
      ];
    });
  }

  Future<void> _toggleTask(int i) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final key = 'tasks_${now.year}_${now.month}_${now.day}';
    setState(() => _tasksDone[i] = !_tasksDone[i]);
    await prefs.setBool('${key}_$i', _tasksDone[i]);
  }

  String _rankForDays(int d) {
    if (d >= 90) return 'حُرّ Ninety Days of Purity';
    if (d >= 60) return 'قائد الذات';
    if (d >= 30) return 'المحارب المتزن';
    if (d >= 14) return 'الصامد الثابت';
    if (d >= 7) return 'المتحدي القوي';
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
    final fortress = FortressContent.getDailyCard(dayIndex: days, gender: _gender, stage: _stage);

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
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ivory),
                        ),
                      ),
                      Text('الرتبة: ${_rankForDays(days)}', style: const TextStyle(fontSize: 12.5, color: AppColors.gold)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.emergency_outlined, size: 18),
                  label: const Text('SOS', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 22),
            LuxuryGlassCard(
              padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
              child: Column(
                children: [
                  SizedBox(
                    width: 210,
                    height: 210,
                    child: CustomPaint(
                      painter: _UltraRingPainter(progress: progress),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('$days', style: const TextStyle(fontSize: 52, fontWeight: FontWeight.bold, height: 1)),
                            const SizedBox(height: 4),
                            const Text('يوماً من 90', style: TextStyle(color: AppColors.emeraldGlow, fontSize: 15)),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(color: Colors.black.withOpacity(0.35), borderRadius: BorderRadius.circular(20)),
                              child: Text(
                                '${hours.toString().padLeft(2, '0')}س : ${minutes.toString().padLeft(2, '0')}د : ${seconds.toString().padLeft(2, '0')}ث',
                                style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('تعافي الدوبامين: ${(progress * 100).toStringAsFixed(1)}%', style: const TextStyle(color: AppColors.mutedText, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LuxuryGlassCard(
              borderColor: AppColors.gold.withOpacity(0.35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: AppColors.gold, size: 18),
                      SizedBox(width: 8),
                      Text('بطاقة الحصن اليومي', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.gold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('🧠 علمياً وطبياً: ${fortress.medicalFact}', style: const TextStyle(fontSize: 13.5, height: 1.6)),
                  const SizedBox(height: 8),
                  Text('⚡ خطوة اليوم: ${fortress.actionStep}', style: const TextStyle(fontSize: 13.5, height: 1.6, color: AppColors.emeraldGlow)),
                  const Divider(height: 20, color: AppColors.glassBorder),
                  Text(fortress.faithVerse, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.7)),
                  Text(fortress.faithRef, style: const TextStyle(fontSize: 12, color: AppColors.mutedText)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LuxuryGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('مهام اليوم الثلاث', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...List.generate(_dailyTasks.length, (i) {
                    final done = _tasksDone[i];
                    return InkWell(
                      onTap: () => _toggleTask(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Icon(done ? Icons.check_circle : Icons.radio_button_unchecked, color: done ? AppColors.emerald : AppColors.mutedText),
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
    final track = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    canvas.drawCircle(center, radius, track);

    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = const SweepGradient(colors: [AppColors.emerald, AppColors.emeraldGlow, AppColors.gold, AppColors.emerald]).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 12;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-math.pi / 2);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawArc(rect, 0, 2 * math.pi * math.max(progress, 0.02), false, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _UltraRingPainter oldDelegate) => oldDelegate.progress != progress;
}

class SosEmergencyScreen extends StatefulWidget {
  final VoidCallback onOpenAiCoach;
  const SosEmergencyScreen({super.key, required this.onOpenAiCoach});

  @override
  State<SosEmergencyScreen> createState() => _SosEmergencyScreenState();
}

class _SosEmergencyScreenState extends State<SosEmergencyScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _breathCtrl;
  String _whyNote = '';
  String _currentTask = FortressContent.sosDistractionTasks.first;

  @override
  void initState() {
    super.initState();
    _breathCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
    _loadNote();
  }

  Future<void> _loadNote() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _whyNote = prefs.getString('why_started_note') ?? 'تذكّر لماذا بدأت رحلة Ninety Days of Purity.. لا تبع مستقبلك بلحظة عابرة!';
    });
  }

  void _pick({bool boredom = false}) {
    HapticFeedback.mediumImpact();
    final list = boredom ? FortressContent.boredomBusters : FortressContent.sosDistractionTasks;
    setState(() => _currentTask = list[math.Random().nextInt(list.length)]);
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
            const Text('غرفة الإنقاذ الفوري (SOS)', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('الرغبة موجة مؤقتة تنكسر خلال دقائق. تنفس بهدوء:', style: TextStyle(color: AppColors.mutedText)),
            const SizedBox(height: 20),
            LuxuryGlassCard(
              borderColor: AppColors.emerald.withOpacity(0.4),
              child: AnimatedBuilder(
                animation: _breathCtrl,
                builder: (_, __) {
                  final v = _breathCtrl.value;
                  final scale = v < 0.35 ? 0.65 + (v / 0.35) * 0.35 : (v < 0.55 ? 1.0 : 1.0 - ((v - 0.55) / 0.45) * 0.35);
                  final phase = v < 0.35 ? 'شهيق عميق بهدوء...' : (v < 0.55 ? 'احبس النفس...' : 'زفير طويل ومريح...');
                  return Column(
                    children: [
                      SizedBox(
                        height: 165,
                        child: Center(
                          child: Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 135,
                              height: 135,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(colors: [AppColors.emeraldGlow.withOpacity(0.85), AppColors.emerald.withOpacity(0.25)]),
                                boxShadow: [BoxShadow(color: AppColors.emerald.withOpacity(0.35), blurRadius: 30, spreadRadius: 4)],
                              ),
                              child: const Icon(Icons.air, size: 40, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(phase, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.emeraldGlow)),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            LuxuryGlassCard(
              borderColor: AppColors.gold.withOpacity(0.45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('رسالتك لنفسك في لحظة القوة:', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('"$_whyNote"', style: const TextStyle(fontSize: 15, height: 1.6)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            LuxuryGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('خطة كسر الرغبة الفورية:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  Text(_currentTask, style: const TextStyle(fontSize: 15, color: AppColors.emeraldGlow, height: 1.6)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: OutlinedButton.icon(onPressed: () => _pick(), icon: const Icon(Icons.flash_on), label: const Text('تشتيت فوري'))),
                      const SizedBox(width: 10),
                      Expanded(child: OutlinedButton.icon(onPressed: () => _pick(boredom: true), icon: const Icon(Icons.lightbulb_outline), label: const Text('كاسر الملل'))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: widget.onOpenAiCoach,
                icon: const Icon(Icons.psychology_outlined),
                label: const Text('تحدث مع المدرب الذكي الآن', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HealingProgressScreen extends StatefulWidget {
  final VoidCallback onCounterReset;
  const HealingProgressScreen({super.key, required this.onCounterReset});

  @override
  State<HealingProgressScreen> createState() => _HealingProgressScreenState();
}

class _HealingProgressScreenState extends State<HealingProgressScreen> {
  int _days = 0;
  int _dangerHour = 23;
  Map<String, int> _triggers = {};

  final _milestones = const [
    (3, 'تجاوز ذروة الانسحاب الأولى', 'تبدأ نوبات التوتر بالانخفاض بعد 72 ساعة من النقاء.'),
    (7, 'استقرار الطاقة والنوم', 'تحسن جودة النوم وتخفيف الإجهاد العصبي.'),
    (14, 'بداية إعادة ضبط الدوبامين', 'استجابة أفضل للمتعة الطبيعية والنشاطات اليومية.'),
    (30, 'انحسار الضباب الذهني', 'وضوح أكبر في التفكير وارتفاع التركيز والثقة.'),
    (60, 'قوة القشرة الجبهية', 'تعزيز السيطرة على الاندفاعات والمشاعر.'),
    (90, 'إتمام Ninety Days of Purity', 'تشكّل مسارات عصبية صحية وتحول التعافي لعادة ثابتة.'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final iso = prefs.getString('recovery_start_iso');
    final start = iso != null ? DateTime.parse(iso) : DateTime.now();
    final raw = prefs.getString('relapse_triggers_json');
    Map<String, int> map = {};
    if (raw != null) {
      map = (jsonDecode(raw) as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int));
    }
    if (!mounted) return;
    setState(() {
      _days = DateTime.now().difference(start).inDays;
      _dangerHour = prefs.getInt('danger_start_hour') ?? 23;
      _triggers = map;
    });
  }

  Future<void> _logRelapse() async {
    String selected = 'الملل والفراغ';
    const list = ['الملل والفراغ', 'السهر والوحدة', 'التوتر والضغط', 'التصفح العشوائي', 'مثير مفاجئ'];
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.midnight,
          title: const Text('تحليل الموقف بدون جلد الذات'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: list
                .map((t) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(selected == t ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: AppColors.emerald),
                      title: Text(t),
                      onTap: () => setLocal(() => selected = t),
                    ))
                .toList(),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, foregroundColor: Colors.black),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حفظ والنهوض فوراً'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      final prefs = await SharedPreferences.getInstance();
      _triggers[selected] = (_triggers[selected] ?? 0) + 1;
      await prefs.setString('relapse_triggers_json', jsonEncode(_triggers));
      await prefs.setString('recovery_start_iso', DateTime.now().toIso8601String());
      await _load();
      widget.onCounterReset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final savedHours = (_days * 1.25).toStringAsFixed(1);
    final hDisplay = _dangerHour == 0 ? 12 : (_dangerHour > 12 ? _dangerHour - 12 : _dangerHour);
    return LuxuryBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('خريطة الشفاء والتحليل الطبي', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            LuxuryGlassCard(
              borderColor: AppColors.gold.withOpacity(0.4),
              child: Text('📡 ساعة الخطر المحددة: $hDisplay:00 ${_dangerHour >= 12 ? "م" : "ص"}\n⏱️ العمر المستعاد: $savedHours ساعة نقية', style: const TextStyle(height: 1.7)),
            ),
            const SizedBox(height: 14),
            ..._milestones.map((m) {
              final unlocked = _days >= m.$1;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: LuxuryGlassCard(
                  padding: const EdgeInsets.all(14),
                  borderColor: unlocked ? AppColors.emerald.withOpacity(0.55) : AppColors.glassBorder,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('اليوم ${m.$1}: ${m.$2}', style: TextStyle(fontWeight: FontWeight.bold, color: unlocked ? AppColors.emeraldGlow : AppColors.ivory)),
                      const SizedBox(height: 4),
                      Text(m.$3, style: const TextStyle(color: AppColors.mutedText, fontSize: 12.5)),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: (_days / m.$1).clamp(0.0, 1.0), color: unlocked ? AppColors.emerald : AppColors.gold, backgroundColor: Colors.white12),
                    ],
                  ),
                ),
              );
            }),
            TextButton.icon(
              onPressed: _logRelapse,
              icon: const Icon(Icons.refresh, color: AppColors.mutedText),
              label: const Text('حدثت زلة؟ سجّل السبب وانهض من جديد', style: TextStyle(color: AppColors.mutedText)),
            ),
          ],
        ),
      ),
    );
  }
}

class AiCoachScreen extends StatefulWidget {
  const AiCoachScreen({super.key});
  @override
  State<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends State<AiCoachScreen> {
  final _ctrl = TextEditingController();
  final _msgs = <(bool, String)>[(false, 'أهلاً بك في Ninety Days of Purity. أخبرني بما تشعر به الآن أو اختر من الأزرار السريعة:')];
  final _chips = const ['أشعر برغبة شديدة!', 'ملل ووحدة', 'انتكست وأشعر بالإحباط', 'مشكلة السهر'];

  void _send(String text) {
    final q = text.trim();
    if (q.isEmpty) return;
    _ctrl.clear();
    setState(() => _msgs.add((true, q)));
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      String reply = 'تذكر ثلاثية النجاح: احمِ خلواتك، فرّغ طاقتك بالرياضة والعبادة، وافتح زر SOS عند أي ضغط.';
      if (q.contains('رغبة')) {
        reply = 'الموجة العصبية تدوم 10 دقائق فقط! قم من مكانك فوراً، اغسل وجهك بماء بارد، وتوضأ وصلِّ ركعتين.';
      } else if (q.contains('انتكس')) {
        reply = 'لا تستسلم لأثر المطاردة! توضأ الآن واستغفر الله وسجّل السبب في تبويب الشفاء لتتجنبه غداً.';
      } else if (q.contains('ملل') || q.contains('وحدة')) {
        reply = 'الفراغ الصامت هو العدو الأول. اخرج من الغرفة الآن أو امشِ 15 دقيقة أو اقرأ وردك.';
      } else if (q.contains('سهر')) {
        reply = 'اشحن الهاتف خارج الغرفة ليلاً وفعّل وضع الحارس الليلي من الشاشة الرئيسية.';
      }
      setState(() => _msgs.add((false, reply)));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.obsidian, title: const Text('المدرب الذكي — Ninety Days of Purity')),
      body: LuxuryBackground(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _msgs.length,
                itemBuilder: (_, i) => Align(
                  alignment: _msgs[i].$1 ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: LuxuryGlassCard(
                      padding: const EdgeInsets.all(14),
                      borderColor: _msgs[i].$1 ? AppColors.emerald.withOpacity(0.5) : AppColors.glassBorder,
                      child: Text(_msgs[i].$2, style: const TextStyle(height: 1.6)),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _chips.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ActionChip(label: Text(_chips[i]), onPressed: () => _send(_chips[i])),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: LuxuryGlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Row(
                  children: [
                    Expanded(child: TextField(controller: _ctrl, decoration: const InputDecoration(border: InputBorder.none, hintText: 'اكتب هنا بسرية...'))),
                    IconButton(onPressed: () => _send(_ctrl.text), icon: const Icon(Icons.send, color: AppColors.emeraldGlow)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NightGuardScreen extends StatefulWidget {
  const NightGuardScreen({super.key});
  @override
  State<NightGuardScreen> createState() => _NightGuardScreenState();
}

class _NightGuardScreenState extends State<NightGuardScreen> {
  int _sec = 900;
  bool _run = false;
  Timer? _t;
  final _checks = [false, false, false];
  final _labels = const ['وضعت الهاتف بعيداً عن السرير', 'تأكدت من تفعيل درع الحماية', 'توضأت ونويت النوم مبكراً'];

  void _toggle() {
    if (_run) {
      _t?.cancel();
      setState(() => _run = false);
      return;
    }
    setState(() => _run = true);
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_sec <= 1) {
        t.cancel();
        if (mounted) setState(() => _run = false);
      } else if (mounted) {
        setState(() => _sec--);
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = (_sec ~/ 60).toString().padLeft(2, '0');
    final s = (_sec % 60).toString().padLeft(2, '0');
    return Scaffold(
      backgroundColor: const Color(0xFF04060A),
      appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('الحارس الليلي')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LuxuryGlassCard(
              borderColor: AppColors.gold.withOpacity(0.35),
              child: Column(
                children: [
                  const Icon(Icons.nights_stay, color: AppColors.gold, size: 40),
                  const SizedBox(height: 8),
                  Text('$m:$s', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w300)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: Colors.black),
                    onPressed: _toggle,
                    child: Text(_run ? 'إيقاف المؤقت' : 'بدء جلسة الهدوء (15 د)'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            LuxuryGlassCard(
              child: Column(
                children: List.generate(3, (i) => CheckboxListTile(value: _checks[i], activeColor: AppColors.gold, title: Text(_labels[i]), onChanged: (v) => setState(() => _checks[i] = v ?? false))),
              ),
            ),
            const SizedBox(height: 14),
            const LuxuryGlassCard(
              child: Text('من أذكار النوم:\n• آية الكرسي والمعوذات (3 مرات).\n• «باسمك ربي وضعت جنبي وبك أرفعه».', style: TextStyle(height: 1.8)),
            ),
          ],
        ),
      ),
    );
  }
}

class ChallengesHabitsScreen extends StatefulWidget {
  const ChallengesHabitsScreen({super.key});
  @override
  State<ChallengesHabitsScreen> createState() => _ChallengesHabitsScreenState();
}

class _ChallengesHabitsScreenState extends State<ChallengesHabitsScreen> {
  Set<String> _joined = {};
  int _xp = 0;
  bool _showStories = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _joined = (p.getStringList('joined_challenges') ?? []).toSet();
      _xp = p.getInt('dopamine_points') ?? 0;
      _showStories = p.getBool('show_community_stories') ?? true;
    });
  }

  Future<void> _toggle(String id) async {
    final p = await SharedPreferences.getInstance();
    setState(() => _joined.contains(id) ? _joined.remove(id) : _joined.add(id));
    await p.setStringList('joined_challenges', _joined.toList());
  }

  Future<void> _addXp(int pts) async {
    final p = await SharedPreferences.getInstance();
    setState(() => _xp += pts);
    await p.setInt('dopamine_points', _xp);
  }

  @override
  Widget build(BuildContext context) {
    const chals = [
      ('no_late', 'تحدي 30 يوماً بلا سهر', '1,420 صامداً'),
      ('gaze', 'تحدي غض البصر الرقمي', '2,180 صامداً'),
      ('fajr', 'تحدي الفجر والرياضة', '960 صامداً'),
    ];
    const habits = [
      ('رياضة 20د', Icons.fitness_center, 15),
      ('ورد قرآني', Icons.menu_book_rounded, 20),
      ('قراءة / مهارة', Icons.psychology_alt, 15),
      ('وضوء / ماء بارد', Icons.water_drop_outlined, 10),
    ];

    return LuxuryBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('التحديات والعادات البديلة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text('$_xp XP', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 14),
            ...chals.map((c) {
              final j = _joined.contains(c.$1);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: LuxuryGlassCard(
                  borderColor: j ? AppColors.emerald : AppColors.glassBorder,
                  child: Row(
                    children: [
                      Expanded(child: Text('${c.$2}\n• ${c.$3}', style: const TextStyle(height: 1.5))),
                      TextButton(onPressed: () => _toggle(c.$1), child: Text(j ? 'مشارك ✓' : 'انضمام صامت', style: TextStyle(color: j ? AppColors.emeraldGlow : AppColors.gold))),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.3,
              children: habits.map((h) => GestureDetector(
                onTap: () => _addXp(h.$3),
                child: LuxuryGlassCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(h.$2, color: AppColors.emeraldGlow),
                      const SizedBox(height: 6),
                      Text(h.$1, style: const TextStyle(fontSize: 13)),
                      Text('+${h.$3} XP', style: const TextStyle(fontSize: 11, color: AppColors.gold)),
                    ],
                  ),
                ),
              )).toList(),
            ),
            if (_showStories) ...[
              const SizedBox(height: 14),
              const LuxuryGlassCard(
                child: Text('«السر في نجاحي لـ 90 يوماً كان ترك الهاتف خارج الغرفة ليلاً واللجوء للوضوء عند كل رغبة.»', style: TextStyle(height: 1.6)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SettingsHubScreen extends StatefulWidget {
  final VoidCallback onSettingsChanged;
  const SettingsHubScreen({super.key, required this.onSettingsChanged});
  @override
  State<SettingsHubScreen> createState() => _SettingsHubScreenState();
}

class _SettingsHubScreenState extends State<SettingsHubScreen> {
  static const _shieldChannel = MethodChannel('com.ninetydaysultra/shield');
  final _secure = const FlutterSecureStorage();
  final _auth = LocalAuthentication();

  bool _disguise = true;
  bool _bio = false;
  bool _welcome = true;
  bool _shield = false;
  bool _stories = true;
  String _stage = 'single';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _disguise = p.getBool('disguise_enabled') ?? true;
      _bio = p.getBool('biometric_enabled') ?? false;
      _welcome = p.getBool('welcome_audio_enabled') ?? true;
      _shield = p.getBool('shield_enabled') ?? false;
      _stories = p.getBool('show_community_stories') ?? true;
      _stage = p.getString('user_stage') ?? 'single';
    });
  }

  Future<void> _setBool(String k, bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(k, v);
    widget.onSettingsChanged();
  }

  @override
  Widget build(BuildContext context) {
    return LuxuryBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('الإعدادات والتحكم الفاخر', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            LuxuryGlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  SwitchListTile(
                    activeColor: AppColors.emerald,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('وضع الآلة الحاسبة المموهة'),
                    value: _disguise,
                    onChanged: (v) { setState(() => _disguise = v); _setBool('disguise_enabled', v); },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('تغيير الرمز السري للآلة الحاسبة'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final c = TextEditingController();
                      final pin = await showDialog<String>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppColors.midnight,
                          title: const Text('الرمز الجديد'),
                          content: TextField(controller: c, keyboardType: TextInputType.number),
                          actions: [ElevatedButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('حفظ'))],
                        ),
                      );
                      if (pin != null && pin.length >= 3) await _secure.write(key: 'secret_pin', value: pin);
                    },
                  ),
                  SwitchListTile(
                    activeColor: AppColors.emerald,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('قفل البصمة / Face ID'),
                    value: _bio,
                    onChanged: (v) async {
                      if (v && !(await _auth.canCheckBiometrics)) return;
                      setState(() => _bio = v);
                      _setBool('biometric_enabled', v);
                    },
                  ),
                  SwitchListTile(
                    activeColor: AppColors.emerald,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('درع حظر المواقع (Family DNS)'),
                    value: _shield,
                    onChanged: (v) async {
                      setState(() => _shield = v);
                      _setBool('shield_enabled', v);
                      if (v) {
                        try { await _shieldChannel.invokeMethod('openPrivateDnsSettings'); } catch (_) {}
                      }
                    },
                  ),
                  SwitchListTile(
                    activeColor: AppColors.emerald,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('موسيقى وشاشة الترحيب (5 ثوانٍ)'),
                    value: _welcome,
                    onChanged: (v) { setState(() => _welcome = v); _setBool('welcome_audio_enabled', v); },
                  ),
                  SwitchListTile(
                    activeColor: AppColors.emerald,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('إظهار القصص في التحديات'),
                    value: _stories,
                    onChanged: (v) { setState(() => _stories = v); _setBool('show_community_stories', v); },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('المرحلة العمرية'),
                    trailing: DropdownButton<String>(
                      value: _stage,
                      dropdownColor: AppColors.midnight,
                      items: const [
                        DropdownMenuItem(value: 'teen', child: Text('مراهق')),
                        DropdownMenuItem(value: 'single', child: Text('أعزب')),
                        DropdownMenuItem(value: 'married', child: Text('متزوج')),
                      ],
                      onChanged: (v) async {
                        if (v == null) return;
                        final p = await SharedPreferences.getInstance();
                        await p.setString('user_stage', v);
                        setState(() => _stage = v);
                        widget.onSettingsChanged();
                      },
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.volunteer_activism_outlined, color: AppColors.gold),
                    title: const Text('عن Ninety Days of Purity (صدقة جارية)'),
                    subtitle: const Text('مجاني 100% لوجه الله بدون إعلانات'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.delete_forever_outlined, color: AppColors.crimson),
                    title: const Text('مسح الطوارئ الفوري', style: TextStyle(color: AppColors.crimson)),
                    onTap: () async {
                      final p = await SharedPreferences.getInstance();
                      await p.clear();
                      await _secure.deleteAll();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
