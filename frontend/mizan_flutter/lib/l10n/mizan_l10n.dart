import 'dart:convert';
import 'package:flutter/material.dart';

class MizanLanguage {
  final String code;
  final String nativeName;
  final TextDirection direction;
  final bool isCustom;

  const MizanLanguage(
    this.code,
    this.nativeName,
    this.direction, {
    this.isCustom = false,
  });
}

class MizanL10n {
  static const List<MizanLanguage> builtIn = [
    MizanLanguage('ar', 'العربية', TextDirection.rtl),
    MizanLanguage('en', 'English', TextDirection.ltr),
    MizanLanguage('zh', '中文 (简体)', TextDirection.ltr),
    MizanLanguage('fr', 'Français', TextDirection.ltr),
    MizanLanguage('tr', 'Türkçe', TextDirection.ltr),
    MizanLanguage('ur', 'اردو', TextDirection.rtl),
  ];

  static final List<MizanLanguage> _customLanguages = [];
  static final Map<String, Map<String, String>> _customDicts = {};

  static List<MizanLanguage> get supported => [...builtIn, ..._customLanguages];

  static void registerCustomLanguage({
    required String code,
    required String nativeName,
    required bool isRtl,
    required Map<String, String> translations,
  }) {
    final norm = code.trim().toLowerCase();
    _customLanguages.removeWhere((l) => l.code == norm);
    _customLanguages.add(
      MizanLanguage(
        norm,
        nativeName.trim().isEmpty ? norm.toUpperCase() : nativeName.trim(),
        isRtl ? TextDirection.rtl : TextDirection.ltr,
        isCustom: true,
      ),
    );
    _customDicts[norm] = Map<String, String>.from(translations);
  }

  static String serializeCustomPacksJson() {
    final list = _customLanguages
        .map((l) => {
              'code': l.code,
              'nativeName': l.nativeName,
              'direction': l.direction == TextDirection.rtl ? 'rtl' : 'ltr',
              'translations': _customDicts[l.code] ?? {},
            })
        .toList();
    return jsonEncode(list);
  }

  static void loadCustomPacksFromJson(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) return;
    try {
      final decoded = jsonDecode(rawJson) as List;
      for (final item in decoded) {
        final m = Map<String, dynamic>.from(item as Map);
        final rawTr = Map<String, dynamic>.from(m['translations'] as Map? ?? {});
        registerCustomLanguage(
          code: m['code'].toString(),
          nativeName: m['nativeName']?.toString() ?? m['code'].toString(),
          isRtl: (m['direction']?.toString().toLowerCase() ?? 'ltr') == 'rtl',
          translations: rawTr.map((k, v) => MapEntry(k, v.toString())),
        );
      }
    } catch (_) {}
  }

  static String buildLanguagePackTemplateJson({
    String sampleCode = 'zh',
    String sampleName = '中文 (Custom)',
    String direction = 'ltr',
  }) {
    final Map<String, String> keys = {};
    for (final entry in _dict.entries) {
      keys[entry.key] = entry.value[sampleCode] ?? entry.value['en'] ?? entry.key;
    }
    return const JsonEncoder.withIndent('  ').convert({
      'code': sampleCode,
      'nativeName': sampleName,
      'direction': direction,
      'translations': keys,
    });
  }

  static MizanLanguage byCode(String code) {
    return supported.firstWhere((l) => l.code == code, orElse: () => builtIn.first);
  }

  static bool isRtl(String code) => byCode(code).direction == TextDirection.rtl;

  static String tr(String lang, String key) {
    final custom = _customDicts[lang];
    if (custom != null && (custom[key]?.trim().isNotEmpty ?? false)) {
      return custom[key]!;
    }
    final map = _dict[key];
    if (map == null) return key;
    return map[lang] ?? map['en'] ?? map['ar'] ?? key;
  }

  static String localizedName(
    String lang,
    String fallback,
    Map<String, String> i18n,
  ) {
    final v = i18n[lang];
    if (v != null && v.trim().isNotEmpty) return v;
    if (lang != 'ar' && (i18n['en']?.trim().isNotEmpty ?? false)) {
      return i18n['en']!;
    }
    return fallback;
  }


  static String accountTypeLabel(String lang, String enumName) {
    const map = {
      'asset': {'ar': 'أصل', 'en': 'Asset', 'zh': '资产'},
      'liability': {'ar': 'التزام', 'en': 'Liability', 'zh': '负债'},
      'equity': {'ar': 'حقوق ملكية', 'en': 'Equity', 'zh': '所有者权益'},
      'revenue': {'ar': 'إيراد', 'en': 'Revenue', 'zh': '收入'},
      'expense': {'ar': 'مصروف', 'en': 'Expense', 'zh': '费用'},
      'customer': {'ar': 'عميل', 'en': 'Customer', 'zh': '客户'},
      'supplier': {'ar': 'مورد', 'en': 'Supplier', 'zh': '供应商'},
      'cashbox': {'ar': 'صندوق نقدي', 'en': 'Cashbox', 'zh': '现金账户'},
      'bank': {'ar': 'حساب بنكي', 'en': 'Bank', 'zh': '银行账户'},
      'employee': {'ar': 'موظف / عهدة', 'en': 'Employee', 'zh': '员工'},
    };
    return map[enumName]?[lang] ?? map[enumName]?['en'] ?? enumName;
  }

  static String sectorCycleLabel(String lang, String enumName) {
    const map = {
      'trade': {'ar': 'التجارة والمبيعات', 'en': 'Trade', 'zh': '商贸'},
      'services': {'ar': 'الخدمات والمشاريع', 'en': 'Services', 'zh': '服务'},
      'contracting': {'ar': 'المقاولات والمستخلصات', 'en': 'Contracting', 'zh': '工程承包'},
      'manufacturing': {'ar': 'التصنيع والإنتاج', 'en': 'Manufacturing', 'zh': '生产制造'},
      'subscriptions': {'ar': 'الاشتراكات الدورية', 'en': 'Subscriptions', 'zh': '订阅制'},
      'waterDistribution': {'ar': 'توزيع المياه الميداني', 'en': 'Water Distribution', 'zh': '水务配送'},
    };
    return map[enumName]?[lang] ?? map[enumName]?['en'] ?? enumName;
  }

  static String docTypeLabel(String lang, String enumName) {
    const map = {
      'saleInvoice': {'ar': 'فاتورة مبيعات', 'en': 'Sales Invoice', 'zh': '销售发票'},
      'purchaseInvoice': {'ar': 'فاتورة مشتريات', 'en': 'Purchase Invoice', 'zh': '采购发票'},
      'saleReturn': {'ar': 'مرتجع مبيعات', 'en': 'Sales Return', 'zh': '销售退货'},
      'purchaseReturn': {'ar': 'مرتجع مشتريات', 'en': 'Purchase Return', 'zh': '采购退货'},
      'serviceInvoice': {'ar': 'فاتورة خدمات', 'en': 'Service Invoice', 'zh': '服务账单'},
      'contractCertificate': {'ar': 'مستخلص مقاولات', 'en': 'Contracting Certificate', 'zh': '工程结算单'},
      'manufacturingOrder': {'ar': 'أمر تصنيع (BOM)', 'en': 'Manufacturing Order', 'zh': '生产工单'},
      'subscriptionBilling': {'ar': 'فاتورة اشتراك دوري', 'en': 'Subscription Billing', 'zh': '定期订阅账单'},
      'waterRouteDispatch': {'ar': 'رحلة توزيع مياه', 'en': 'Water Route Dispatch', 'zh': '配送出库单'},
    };
    return map[enumName]?[lang] ?? map[enumName]?['en'] ?? enumName;
  }

  static String paymentTermLabel(String lang, String enumName) {
    const map = {
      'cash': {'ar': 'نقدي فوري', 'en': 'Cash', 'zh': '现金'},
      'credit': {'ar': 'آجل (ذمة)', 'en': 'Credit', 'zh': '赊账'},
      'partial': {'ar': 'دفع جزئي', 'en': 'Partial', 'zh': '部分付款'},
      'gateway': {'ar': 'حوالة / بوابة دفع', 'en': 'Transfer / Gateway', 'zh': '转账/支付网关'},
    };
    return map[enumName]?[lang] ?? map[enumName]?['en'] ?? enumName;
  }

  static String workspaceModeLabel(String lang, String enumName) {
    const map = {
      'easy': {'ar': 'الوضع السهل', 'en': 'Easy Mode', 'zh': '简易模式'},
      'standard': {'ar': 'الوضع القياسي', 'en': 'Standard', 'zh': '标准模式'},
      'professional': {'ar': 'الوضع الاحترافي', 'en': 'Professional', 'zh': '专业模式'},
      'executive': {'ar': 'الوضع التنفيذي', 'en': 'Executive', 'zh': '高管模式'},
      'expressField': {'ar': 'الميدان السريع', 'en': 'Express Field', 'zh': '外勤极速'},
    };
    return map[enumName]?[lang] ?? map[enumName]?['en'] ?? enumName;
  }

  static const Map<String, Map<String, String>> _dict = {
    'app_title': {
      'ar': 'ميزان — Mizan v3.5',
      'en': 'Mizan v3.5 — Global Precision Suite',
      'zh': '米赞 Mizan v3.5 — 全球精准财务平台',
      'fr': 'Mizan v3.5 — Suite Mondiale de Précision',
      'tr': 'Mizan v3.5 — Küresel Hassas Muhasebe',
      'ur': 'میزان v3.5 — عالمی اکاؤنٹنگ پلیٹ فارم',
    },
    'motto': {
      'ar': 'لكل تعامل سجل، ولكل رصيد دليل',
      'en': 'Every dealing has a record, every balance has proof',
      'zh': '每笔往来皆有记录，每项余额皆有凭证',
      'fr': 'Chaque opération enregistrée, chaque solde prouvé ; la précision pour chaque individu et entreprise',
      'tr': 'Her işlem kayıtlı, her bakiye kanıtlı; her birey ve işletme için kusursuz düzen',
      'ur': 'ہر معاملہ درج، ہر بیلنس ثابت؛ ہر فرد اور ادارے کے لیے درست نظام',
    },
    'charter': {
      'ar': 'ميزان.. ثقةٌ تُبنى بقراراتٍ واضحة المصدر',
      'en': 'Mizan: Trust continuously built on source-clear decisions',
      'zh': '米赞：以来源清晰的决策持续铸就信任',
      'fr': 'Un système rigoureux d’enregistrement et d’équilibre absolu transformant chaque mouvement en fait vérifié pour chaque individu, entreprise et secteur.',
      'tr': 'Her finansal ve operasyonel hareketi bireyler, işletmeler ve tüm sektörler için doğrulanmış bir gerçeğe dönüştüren kusursuz bir denge sistemi.',
      'ur': 'ایک محکم نظام جو ہر مالی اور عملی حرکت کو ہر فرد، ادارے اور شعبے کے لیے واضح اور مستند حقیقت میں بدل دیتا ہے۔',
    },
    'official_seal': {
      'ar': 'الختم الحراري والاعتماد الرسمي',
      'en': 'Official Thermal & Digital Seal',
      'zh': '官方热敏与数字认证印章',
      'fr': 'Sceau Officiel Thermique & PDF',
      'tr': 'Resmi Termal ve Dijital Mühür',
      'ur': 'سرکاری تھرمل اور ڈیجیٹل مہر',
    },
    'nav_home': {'ar': 'الرئيسية', 'en': 'Home', 'zh': '首页', 'fr': 'Accueil', 'tr': 'Ana Sayfa', 'ur': 'ہوم'},
    'nav_accounts': {'ar': 'الحسابات والعملاء', 'en': 'Accounts & Parties', 'zh': '账户与客户', 'fr': 'Comptes & Clients', 'tr': 'Hesaplar & Cari', 'ur': 'کھاتے اور گاہک'},
    'nav_invoices': {'ar': 'الفواتير والدورات', 'en': 'Invoices & Cycles', 'zh': '发票与业务周期', 'fr': 'Factures & Cycles', 'tr': 'Fatura & Döngü', 'ur': 'بل اور سائیکلز'},
    'nav_vouchers': {'ar': 'السندات والقيود', 'en': 'Vouchers & Ledger', 'zh': '凭证与总账', 'fr': 'Pièces & Journal', 'tr': 'Fiş & Yevmiye', 'ur': 'واؤچرز و کھاتہ'},
    'nav_inventory': {'ar': 'المخازن والأصناف', 'en': 'Inventory', 'zh': '库存与商品', 'fr': 'Stocks', 'tr': 'Stok & Depo', 'ur': 'اسٹاک و گودام'},
    'nav_network': {'ar': 'الشبكة و MGID', 'en': 'Network & MGID', 'zh': '商业网络与 MGID', 'fr': 'Réseau & MGID', 'tr': 'Ağ & MGID', 'ur': 'نیٹ ورک و MGID'},
    'nav_reports': {'ar': 'التقارير IFRS', 'en': 'IFRS Reports', 'zh': 'IFRS 财务报表', 'fr': 'Rapports IFRS', 'tr': 'IFRS Raporlar', 'ur': 'IFRS رپورٹس'},
    'nav_more': {'ar': 'المزيد', 'en': 'More', 'zh': '更多设置', 'fr': 'Plus', 'tr': 'Diğer', 'ur': 'مزید'},
    'login_subtitle': {
      'ar': 'نواة علائقية SQLite · 18 جدولاً · SHA-256 · ختم اعتماد حراري ورقمي',
      'en': 'Relational SQLite · 18 Tables · SHA-256 · Verified Thermal & Digital Seal',
      'zh': '关系型 SQLite · 18 张表 · SHA-256 · 官方热敏与数字认证印章',
      'fr': 'SQLite Relationnel · 18 Tables · SHA-256 · Sceau Officiel Vérifié',
      'tr': 'İlişkisel SQLite · 18 Tablo · SHA-256 · Resmi Termal & Dijital Mühür',
      'ur': 'ریلیشنل SQLite · 18 جدول · SHA-256 · سرکاری تھرمل اور ڈیجیٹل مہر',
    },
    'login_btn': {'ar': 'دخول إلى المنصة', 'en': 'Enter Workspace', 'zh': '进入工作台', 'fr': 'Ouvrir l’espace', 'tr': 'Çalışma Alanına Gir', 'ur': 'پلیٹ فارم میں داخل ہوں'},
    'email': {'ar': 'البريد الإلكتروني', 'en': 'Email', 'zh': '电子邮箱', 'fr': 'E-mail', 'tr': 'E-posta', 'ur': 'ای میل'},
    'entity': {'ar': 'المنشأة', 'en': 'Entity', 'zh': '企业名称', 'fr': 'Entité', 'tr': 'İşletme', 'ur': 'ادارہ'},
    'branch': {'ar': 'الفرع', 'en': 'Branch', 'zh': '分支机构', 'fr': 'Agence', 'tr': 'Şube', 'ur': 'برانچ'},
    'currency': {'ar': 'العملة', 'en': 'Currency', 'zh': '货币', 'fr': 'Devise', 'tr': 'Para Birimi', 'ur': 'کرنسی'},
    'language': {'ar': 'اللغة العالمية وحزم الترجمة', 'en': 'Global Language & Packs', 'zh': '全球语言与自定义语言包', 'fr': 'Langue & Packs Externes', 'tr': 'Küresel Dil & Paketler', 'ur': 'عالمی زبان اور پیکجز'},
    'structure_hub': {'ar': 'هيكلة الصناديق والمخازن', 'en': 'Cashboxes & Warehouses', 'zh': '资金账户与仓库架构', 'fr': 'Caisses & Entrepôts', 'tr': 'Kasa & Depo Yapısı', 'ur': 'کیش باکس اور گودام'},
    'cash_balance': {'ar': 'رصيد النقد والبنوك', 'en': 'Cash & Banks', 'zh': '现金与银行余额', 'fr': 'Trésorerie', 'tr': 'Nakit & Banka', 'ur': 'نقد اور بینک'},
    'receivables': {'ar': 'ذمم العملاء', 'en': 'Receivables', 'zh': '应收账款', 'fr': 'Créances Clients', 'tr': 'Alacaklar', 'ur': 'وصولیاں'},
    'payables': {'ar': 'ذمم الموردين', 'en': 'Payables', 'zh': '应付账款', 'fr': 'Dettes Fournisseurs', 'tr': 'Borçlar', 'ur': 'ادائیگیاں'},
    'net_profit': {'ar': 'صافي الربح (IAS 1)', 'en': 'Net Profit (IAS 1)', 'zh': '净利润 (IAS 1)', 'fr': 'Résultat Net (IAS 1)', 'tr': 'Net Kâr (IAS 1)', 'ur': 'خالص منافع (IAS 1)'},
    'trust_score': {'ar': 'مؤشر الثقة الدفتري', 'en': 'Ledger Trust Score', 'zh': '总账信用评分', 'fr': 'Score de Confiance', 'tr': 'Defter Güven Puanı', 'ur': 'لیجر ٹرسٹ اسکور'},
    'zero_start': {'ar': 'بدء منشأة جديدة (تصفير كامل 0.00)', 'en': 'Start Fresh Entity (True 0.00 Reset)', 'zh': '新建企业（彻底清零 0.00）', 'fr': 'Nouvelle Entité (Zéro 0.00)', 'tr': 'Yeni İşletme Başlat (Tam 0.00)', 'ur': 'نیا ادارہ شروع کریں (مکمل 0.00)'},
    'fx_center': {'ar': 'العملات وإعادة التقييم IAS 21', 'en': 'FX & IAS 21 Revaluation', 'zh': '多币种与 IAS 21 汇兑重估', 'fr': 'Devises & Réévaluation IAS 21', 'tr': 'Döviz & IAS 21 Değerleme', 'ur': 'کرنسیاں اور IAS 21'},
    'custom_doors': {'ar': 'الأبواب المخصصة وحزم الدول', 'en': 'Custom Doors & Country Packs', 'zh': '自定义模块与国家合规包', 'fr': 'Modules & Packs Pays', 'tr': 'Özel Modüller & Ülke Paketleri', 'ur': 'کسٹم ماڈیولز اور ملکی پیکجز'},
    'export_pdf': {'ar': 'تصدير PDF / واتساب', 'en': 'Export PDF / WhatsApp', 'zh': '导出 PDF / 分享', 'fr': 'Exporter PDF / WhatsApp', 'tr': 'PDF / WhatsApp Paylaş', 'ur': 'PDF / واٹس ایپ شیئر'},
    'thermal_print': {'ar': 'طباعة حرارية 80مم', 'en': '80mm Thermal Print', 'zh': '80mm 热敏打印', 'fr': 'Impression 80mm', 'tr': '80mm Termal Yazdır', 'ur': '80mm تھرمل پرنٹ'},
    'import_csv': {'ar': 'استيراد وتحديث الأصناف (CSV/JSON/TXT)', 'en': 'Import / Upsert Items (CSV/JSON/TXT)', 'zh': '导入/更新商品 (CSV/JSON/TXT)', 'fr': 'Importer/MàJ Articles (CSV/JSON)', 'tr': 'Stok İçe Aktar / Güncelle', 'ur': 'اشیاء امپورٹ / اپڈیٹ'},
    'import_customers': {'ar': 'استيراد العملاء (جهات اتصال VCF / CSV / JSON)', 'en': 'Import Customers (VCF / CSV / JSON)', 'zh': '导入客户 (通讯录 VCF / CSV / JSON)', 'fr': 'Importer Clients (VCF / CSV / JSON)', 'tr': 'Müşteri İçe Aktar (VCF / CSV / JSON)', 'ur': 'گاہک امپورٹ (VCF / CSV / JSON)'},
    'export_csv': {'ar': 'تصدير Excel/CSV', 'en': 'Export Excel/CSV', 'zh': '导出 Excel/CSV', 'fr': 'Exporter Excel/CSV', 'tr': 'Excel/CSV Dışa Aktar', 'ur': 'Excel/CSV ایکسپورٹ'},
    'reverse_entry': {'ar': 'قيد عكسي', 'en': 'Reverse Entry', 'zh': '红字冲销分录', 'fr': 'Contre-passation', 'tr': 'Ters Kayıt', 'ur': 'ریورس انٹری'},
    'save': {'ar': 'حفظ', 'en': 'Save', 'zh': '保存', 'fr': 'Enregistrer', 'tr': 'Kaydet', 'ur': 'محفوظ کریں'},
    'cancel': {'ar': 'إلغاء', 'en': 'Cancel', 'zh': '取消', 'fr': 'Annuler', 'tr': 'İptal', 'ur': 'منسوخ'},
    'balanced': {'ar': 'متوازن 100%', 'en': '100% Balanced', 'zh': '100% 借贷平衡', 'fr': 'Équilibré 100%', 'tr': '%100 Dengeli', 'ur': '100% متوازن'},
    'dark_mode': {'ar': 'الوضع الليلي', 'en': 'Dark Mode', 'zh': '深色模式', 'fr': 'Mode Sombre', 'tr': 'Karanlık Mod', 'ur': 'ڈارک موڈ'},
    'sqlite_active': {'ar': 'محرك SQLite العلائقي (18 جدولاً): نشط ومتصل', 'en': 'Relational SQLite Engine (18 tables): Active', 'zh': '关系型 SQLite 引擎（18 张表）：运行正常', 'fr': 'SQLite Relationnel (18 tables) : Actif', 'tr': 'İlişkisel SQLite (18 tablo): Aktif', 'ur': 'ریلیشنل SQLite (18 جدول): فعال'},
  };
}
