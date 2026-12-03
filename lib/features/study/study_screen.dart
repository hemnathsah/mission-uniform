import 'package:material_ui/material_ui.dart';
import '../../core/database/app_database.dart';
import '../../core/theme/mission_theme.dart';
import '../../core/widgets/section_header.dart';

class _Question {
  const _Question(
    this.question,
    this.options,
    this.answer,
    this.explanation,
    this.topic,
  );
  final String question;
  final List<String> options;
  final int answer;
  final String explanation;
  final String topic;
}

const _questions = [
  _Question(
    'On which date was the Constitution of India adopted by the Constituent Assembly?',
    ['15 August 1947', '26 November 1949', '26 January 1950', '2 October 1950'],
    1,
    'The Constituent Assembly adopted the Constitution on 26 November 1949. It came into force on 26 January 1950.',
    'Indian Polity',
  ),
  _Question(
    'The SI unit of force is:',
    ['Joule', 'Pascal', 'Newton', 'Watt'],
    2,
    'The newton (N) is the SI derived unit of force.',
    'General Science',
  ),
  _Question(
    'What is 25% of 240?',
    ['40', '50', '60', '80'],
    2,
    '25% means one quarter. 240 ÷ 4 = 60.',
    'Mathematics',
  ),
  _Question(
    'Fundamental Rights are primarily covered in which Part of the Indian Constitution?',
    ['Part II', 'Part III', 'Part IV', 'Part IVA'],
    1,
    'Part III of the Constitution (Articles 12–35) deals with Fundamental Rights.',
    'Indian Polity',
  ),
  _Question(
    'Which river is known as the Siang or Dihang after entering Arunachal Pradesh?',
    ['Ganga', 'Brahmaputra', 'Barak', 'Teesta'],
    1,
    'The Yarlung Tsangpo flows into Arunachal Pradesh, where it is known as the Siang or Dihang before continuing through Assam as the Brahmaputra.',
    'Assam & India Geography',
  ),
];

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key});
  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  List<Map<String, Object?>> _attempts = [];
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await AppDatabase.instance.recentQuizAttempts();
    if (mounted) setState(() => _attempts = rows);
  }

  @override
  Widget build(BuildContext context) {
    final avg = _attempts.isEmpty
        ? 0.0
        : _attempts
                  .map((e) => (e['score_percent'] as num).toDouble())
                  .reduce((a, b) => a + b) /
              _attempts.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Study centre'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: RefreshIndicator(
        color: MissionColors.primary,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 25),
          children: [
            const Text(
              'PREPARE WITH PURPOSE',
              style: TextStyle(
                color: MissionColors.primary,
                fontSize: 10,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Learn. Recall. Improve.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Build consistency across your target examinations, one verified topic at a time.',
              style: TextStyle(
                color: MissionColors.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _stat(
                    'QUIZ ATTEMPTS',
                    '${_attempts.length}',
                    Icons.quiz_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _stat(
                    'AVERAGE SCORE',
                    '${avg.toStringAsFixed(0)}%',
                    Icons.insights_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            const SectionHeader(title: 'PRACTICE LIBRARY'),
            const SizedBox(height: 10),
            _subject(
              'Assam & India GK',
              'Geography · History · Polity · Culture',
              Icons.public_rounded,
              MissionColors.mint,
            ),
            _subject(
              'Mathematics',
              'Arithmetic · Percentages · Number system',
              Icons.calculate_outlined,
              MissionColors.amber,
            ),
            _subject(
              'General Science',
              'Physics · Chemistry · Biology',
              Icons.science_outlined,
              const Color(0xFF9AB6F2),
            ),
            _subject(
              'Reasoning & English',
              'Logic · Verbal ability · Grammar',
              Icons.psychology_alt_outlined,
              const Color(0xFFD2A2D9),
            ),
            const SizedBox(height: 23),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF263C2B), Color(0xFF17231A)],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFF40563F)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DAILY KNOWLEDGE CHECK',
                    style: TextStyle(
                      color: MissionColors.primary,
                      fontSize: 9,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    '5 questions. A sharper recall.',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'A small starter set spanning polity, science, mathematics and Assam geography.',
                    style: TextStyle(
                      color: Color(0xFFB3C2B3),
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        final result = await Navigator.of(context).push<int>(
                          MaterialPageRoute(builder: (_) => const QuizScreen()),
                        );
                        if (result != null) _load();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: MissionColors.primary,
                        foregroundColor: MissionColors.canvas,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'Start quick practice',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: 'RECENT PRACTICE'),
            const SizedBox(height: 10),
            if (_attempts.isEmpty)
              const Text(
                'Completed quizzes will appear here.',
                style: TextStyle(color: MissionColors.dim, fontSize: 11),
              )
            else
              ..._attempts.map((e) {
                final score = (e['score_percent'] as num).toDouble();
                final date = DateTime.fromMillisecondsSinceEpoch(
                  e['completed_at'] as int,
                );
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: MissionColors.surface,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: MissionColors.line),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.assignment_turned_in_outlined,
                        color: MissionColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${date.day}/${date.month}/${date.year} · ${e['total_questions']} questions',
                          style: const TextStyle(
                            fontSize: 11,
                            color: MissionColors.muted,
                          ),
                        ),
                      ),
                      Text(
                        '${score.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: MissionColors.primary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: MissionColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: MissionColors.line),
    ),
    child: Row(
      children: [
        Icon(icon, color: MissionColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 8,
                  letterSpacing: .9,
                  color: MissionColors.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  Widget _subject(String title, String sub, IconData icon, Color color) =>
      Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: MissionColors.surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: MissionColors.line),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    sub,
                    style: const TextStyle(
                      fontSize: 9,
                      color: MissionColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: MissionColors.dim),
          ],
        ),
      );
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int? _selected;
  int _correct = 0;
  bool _submitted = false;
  bool _saving = false;

  Future<void> _next() async {
    if (!_submitted || _selected == null) return;
    if (_selected == _questions[_index].answer) _correct++;
    if (_index == _questions.length - 1) {
      setState(() => _saving = true);
      await AppDatabase.instance.saveQuizAttempt(
        total: _questions.length,
        correct: _correct,
      );
      if (mounted) Navigator.of(context).pop(_correct);
    } else {
      setState(() {
        _index++;
        _selected = null;
        _submitted = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily knowledge check'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'QUESTION ${_index + 1} OF ${_questions.length}',
                    style: const TextStyle(
                      fontSize: 9,
                      letterSpacing: 1.3,
                      color: MissionColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    q.topic.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 8,
                      color: MissionColors.dim,
                      letterSpacing: .8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: (_index + 1) / _questions.length,
                  minHeight: 5,
                  color: MissionColors.primary,
                  backgroundColor: MissionColors.surfaceSoft,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                q.question,
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(fontSize: 23),
              ),
              const SizedBox(height: 22),
              ...List.generate(q.options.length, (i) {
                final selected = _selected == i;
                final correct = i == q.answer;
                final showCorrect = _submitted && correct;
                final showWrong = _submitted && selected && !correct;
                return GestureDetector(
                  onTap: _submitted
                      ? null
                      : () => setState(() => _selected = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: showCorrect
                          ? MissionColors.primary.withOpacity(.12)
                          : showWrong
                          ? MissionColors.red.withOpacity(.1)
                          : selected
                          ? MissionColors.surfaceSoft
                          : MissionColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: showCorrect
                            ? MissionColors.primary
                            : showWrong
                            ? MissionColors.red
                            : selected
                            ? MissionColors.primaryDeep
                            : MissionColors.line,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 27,
                          height: 27,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected || showCorrect
                                ? MissionColors.primary.withOpacity(.18)
                                : MissionColors.surfaceSoft,
                          ),
                          child: showCorrect
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: MissionColors.primary,
                                  size: 16,
                                )
                              : Text(
                                  String.fromCharCode(65 + i),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: MissionColors.muted,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            q.options[i],
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (showWrong)
                          const Icon(
                            Icons.close_rounded,
                            color: MissionColors.red,
                          ),
                      ],
                    ),
                  ),
                );
              }),
              if (_submitted)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: MissionColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: MissionColors.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selected == q.answer
                            ? 'Correct answer'
                            : 'Review this answer',
                        style: TextStyle(
                          color: _selected == q.answer
                              ? MissionColors.primary
                              : MissionColors.amber,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        q.explanation,
                        style: const TextStyle(
                          color: MissionColors.muted,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving
                      ? null
                      : (_submitted
                            ? _next
                            : _selected == null
                            ? null
                            : () => setState(() => _submitted = true)),
                  style: FilledButton.styleFrom(
                    backgroundColor: MissionColors.primary,
                    foregroundColor: MissionColors.canvas,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: Text(
                    _saving
                        ? 'Saving…'
                        : _submitted
                        ? (_index == _questions.length - 1
                              ? 'Finish practice'
                              : 'Next question')
                        : 'Check answer',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
