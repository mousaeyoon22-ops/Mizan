import 'package:flutter/material.dart';
import '../theme/mizan_theme.dart';

class SectionGuide {
  final String title;
  final String purpose;
  final List<String> steps;
  final String accountingEffect;
  final String commonMistake;

  const SectionGuide({
    required this.title,
    required this.purpose,
    required this.steps,
    required this.accountingEffect,
    required this.commonMistake,
  });
}

class MizanGuidance {
  static const Map<String, SectionGuide> guides = {
    'workspace': SectionGuide(
      title: 'دليل لوحة القيادة الرئيسية',
      purpose: 'متابعة السيولة النقدية، الذمم، صافي الربح (IAS 1)، ومؤشر الثقة الدفتري (SHA-256) في نظرة واحدة.',
      steps: [
        'تحقق من تفعيل الدورات القطاعية المناسبة لنشاطك فقط من أسفل اللوحة.',
        'راقب شارة «متوازن 100%» ومؤشر الثقة للتأكد من سلامة القيود.',
        'استخدم أزرار الوصول السريع للانتقال لهيكلة الصناديق والمخازن أو الإشعارات أو الختم الرسمي.',
      ],
      accountingEffect: 'جميع الأرقام تُقرأ مباشرةً من القيود المركّبة الموثّقة في SQLite ولا تقبل التعديل اليدوي العشوائي.',
      commonMistake: 'البدء بتسجيل عمليات حقيقية قبل تصفير البيانات التجريبية (0.00) أو ضبط عملة الدفاتر من تبويب المزيد.',
    ),
    'accounts': SectionGuide(
      title: 'دليل الحسابات والعملاء والعهد',
      purpose: 'تنظيم دليل الحسابات، استيراد العملاء من جهات الاتصال (VCF) أو ملفات CSV/JSON، وإثبات العهد والذمم.',
      steps: [
        'استورد عملاءك عبر زر «استيراد العملاء» وراجع المعاينة التجريبية (Dry-Run) قبل الاعتماد.',
        'اضغط على أي عميل أو حساب لتحرير بياناته، تحديد سقف المديونية، أو إضافة عهدة/ذمة افتتاحية عليه.',
        'استخدم أيقونة القفل بالأعلى لإقفال الفترة المالية بعد مراجعة الشهر لمنع أي تعديل بأثر رجعي.',
      ],
      accountingEffect: 'تصنيف الحساب (أصل، التزام، إيراد، مصروف، عميل، مورد) يحدد تلقائياً أين يظهر في الميزانية وقائمة الدخل.',
      commonMistake: 'تصنيف المورد كـ «عميل» أو تسجيل رصيد افتتاحي دون تحديد هل هو مدين عليه أم دائن له.',
    ),
    'invoices': SectionGuide(
      title: 'دليل الفواتير ودورات العمل (5+1)',
      purpose: 'إصدار فواتير المبيعات والمشتريات والمرتجعات ودورات الخدمات والمقاولات والتصنيع والاشتراكات وتوزيع المياه.',
      steps: [
        'اختر الدورة القطاعية ونوع المستند وطريقة الدفع (العميل اختياري في البيع النقدي المباشر).',
        'اختر الصنف ووحدة القياس (حبة / شدة / كرتون) وسيحوّل النظام الكمية آلياً إلى وحدة الأساس.',
        'بعد الحفظ، صدّر الفاتورة كـ PDF بختم الاعتماد لواتساب أو اطبعها على طابعة حرارية 80مم.',
      ],
      accountingEffect: 'ينشئ النظام قيداً مركّباً متوازناً (نقدية/ذمة + ضريبة + محتجز مقاولات مقابل الإيراد) ويخصم المخزون تلقائياً.',
      commonMistake: 'إدخال سعر الكرتون مع إبقاء الوحدة على «حبة»؛ تحقق دائماً من الوحدة المختارة قبل الحفظ.',
    ),
    'vouchers': SectionGuide(
      title: 'دليل السندات والقيود المركّبة',
      purpose: 'تسجيل سندات القبض والصرف والقيود المركّبة، وتعبئة الحوالات آلياً بلصق نص الرسالة، وعكس الأخطاء.',
      steps: [
        'لصق رسالة حوالة: اضغط أيقونة الرسالة بالأعلى ليقرأ النظام المبلغ والعملة ورقم المرجع تلقائياً.',
        'لتصحيح أي قيد خاطئ، اضغط «قيد عكسي»؛ لا يُحذف القيد الأصلي أبداً حفاظاً على سلسلة التدقيق.',
      ],
      accountingEffect: 'كل قيد يجب أن يتساوى فيه إجمالي المدين مع إجمالي الدائن، ويُختم ببصمة SHA-256 مرتبطة بالقيد السابق.',
      commonMistake: 'عكس الحساب المدين والدائن في سند القبض (في القبض يكون الصندوق مديناً والعميل دائناً).',
    ),
    'inventory': SectionGuide(
      title: 'دليل المخازن والأصناف والوحدات',
      purpose: 'إدارة الأصناف بـ 3 وحدات قياس ومعرّف MGID، والجرد الفعلي، والتحويل بين المخازن، والاستيراد الذكي Upsert.',
      steps: [
        'صدّر قالب الأصناف أولاً، عبّئ أصنافك في Excel/CSV ثم استورده؛ سيحدّث الموجود ويضيف الجديد تلقائياً.',
        'عند إضافة صنف جديد، حدّد وحدة الأساس (×1) ثم معاملات الشدة والكرتون بدقة.',
      ],
      accountingEffect: 'فروق الجرد المخزني تُرحّل تلقائياً كقيد تسوية متوازن على حساب المخزون والإيراد أو المصروف.',
      commonMistake: 'إدخال الكمية الافتتاحية بعدد الكراتين بدلاً من عدد وحدات الأساس.',
    ),
    'structure': SectionGuide(
      title: 'دليل هيكلة الصناديق والمخازن',
      purpose: 'إضافة عدد غير محدود من الصناديق والبنوك والمخازن والفروع وإعادة تسميتها بأمان.',
      steps: [
        'أنشئ صندوقاً لكل عملة أو مندوب توزيع، واربط كل مخزن بالفرع التابع له.',
        'عند إعادة تسمية أي مخزن أو صندوق، يحدّث النظام الاسم تلقائياً في جميع السجلات المرتبطة.',
      ],
      accountingEffect: 'يحفظ النظام سجل إعادة التسمية بتاريخ سريانه في effective_settings دون فقدان أي أرصدة تاريخية.',
      commonMistake: 'إنشاء صندوق جديد بعملة مختلفة دون تحديث سعر صرفها في شاشة العملات.',
    ),
    'notifications': SectionGuide(
      title: 'دليل الإشعارات الاستباقية الذكية',
      purpose: 'متابعة الالتزامات والمستحقات، سقف المديونية، ومعدل اقتراب المخزون من النفاد قبل حدوث العجز.',
      steps: [
        'اختر فئات التنبيهات المطلوبة، وحدد مدة التكرار (يومي/أسبوعي/قبل الاستحقاق بأيام) ونغمة الإشعار.',
        'استخدم زر «تذكير واتساب/SMS» بجانب أي عميل متجاوز للسقف لإرسال إشعار فوري.',
      ],
      accountingEffect: 'تُحسب التنبيهات لحظياً من أرصدة SQLite ومعدل السحب الفعلي للأصناف دون تعديل أي قيد.',
      commonMistake: 'ترك الحد الأدنى للمخزون على الصفر؛ اضبط حد إعادة الطلب لكل صنف مهم لتعمل تنبيهات النفاد بدقة.',
    ),
    'reports': SectionGuide(
      title: 'دليل التقارير الدولية IFRS و SHA-256',
      purpose: 'استعراض ميزان المراجعة، قائمة الدخل (IAS 1)، الميزانية العمومية، وإعادة إنتاج التقارير بتاريخ سابق.',
      steps: [
        'استخدم أيقونة الساعة بالأعلى لاختيار أي تاريخ سابق وإعادة إنتاج ميزان المراجعة في ذلك التاريخ.',
        'صدّر تقرير التدقيق بصيغة PDF ممهوراً بالختم الرسمي وبصمة SHA-256 لمشاركته مع الشركاء أو المدقق.',
      ],
      accountingEffect: 'تُحسب جميع التقارير من سطور القيود الموثّقة فقط (لكل تعامل سجل، ولكل رصيد دليل).',
      commonMistake: 'مقارنة تقرير بعملة فرعية دون مراجعة أسعار الصرف التاريخية في شاشة العملات.',
    ),
  };

  static IconButton helpButton(BuildContext context, String sectionKey) {
    return IconButton(
      tooltip: 'تعليمات وإرشادات هذا القسم',
      icon: const Icon(Icons.help_outline_rounded),
      onPressed: () => showSectionGuide(context, sectionKey),
    );
  }

  static void showSectionGuide(BuildContext context, String sectionKey) {
    final g = guides[sectionKey] ?? guides['workspace']!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.menu_book_rounded, color: MizanColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(g.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(g.purpose, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                const Text('خطوات العمل السليمة:', style: TextStyle(fontWeight: FontWeight.w800, color: MizanColors.primary)),
                const SizedBox(height: 6),
                ...g.steps.asMap().entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('${e.key + 1}. ${e.value}'),
                    )),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MizanColors.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('الأثر المحاسبي: ${g.accountingEffect}',
                      style: const TextStyle(fontSize: 12.5, color: MizanColors.primaryDark)),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MizanColors.accentSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('انتبه لتجنّب هذا الخطأ: ${g.commonMistake}',
                      style: const TextStyle(fontSize: 12.5, color: Color(0xFF92400E))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void showSetupWizardDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('دليل تهيئة نظام ميزان من البداية'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('1. من «المزيد» ← اختر لغتك وعملة الدفاتر (أو حمّل حزمة لغة .json).'),
              SizedBox(height: 6),
              Text('2. اضغط «بدء منشأة جديدة (0.00)» لمسح البيانات التجريبية وتسمية منشأتك.'),
              SizedBox(height: 6),
              Text('3. من «هيكلة الصناديق والمخازن» ← أضف صناديقك ومخازنك وفروعك.'),
              SizedBox(height: 6),
              Text('4. من «الحسابات» ← استورد عملاءك من جهات الاتصال (.vcf) أو CSV وأثبت عهدهم وذممهم.'),
              SizedBox(height: 6),
              Text('5. من «المخازن» ← استورد أصنافك وحدد الوحدات الثلاث وحد إعادة الطلب.'),
              SizedBox(height: 6),
              Text('6. من «الختم الحراري» و«الإشعارات» ← اضبط ختم مؤسستك وتنبيهاتك الدورية، وانطلق!'),
            ],
          ),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('فهمت، لننطلق')),
        ],
      ),
    );
  }
}
