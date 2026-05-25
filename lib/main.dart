import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const StudentGradeApp());
}

class StudentGradeApp extends StatelessWidget {
  const StudentGradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF17324D);
    const mint = Color(0xFF2F9D8F);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nota final del estudiante',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: mint,
          primary: ink,
          secondary: mint,
          surface: const Color(0xFFF6F8FA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8FA),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          backgroundColor: Color(0xFFF6F8FA),
          foregroundColor: ink,
          elevation: 0,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFD3DCE5)),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        useMaterial3: true,
      ),
      home: const GradeFormScreen(),
    );
  }
}

class GradeFormScreen extends StatefulWidget {
  const GradeFormScreen({super.key});

  @override
  State<GradeFormScreen> createState() => _GradeFormScreenState();
}

class _GradeFormScreenState extends State<GradeFormScreen> {
  static const _draftKeys = [
    'studentName',
    'subject',
    'evaluationType',
    'notes',
    'grade1',
    'grade2',
    'grade3',
    'grade4',
    'weight1',
    'weight2',
    'weight3',
    'weight4',
    'passingGrade',
  ];

  final _formKey = GlobalKey<FormState>();
  final _studentNameController = TextEditingController();
  final _subjectController = TextEditingController(text: 'Programacion movil');
  final _notesController = TextEditingController();
  final _gradeControllers = List.generate(4, (_) => TextEditingController());
  final _weightControllers = [
    TextEditingController(text: '30'),
    TextEditingController(text: '30'),
    TextEditingController(text: '40'),
    TextEditingController(text: '0'),
  ];

  String _evaluationType = 'Regular';
  double _passingGrade = 4.0;
  bool _loadingDraft = true;

  bool get _usesExam => _evaluationType == 'Con examen';

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _studentNameController,
      _subjectController,
      _notesController,
      ..._gradeControllers,
      ..._weightControllers,
    ]) {
      controller.addListener(_handleFieldChanged);
    }
    _loadDraft();
  }

  @override
  void dispose() {
    _studentNameController.dispose();
    _subjectController.dispose();
    _notesController.dispose();
    for (final controller in [..._gradeControllers, ..._weightControllers]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    _studentNameController.text = prefs.getString('studentName') ?? '';
    _subjectController.text =
        prefs.getString('subject') ?? 'Programacion movil';
    _notesController.text = prefs.getString('notes') ?? '';

    for (var index = 0; index < 4; index++) {
      _gradeControllers[index].text =
          prefs.getString('grade${index + 1}') ?? '';
      _weightControllers[index].text =
          prefs.getString('weight${index + 1}') ??
          _weightControllers[index].text;
    }

    if (!mounted) return;
    setState(() {
      _evaluationType = prefs.getString('evaluationType') ?? 'Regular';
      _passingGrade = prefs.getDouble('passingGrade') ?? 4.0;
      _loadingDraft = false;
    });
  }

  Future<void> _saveDraft() async {
    if (_loadingDraft) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('studentName', _studentNameController.text);
    await prefs.setString('subject', _subjectController.text);
    await prefs.setString('evaluationType', _evaluationType);
    await prefs.setString('notes', _notesController.text);
    await prefs.setDouble('passingGrade', _passingGrade);

    for (var index = 0; index < 4; index++) {
      await prefs.setString('grade${index + 1}', _gradeControllers[index].text);
      await prefs.setString(
        'weight${index + 1}',
        _weightControllers[index].text,
      );
    }
  }

  void _handleFieldChanged() {
    if (!_loadingDraft && mounted) {
      setState(() {});
    }
    _saveDraft();
  }

  void _updateForm(VoidCallback change) {
    setState(change);
    _saveDraft();
  }

  double? _numberFrom(String value) {
    return double.tryParse(value.replaceAll(',', '.'));
  }

  String? _validateGrade(String? value) {
    final grade = _numberFrom(value ?? '');
    if (grade == null) return 'Ingresa una nota';
    if (grade < 1.0 || grade > 7.0) {
      return 'La nota debe estar entre 1.0 y 7.0';
    }
    return null;
  }

  String? _validateWeight(String? value) {
    final weight = _numberFrom(value ?? '');
    if (weight == null) return 'Ingresa un porcentaje';
    if (weight <= 0 || weight > 100) {
      return 'Debe ser mayor a 0 y maximo 100';
    }
    return null;
  }

  double _activeWeightTotal() {
    var total = 0.0;
    for (var index = 0; index < (_usesExam ? 4 : 3); index++) {
      total += _numberFrom(_weightControllers[index].text) ?? 0;
    }
    return total;
  }

  GradeSummary _buildSummary() {
    final items = <GradeItem>[];
    for (var index = 0; index < (_usesExam ? 4 : 3); index++) {
      items.add(
        GradeItem(
          label: index == 3 ? 'Examen' : 'Nota ${index + 1}',
          grade: _numberFrom(_gradeControllers[index].text)!,
          weight: _numberFrom(_weightControllers[index].text)!,
        ),
      );
    }

    final finalGrade = items.fold<double>(
      0,
      (total, item) => total + item.grade * (item.weight / 100),
    );

    return GradeSummary(
      studentName: _studentNameController.text.trim(),
      subject: _subjectController.text.trim(),
      evaluationType: _evaluationType,
      notes: _notesController.text.trim(),
      items: items,
      finalGrade: finalGrade.clamp(1.0, 7.0).toDouble(),
      passingGrade: _passingGrade,
    );
  }

  void _openSummary() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final total = _activeWeightTotal();
    if ((total - 100).abs() > 0.01) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Los porcentajes activos deben sumar 100%. Ahora suman ${total.toStringAsFixed(1)}%.',
          ),
        ),
      );
      return;
    }

    _saveDraft();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SummaryScreen(summary: _buildSummary()),
      ),
    );
  }

  Future<void> _clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in _draftKeys) {
      await prefs.remove(key);
    }

    _studentNameController.clear();
    _subjectController.text = 'Programacion movil';
    _notesController.clear();
    for (final controller in _gradeControllers) {
      controller.clear();
    }
    _weightControllers[0].text = '30';
    _weightControllers[1].text = '30';
    _weightControllers[2].text = '40';
    _weightControllers[3].text = '0';
    _updateForm(() {
      _evaluationType = 'Regular';
      _passingGrade = 4.0;
    });
  }

  void _setEvaluationType(String value) {
    _updateForm(() {
      _evaluationType = value;
      if (value == 'Regular') {
        _weightControllers[0].text = '30';
        _weightControllers[1].text = '30';
        _weightControllers[2].text = '40';
        _weightControllers[3].text = '0';
      } else {
        _weightControllers[0].text = '25';
        _weightControllers[1].text = '25';
        _weightControllers[2].text = '25';
        _weightControllers[3].text = '25';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalWeight = _activeWeightTotal();
    final isWeightComplete = (totalWeight - 100).abs() <= 0.01;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora de nota final'),
        actions: [
          IconButton(
            tooltip: 'Limpiar',
            onPressed: _clearDraft,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: _loadingDraft
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HeaderPanel(totalWeight: totalWeight),
                      const SizedBox(height: 18),
                      const SectionTitle(
                        icon: Icons.person_outline,
                        title: 'Datos principales',
                      ),
                      TextFormField(
                        controller: _studentNameController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del estudiante',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Ingresa el nombre'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _subjectController,
                        decoration: const InputDecoration(
                          labelText: 'Ramo o asignatura',
                          prefixIcon: Icon(Icons.menu_book_outlined),
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Ingresa el ramo'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Observaciones',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.notes_outlined),
                        ),
                        minLines: 2,
                        maxLines: 4,
                      ),
                      const SizedBox(height: 22),
                      const SectionTitle(
                        icon: Icons.tune_outlined,
                        title: 'Tipo de evaluacion',
                      ),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'Regular',
                            icon: Icon(Icons.checklist_outlined),
                            label: Text('Regular'),
                          ),
                          ButtonSegment(
                            value: 'Con examen',
                            icon: Icon(Icons.school_outlined),
                            label: Text('Con examen'),
                          ),
                        ],
                        selected: {_evaluationType},
                        onSelectionChanged: (selection) {
                          _setEvaluationType(selection.first);
                        },
                      ),
                      const SizedBox(height: 16),
                      LabeledSlider(
                        value: _passingGrade,
                        onChanged: (value) =>
                            _updateForm(() => _passingGrade = value),
                      ),
                      const SizedBox(height: 22),
                      const SectionTitle(
                        icon: Icons.calculate_outlined,
                        title: 'Notas y porcentajes',
                      ),
                      const InfoBanner(),
                      const SizedBox(height: 12),
                      for (
                        var index = 0;
                        index < (_usesExam ? 4 : 3);
                        index++
                      ) ...[
                        GradeInputRow(
                          label: index == 3 ? 'Examen' : 'Nota ${index + 1}',
                          gradeController: _gradeControllers[index],
                          weightController: _weightControllers[index],
                          gradeValidator: _validateGrade,
                          weightValidator: _validateWeight,
                        ),
                        const SizedBox(height: 10),
                      ],
                      WeightStatus(totalWeight: totalWeight),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: isWeightComplete ? _openSummary : null,
                        icon: const Icon(Icons.summarize_outlined),
                        label: const Text('Calcular y ver resumen'),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class HeaderPanel extends StatelessWidget {
  const HeaderPanel({super.key, required this.totalWeight});

  final double totalWeight;

  @override
  Widget build(BuildContext context) {
    final isReady = (totalWeight - 100).abs() <= 0.01;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nota final del estudiante',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ingresa cada nota y su porcentaje. La app calcula automaticamente la ponderacion final.',
            style: TextStyle(color: Colors.white70, height: 1.35),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isReady ? Icons.check_circle_outline : Icons.error_outline,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Ponderacion: ${totalWeight.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class LabeledSlider extends StatelessWidget {
  const LabeledSlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD3DCE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nota minima para aprobar: ${value.toStringAsFixed(1)}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          Slider(
            value: value,
            min: 4,
            max: 5,
            divisions: 10,
            label: value.toStringAsFixed(1),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7F4),
        border: Border.all(color: const Color(0xFFB7E3DA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Color(0xFF1C6B62)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Las notas deben ingresarse entre 1.0 y 7.0. Los porcentajes activos deben sumar exactamente 100%.',
              style: TextStyle(height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class GradeInputRow extends StatelessWidget {
  const GradeInputRow({
    super.key,
    required this.label,
    required this.gradeController,
    required this.weightController,
    required this.gradeValidator,
    required this.weightValidator,
  });

  final String label;
  final TextEditingController gradeController;
  final TextEditingController weightController;
  final FormFieldValidator<String> gradeValidator;
  final FormFieldValidator<String> weightValidator;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD3DCE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: gradeController,
                  decoration: const InputDecoration(
                    labelText: 'Nota',
                    prefixIcon: Icon(Icons.grade_outlined),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
                  ],
                  validator: gradeValidator,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: weightController,
                  decoration: const InputDecoration(
                    labelText: 'Porcentaje',
                    suffixText: '%',
                    prefixIcon: Icon(Icons.percent_outlined),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
                  ],
                  validator: weightValidator,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WeightStatus extends StatelessWidget {
  const WeightStatus({super.key, required this.totalWeight});

  final double totalWeight;

  @override
  Widget build(BuildContext context) {
    final isReady = (totalWeight - 100).abs() <= 0.01;
    final color = isReady
        ? const Color(0xFF1C6B62)
        : Theme.of(context).colorScheme.error;
    return Row(
      children: [
        Icon(
          isReady ? Icons.check_circle_outline : Icons.error_outline,
          color: color,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            isReady
                ? 'La ponderacion esta completa.'
                : 'No se ha completado la ponderacion. Ajusta los porcentajes hasta llegar a 100%.',
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class GradeItem {
  const GradeItem({
    required this.label,
    required this.grade,
    required this.weight,
  });

  final String label;
  final double grade;
  final double weight;

  double get contribution => grade * (weight / 100);
}

class GradeSummary {
  const GradeSummary({
    required this.studentName,
    required this.subject,
    required this.evaluationType,
    required this.notes,
    required this.items,
    required this.finalGrade,
    required this.passingGrade,
  });

  final String studentName;
  final String subject;
  final String evaluationType;
  final String notes;
  final List<GradeItem> items;
  final double finalGrade;
  final double passingGrade;

  bool get isApproved => finalGrade >= passingGrade;

  double get missingPoints =>
      (passingGrade - finalGrade).clamp(0.0, 6.0).toDouble();

  String plainText() {
    final rows = items
        .map(
          (item) =>
              '- ${item.label}: ${item.grade.toStringAsFixed(1)} x ${item.weight.toStringAsFixed(1)}% = ${item.contribution.toStringAsFixed(2)}',
        )
        .join('\n');

    return '''
Resumen de nota final
Estudiante: $studentName
Ramo: $subject
Tipo de evaluacion: $evaluationType

Notas ponderadas:
$rows

Formula:
Nota final = suma de cada nota x (porcentaje / 100)
Nota final = ${finalGrade.toStringAsFixed(2)}
Nota minima para aprobar = ${passingGrade.toStringAsFixed(1)}
Estado = ${isApproved ? 'Aprobado' : 'Reprobado'}
Puntos faltantes para aprobar = ${missingPoints.toStringAsFixed(2)}

Observaciones:
${notes.isEmpty ? 'Sin observaciones.' : notes}
''';
  }
}

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.summary});

  final GradeSummary summary;

  Future<void> _copySummary(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: summary.plainText()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resumen copiado al portapapeles.')),
    );
  }

  Future<void> _generatePdf(BuildContext context) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Resumen de nota final',
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 16),
            pw.Text('Estudiante: ${summary.studentName}'),
            pw.Text('Ramo: ${summary.subject}'),
            pw.Text('Tipo de evaluacion: ${summary.evaluationType}'),
            pw.SizedBox(height: 16),
            pw.TableHelper.fromTextArray(
              headers: const ['Evaluacion', 'Nota', 'Porcentaje', 'Aporte'],
              data: summary.items
                  .map(
                    (item) => [
                      item.label,
                      item.grade.toStringAsFixed(1),
                      '${item.weight.toStringAsFixed(1)}%',
                      item.contribution.toStringAsFixed(2),
                    ],
                  )
                  .toList(),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              'Nota final: ${summary.finalGrade.toStringAsFixed(2)}',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('Estado: ${summary.isApproved ? 'Aprobado' : 'Reprobado'}'),
            pw.Text(
              'Nota minima para aprobar: ${summary.passingGrade.toStringAsFixed(1)}',
            ),
            pw.Text(
              'Puntos faltantes: ${summary.missingPoints.toStringAsFixed(2)}',
            ),
            pw.SizedBox(height: 16),
            pw.Text('Observaciones:'),
            pw.Text(
              summary.notes.isEmpty ? 'Sin observaciones.' : summary.notes,
            ),
          ],
        ),
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'nota_final_${summary.studentName.replaceAll(' ', '_')}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = summary.isApproved
        ? const Color(0xFF1C6B62)
        : Theme.of(context).colorScheme.error;

    return Scaffold(
      appBar: AppBar(title: const Text('Resumen final')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD3DCE5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.studentName,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    Text('${summary.subject} | ${summary.evaluationType}'),
                    const SizedBox(height: 18),
                    Text(
                      summary.finalGrade.toStringAsFixed(2),
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    Text(
                      summary.isApproved ? 'Aprobado' : 'Reprobado',
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const SectionTitle(
                icon: Icons.receipt_long_outlined,
                title: 'Detalle de ponderacion',
              ),
              const SizedBox(height: 10),
              for (final item in summary.items)
                SummaryLine(
                  label: item.label,
                  value:
                      '${item.grade.toStringAsFixed(1)} x ${item.weight.toStringAsFixed(1)}% = ${item.contribution.toStringAsFixed(2)}',
                ),
              SummaryLine(
                label: 'Nota minima',
                value: summary.passingGrade.toStringAsFixed(1),
              ),
              SummaryLine(
                label: 'Puntos faltantes',
                value: summary.missingPoints.toStringAsFixed(2),
              ),
              const SizedBox(height: 18),
              const Text(
                'Resumen copiable',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD3DCE5)),
                ),
                child: SelectableText(summary.plainText()),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => _copySummary(context),
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Copiar resumen'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _generatePdf(context),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Generar PDF'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SummaryLine extends StatelessWidget {
  const SummaryLine({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD3DCE5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Text(value),
        ],
      ),
    );
  }
}
