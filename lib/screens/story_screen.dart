import 'package:flutter/material.dart';
import 'game_screen.dart';

class StoryScreen extends StatefulWidget {
  final int level;
  const StoryScreen({super.key, required this.level});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  static const List<Map<String, String>> stories = [
    {
      'title': 'الحقول الخضراء',
      'text': 'ذات ليلة هادئة، حلم عادل بجوهرة سحرية تشع نوراً ذهبياً.\n'
          'حين استيقظ، وجد في يده قطعة من خريطة قديمة تشير إلى الحقول الخضراء.\n'
          'هناك تبدأ مغامرته... بحثاً عن جوهرة الأحلام التي ستجلب السعادة لأهله.',
      'emoji': '🌅',
    },
    {
      'title': 'الغابة المسحورة',
      'text': 'وصل عادل إلى غابة غامضة حيث الأشجار تتلألأ بأنوار خضراء.\n'
          'سمع همساً يقول: "القطعة الثانية من الخريطة مخبأة بين الأشجار العتيقة."\n'
          'تذكّر عادل كلام جدّه: "الشجاعة ليست غياب الخوف، بل المضي رغم وجوده."',
      'emoji': '🌲',
    },
    {
      'title': 'ضفة النهر',
      'text': 'نهر فضي يجري بهدوء، لكن المنصات تتحرك فوقه.\n'
          'يحتاج عادل للقفز بدقة من منصة لأخرى.\n'
          '"الصبر مفتاح الفرج" - تذكّر عادل حكمة والده.',
      'emoji': '🌊',
    },
    {
      'title': 'جبال الغروب',
      'text': 'مع كل خطوة في الجبال، يزداد جمال المنظر.\n'
          'لكن حراساً صغاراً يحمون الطريق!\n'
          'عادل لا يؤذيهم، بل يتخطاهم بذكاء. فالبطل الحقيقي يختار السلام.',
      'emoji': '🌄',
    },
    {
      'title': 'كهوف الكريستال',
      'text': 'كهوف مظلمة تتلألأ بالكريستال الملون.\n'
          'الممرات ضيقة والتحديات أكثر.\n'
          'لكن كل كريستال يجمعه عادل يضيء طريقه أكثر.',
      'emoji': '💎',
    },
    {
      'title': 'واحة الصحراء',
      'text': 'وسط الصحراء الشاسعة، وجد عادل واحة ساحرة.\n'
          'الرمال المتحركة تحاول إبطاءه، لكن إرادته أقوى.\n'
          '"من يسعى لا يضيع" - هكذا علّمه أبوه.',
      'emoji': '🌴',
    },
    {
      'title': 'الجسر المعلق',
      'text': 'جسر قديم معلق بين قمتين. بعض الألواح تختفي!\n'
          'يحتاج عادل لعيون حادة وقفزات سريعة.\n'
          'القلب الشجاع لا يعرف التراجع.',
      'emoji': '🌁',
    },
    {
      'title': 'قمة الثلج',
      'text': 'الثلج يغطي كل شيء، والأرض زلقة.\n'
          'البرد شديد لكن دفء حلم عادل يمنحه القوة.\n'
          'قطعة الخريطة الثامنة قريبة... يكاد يكمل الخريطة!',
      'emoji': '🏔️',
    },
    {
      'title': 'برج السحاب',
      'text': 'برج شاهق يصل إلى السحاب!\n'
          'عادل يتسلق منصة بعد منصة، والأرض تبتعد تحته.\n'
          'لم يبقَ سوى قطعة واحدة من الخريطة. الجوهرة قريبة!',
      'emoji': '☁️',
    },
    {
      'title': 'معبد الجوهرة',
      'text': 'أخيراً! معبد الجوهرة السحرية.\n'
          'كل ما تعلمه عادل في رحلته سيحتاجه هنا.\n'
          'الجوهرة تنتظر... وحلم عادل على وشك التحقق.\n'
          'السعادة الحقيقية هي في الرحلة نفسها، وفي حب من حولنا. ❤️',
      'emoji': '✨',
    },
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final story = stories[widget.level - 1];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D1B2A), Color(0xFF1B2838)],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final titleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.3, curve: Curves.easeOut)),
              );
              final textAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(parent: _controller, curve: const Interval(0.2, 0.7, curve: Curves.easeOut)),
              );
              final buttonAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(parent: _controller, curve: const Interval(0.6, 1.0, curve: Curves.easeOut)),
              );

              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Opacity(
                        opacity: titleAnim.value,
                        child: Text(
                          story['emoji']!,
                          style: const TextStyle(fontSize: 60),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Opacity(
                        opacity: titleAnim.value,
                        child: Text(
                          'المرحلة ${widget.level}: ${story['title']!}',
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Opacity(
                        opacity: textAnim.value,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Color.fromRGBO(255, 255, 255, 0.05),
                            border: Border.all(
                              color: Color.fromRGBO(255, 255, 255, 0.1),
                            ),
                          ),
                          child: Text(
                            story['text']!,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                              height: 1.8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Opacity(
                        opacity: buttonAnim.value,
                        child: ElevatedButton.icon(
                          onPressed: buttonAnim.value > 0.5
                              ? () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          GameScreen(level: widget.level),
                                    ),
                                  );
                                }
                              : null,
                          icon: const Icon(Icons.play_arrow_rounded, size: 28),
                          label: const Text(
                            'ابدأ المرحلة',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFD700),
                            foregroundColor: const Color(0xFF1A1A3E),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 40, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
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
        ),
      ),
    );
  }
}
