import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../navigation/app_nav.dart';

const Color primaryColor = Color(0xFF3525CD);
const Color secondaryColor = Color(0xFF006C49);
const Color backgroundColor = Color(0xFFFAF8FF);
const Color surfaceColor = Colors.white;
const Color softColor = Color(0xFFF2F3FF);
const Color textColor = Color(0xFF131B2E);
const Color mutedColor = Color(0xFF777587);

class CompanyCreateJobPage extends StatefulWidget {
  final Map<String, dynamic>? job;

  const CompanyCreateJobPage({super.key, this.job});

  @override
  State<CompanyCreateJobPage> createState() => _CompanyCreateJobPageState();
}

class _CompanyCreateJobPageState extends State<CompanyCreateJobPage> {
  final _jobTitleController = TextEditingController();
  final _locationController = TextEditingController();
  final _minSalaryController = TextEditingController();
  final _maxSalaryController = TextEditingController();
  final _skillController = TextEditingController();
  final _descriptionController = TextEditingController();

  String department = 'engineering';
  String employmentType = 'full-time';
  String workplaceType = 'hybrid';
  String experienceLevel = 'fresh_grad';

  bool hideSalary = false;
  bool isGenerating = false;
  bool saving = false;

  bool get isEdit => widget.job != null;

  @override
  void initState() {
    super.initState();
    final j = widget.job;
    if (j == null) return;
    _jobTitleController.text = (j['title'] ?? '').toString();
    _locationController.text = (j['location'] ?? '').toString();
    _descriptionController.text = (j['description'] ?? '').toString();
    _minSalaryController.text = (j['minSalary'] ?? '').toString();
    _maxSalaryController.text = (j['maxSalary'] ?? '').toString();
    skills.addAll(List<String>.from((j['skills'] as List? ?? []).map((e) => e.toString())));
    final level = (j['experienceLevel'] ?? '').toString();
    if (['fresh_grad', 'junior', 'mid', 'senior'].contains(level)) {
      experienceLevel = level;
    }
    final type = (j['type'] ?? '').toString();
    employmentType = type.contains('تدريب')
        ? 'internship'
        : type.contains('جزئي')
            ? 'part-time'
            : 'full-time';
    workplaceType = type.contains('عن بُعد')
        ? 'remote'
        : type.contains('المقر')
            ? 'onsite'
            : 'hybrid';
    final chosen = List<String>.from((j['benefits'] as List? ?? []).map((e) => e.toString()));
    for (final key in benefits.keys.toList()) {
      benefits[key] = chosen.contains(key);
    }
  }

  final List<String> skills = [];

  final Map<String, bool> benefits = {
    'تأمين طبي شامل وعائلي': true,
    'مكافآت وحوافز أداء سنوية': true,
    'ساعات عمل مرنة ومراعاة دراسية': true,
    'ميزانية دورات وتطوير مهني': true,
  };

  final Map<String, IconData> benefitIcons = {
    'تأمين طبي شامل وعائلي': Icons.health_and_safety_outlined,
    'مكافآت وحوافز أداء سنوية': Icons.military_tech_outlined,
    'ساعات عمل مرنة ومراعاة دراسية': Icons.access_time,
    'ميزانية دورات وتطوير مهني': Icons.menu_book_outlined,
  };

  @override
  void dispose() {
    _jobTitleController.dispose();
    _locationController.dispose();
    _minSalaryController.dispose();
    _maxSalaryController.dispose();
    _skillController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void showMessage(String message, {IconData icon = Icons.check_circle}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF283044),
          duration: const Duration(seconds: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Row(
            children: [
              Icon(icon, color: const Color(0xFF6FFBBE)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
  }

  void addSkill() {
    final value = _skillController.text.trim();

    if (value.isEmpty) {
      showMessage('اكتب اسم المهارة أولاً', icon: Icons.info_outline);
      return;
    }

    if (skills.any((skill) => skill.toLowerCase() == value.toLowerCase())) {
      showMessage('المهارة موجودة بالفعل', icon: Icons.info_outline);
      return;
    }

    setState(() {
      skills.add(value);
      _skillController.clear();
    });
  }

  Future<void> generateDescription() async {
    if (isGenerating) return;
    final title = _jobTitleController.text.trim();
    if (title.isEmpty) {
      showMessage('اكتب مسمى الوظيفة أولاً', icon: Icons.info_outline);
      return;
    }
    setState(() => isGenerating = true);
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    final skillLines = skills.isEmpty
        ? '• إتقان الأدوات والتقنيات المرتبطة بالوظيفة.'
        : skills.map((s) => '• خبرة عملية في $s.').join('\n');
    _descriptionController.text =
        'نبحث عن $title للانضمام إلى فريقنا والمساهمة في بناء منتجات رقمية عالية الجودة.\n'
        'المسؤوليات الرئيسية:\n'
        '• تنفيذ المهام المطلوبة بجودة عالية وفي المواعيد المحددة.\n'
        '• التعاون مع الفريق ومشاركة المعرفة بشكل مستمر.\n'
        'المتطلبات والكفاءات:\n'
        '$skillLines\n'
        '• شغف بالتعلم وروح العمل الجماعي.';

    setState(() => isGenerating = false);

    showMessage(
      'تم إنشاء مسودة الوصف الوظيفي، راجعها وعدّلها كما تشاء ✨',
      icon: Icons.auto_awesome,
    );
  }

  Future<void> publishJob() => _submit('active');

  Future<void> _submit(String status) async {
    if (saving) return;
    if (_jobTitleController.text.trim().length < 3) {
      showMessage('من فضلك أدخل مسمى الوظيفة', icon: Icons.error_outline);
      return;
    }

    final min = int.tryParse(_minSalaryController.text.trim());
    final max = int.tryParse(_maxSalaryController.text.trim());
    if (!hideSalary && min != null && max != null && min > max) {
      showMessage('الحد الأدنى للراتب أكبر من الحد الأقصى', icon: Icons.error_outline);
      return;
    }

    const employmentLabels = {
      'full-time': 'دوام كامل',
      'part-time': 'دوام جزئي',
      'internship': 'تدريب',
    };
    const workplaceLabels = {
      'onsite': 'من المقر',
      'hybrid': 'هجين',
      'remote': 'عن بُعد',
    };

    final body = <String, dynamic>{
      'title': _jobTitleController.text.trim(),
      'location': _locationController.text.trim(),
      'description': _descriptionController.text.trim(),
      'workType': '${employmentLabels[employmentType]} / ${workplaceLabels[workplaceType]}',
      'experienceLevel': experienceLevel,
      'minSalary': hideSalary ? null : min,
      'maxSalary': hideSalary ? null : max,
      'skills': skills,
      'benefits': benefits.entries.where((e) => e.value).map((e) => e.key).toList(),
    };

    setState(() => saving = true);
    try {
      if (isEdit) {
        await ApiService.put('/companies/jobs/${widget.job!['id']}', body);
      } else {
        await ApiService.post('/companies/jobs', {...body, 'status': status});
      }
      if (!mounted) return;
      setState(() => saving = false);
      showMessage(
        isEdit
            ? 'تم تحديث الوظيفة'
            : status == 'draft'
                ? 'تم حفظ المسودة 💾'
                : 'تم نشر الشاغر بنجاح! 🚀',
        icon: Icons.check_circle,
      );
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => saving = false);
      showMessage(ApiService.messageOf(error), icon: Icons.error_outline);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          shadowColor: Colors.black.withOpacity(0.04),
          centerTitle: true,
          leading: IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_forward, color: textColor),
          ),
          title: const Text(
            'نشر وظيفة جديدة',
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => AppNav.openNotifications(context),
              icon: const Icon(Icons.notifications_none, color: mutedColor),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: primaryColor,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => showMessage('الملف الشخصي'),
                  icon: const Icon(
                    Icons.person_outline,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 155),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildIntro(),
                  const SizedBox(height: 14),
                  _buildBasicInfo(),
                  const SizedBox(height: 14),
                  _buildExperience(),
                  const SizedBox(height: 14),
                  _buildSkills(),
                  const SizedBox(height: 14),
                  _buildDescription(),
                  const SizedBox(height: 14),
                  _buildBenefits(),
                ],
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomActions(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntro() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.09),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt, color: primaryColor, size: 17),
              SizedBox(width: 5),
              Flexible(
                child: Text(
                  'مدعوم بنظام المطابقة الذكية للطلاب والخريجين',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'أضف شاغراً جديداً للوصول إلى أفضل الكفاءات الأكاديمية والمهنية المناسبة لاحتياجات فريقك بأسلوب دقيق وفوري.',
          style: TextStyle(
            color: mutedColor,
            fontSize: 13,
            height: 1.7,
          ),
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required String step,
    required Color color,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 19),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  step,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          child,
        ],
      ),
    );
  }

  Widget _buildLabel(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (required)
            const Text(
              ' *',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller, {
    String? hint,
    IconData? icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textDirection: TextDirection.rtl,
      style: const TextStyle(fontSize: 13, color: textColor),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: mutedColor, fontSize: 12),
        filled: true,
        fillColor: softColor,
        prefixIcon: icon == null ? null : Icon(icon, size: 19),
        prefixIconColor: mutedColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: primaryColor.withOpacity(0.5),
            width: 1.3,
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfo() {
    return _buildSection(
      title: 'المعلومات الأساسية',
      icon: Icons.badge_outlined,
      step: 'خطوة 1 من 5',
      color: primaryColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLabel('مسمى الوظيفة', required: true),
          _buildTextField(
            _jobTitleController,
            icon: Icons.work_outline,
            hint: 'مثال: مطور برمجيات',
          ),
          const SizedBox(height: 7),
          const Text(
            'يفضل مسمى واضح يساعد خوارزميات الذكاء الاصطناعي في جلب أنسب المرشحين.',
            style: TextStyle(color: mutedColor, fontSize: 11, height: 1.5),
          ),
          const SizedBox(height: 15),
          _buildLabel('القسم / الإدارة', required: true),
          _buildDropdown(
            value: department,
            items: const {
              'engineering': 'الهندسة والتقنية (Engineering & Tech)',
              'product': 'تصميم وتجربة المستخدم (Product & UI/UX)',
              'marketing': 'التسويق ونمو الأعمال (Marketing & Growth)',
              'finance': 'المالية والمحاسبة (Finance & Accounting)',
              'hr': 'الموارد البشرية والعمليات (HR & Operations)',
              'sales': 'المبيعات وتطوير الأعمال (Sales & Business)',
            },
            onChanged: (value) => setState(() => department = value!),
          ),
          const SizedBox(height: 15),
          _buildLabel('نوع الدوام'),
          _buildChoiceGrid(
            values: const [
              ('full-time', 'دوام كامل', Icons.schedule),
              ('part-time', 'دوام جزئي', Icons.timelapse),
              ('internship', 'تدريب Internship', Icons.school_outlined),
              ('freelance', 'عمل حر Freelance', Icons.laptop_mac),
            ],
            selected: employmentType,
            onChanged: (value) => setState(() => employmentType = value),
            columns: 2,
          ),
          const SizedBox(height: 15),
          _buildLabel('نمط العمل'),
          _buildChoiceGrid(
            values: const [
              ('onsite', 'من المقر', Icons.apartment),
              ('hybrid', 'هجين (Hybrid)', Icons.swap_horiz),
              ('remote', 'عن بُعد تام', Icons.public),
            ],
            selected: workplaceType,
            onChanged: (value) => setState(() => workplaceType = value),
            columns: 3,
          ),
          const SizedBox(height: 15),
          _buildLabel('موقع المقر الرئيسي'),
          _buildTextField(
            _locationController,
            icon: Icons.location_on_outlined,
            hint: 'القاهرة الجديدة، المعادي، الإسكندرية...',
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required Map<String, String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: softColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.expand_more),
          style: const TextStyle(color: textColor, fontSize: 12),
          items: items.entries.map((entry) {
            return DropdownMenuItem(
              value: entry.key,
              child: Text(
                entry.value,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildChoiceGrid({
    required List<(String, String, IconData)> values,
    required String selected,
    required ValueChanged<String> onChanged,
    required int columns,
  }) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: values.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        mainAxisExtent: 48,
      ),
      itemBuilder: (context, index) {
        final item = values[index];
        final active = selected == item.$1;

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onChanged(item.$1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              color: active ? primaryColor : const Color(0xFFEAEDFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  item.$3,
                  size: 17,
                  color: active ? Colors.white : textColor,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    item.$2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: active ? Colors.white : textColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRadioOption({
    required String value,
    required String title,
    required String subtitle,
    String? badge,
  }) {
    final selected = experienceLevel == value;

    return InkWell(
      onTap: () => setState(() => experienceLevel = value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: selected ? primaryColor.withOpacity(0.09) : softColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? primaryColor.withOpacity(0.18) : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? primaryColor : mutedColor,
              size: 19,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: selected ? primaryColor : textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: mutedColor,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            if (badge != null && selected)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExperience() {
    return _buildSection(
      title: 'الخبرة والتعويض المالي',
      icon: Icons.payments_outlined,
      step: 'خطوة 2 من 5',
      color: secondaryColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLabel('مستوى الخبرة المستهدف'),
          _buildRadioOption(
            value: 'fresh_grad',
            title: 'طلاب وخريجون جدد 🎓',
            subtitle: 'التركيز على المشروعات الأكاديمية والشغف التقني',
            badge: 'أولوية',
          ),
          _buildRadioOption(
            value: 'junior',
            title: 'مبتدئ (1 - 3 سنوات)',
            subtitle: 'خبرة عملية أولية وسرعة اندماج',
          ),
          _buildRadioOption(
            value: 'mid',
            title: 'متوسط (3 - 5 سنوات)',
            subtitle: 'استقلالية في التنفيذ ومستوى احترافي',
          ),
          _buildRadioOption(
            value: 'senior',
            title: 'أول / خبير (5+ سنوات)',
            subtitle: 'إشراف وتوجيه معماري وفريق عمل',
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'نطاق الراتب الشهري الصافي',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Text(
                'جنيه مصري (EGP)',
                style: TextStyle(color: mutedColor, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _salaryField('الحد الأدنى', _minSalaryController),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _salaryField('الحد الأقصى', _maxSalaryController),
              ),
            ],
          ),
          const SizedBox(height: 10),
          CheckboxListTile(
            value: hideSalary,
            onChanged: (value) => setState(() => hideSalary = value ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: primaryColor,
            dense: true,
            title: const Text(
              'إخفاء الراتب عن العامة (يظهر كـ "تنافسي يُحدد بعد المقابلة التقنية")',
              style: TextStyle(color: mutedColor, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _salaryField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: mutedColor, fontSize: 11),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            suffixText: 'ج.م',
            filled: true,
            fillColor: softColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkills() {
    return _buildSection(
      title: 'المهارات والتوافق الذكي',
      icon: Icons.psychology_outlined,
      step: 'خطوة 3 من 5',
      color: const Color(0xFF885500),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEAEDFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome, color: primaryColor, size: 21),
                SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'محرك المطابقة الأكاديمية الذكي',
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'يقوم النظام بمطابقة مشروعات الطلاب ودرجاتهم المعتمدة في هذه المهارات، مع ترتيب قوائم المتقدمين حسب درجة التوافق تلقائياً.',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 11,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          _buildLabel('أضف المهارات المطلوبة'),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  _skillController,
                  hint: 'مثل: Next.js, Redux...',
                  icon: Icons.code,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: addSkill,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('إضافة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            'المهارات المحددة حتى الآن:',
            style: TextStyle(
              color: mutedColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 7,
            runSpacing: 8,
            children: skills.map((skill) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAEDFF),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 14,
                      color: secondaryColor,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      skill,
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 5),
                    InkWell(
                      onTap: () => setState(() => skills.remove(skill)),
                      child: const Icon(
                        Icons.close,
                        size: 15,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return _buildSection(
      title: 'الوصف والمسؤوليات',
      icon: Icons.description_outlined,
      step: 'خطوة 4 من 5',
      color: primaryColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: isGenerating ? null : generateDescription,
              icon: isGenerating
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryColor,
                      ),
                    )
                  : const Icon(Icons.auto_awesome, size: 19),
              label: Text(
                isGenerating
                    ? 'جاري صياغة الوصف...'
                    : 'توليد وصف وظيفي متكامل بالذكاء الاصطناعي ✨',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE2DFFF),
                foregroundColor: primaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'المسؤوليات والشروط الأساسية',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Text(
                'يدعم التنسيق المباشر',
                style: TextStyle(color: mutedColor, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _descriptionController,
            maxLines: 9,
            minLines: 6,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              color: textColor,
              fontSize: 12,
              height: 1.7,
            ),
            decoration: InputDecoration(
              hintText: 'اكتب نبذة عن الدور والمسؤوليات اليومية...',
              hintStyle: const TextStyle(color: mutedColor, fontSize: 12),
              filled: true,
              fillColor: softColor,
              contentPadding: const EdgeInsets.all(13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primaryColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefits() {
    return _buildSection(
      title: 'مزايا وحوافز العمل',
      icon: Icons.card_giftcard_outlined,
      step: 'خطوة 5 من 5',
      color: secondaryColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'تسهم المزايا الواضحة في رفع نسبة إقبال الطلاب المتميزين وأصحاب المعدلات العليا بنسبة 40%.',
            style: TextStyle(
              color: mutedColor,
              fontSize: 11,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 13),
          ...benefits.entries.map((entry) {
            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: softColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    benefitIcons[entry.key],
                    color: primaryColor,
                    size: 21,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      entry.key,
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Checkbox(
                    value: entry.value,
                    onChanged: (value) {
                      setState(() {
                        benefits[entry.key] = value ?? false;
                      });
                    },
                    activeColor: primaryColor,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 22),
      decoration: BoxDecoration(
        color: backgroundColor.withOpacity(0.97),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 49,
                    child: ElevatedButton.icon(
                      onPressed: publishJob,
                      icon: const Icon(Icons.rocket_launch, size: 19),
                      label: const Text(
                        'نشر الوظيفة ومطابقة المرشحين',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                SizedBox(
                  height: 49,
                  child: ElevatedButton.icon(
                    onPressed: (saving || isEdit) ? null : () => _submit('draft'),
                    icon: const Icon(Icons.save_outlined, size: 17),
                    label: const Text(
                      'مسودة',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDAE2FD),
                      foregroundColor: textColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.verified,
                  size: 14,
                  color: secondaryColor,
                ),
                SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'سيتم مراجعة الإعلان والموافقة عليه فورياً ونشره لآلاف الطلاب المؤهلين',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
