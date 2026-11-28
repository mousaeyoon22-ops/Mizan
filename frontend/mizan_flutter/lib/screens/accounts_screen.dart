import 'package:flutter/material.dart';
import '../db/mizan_database.dart';
import '../l10n/mizan_l10n.dart';
import '../models/mizan_models.dart';
import '../outputs/mizan_outputs.dart';
import '../state/mizan_store.dart';
import '../theme/mizan_theme.dart';
import '../widgets/mizan_guidance.dart';
import '../widgets/mizan_widgets.dart';

class AccountsScreen extends StatelessWidget {
  final MizanStore store;
  const AccountsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(store.t('nav_accounts')),
          actions: [
            MizanGuidance.helpButton(context, 'accounts'),
            IconButton(
              tooltip: store.t('import_customers'),
              icon: const Icon(Icons.contact_phone_outlined),
              onPressed: () => _handleCustomerFileImport(context),
            ),
            IconButton(
              tooltip: 'تصدير العملاء CSV',
              icon: const Icon(Icons.download_outlined),
              onPressed: () => MizanOutputs.exportCustomersCsv(store.accounts),
            ),
            IconButton(
              tooltip: 'إقفال الفترة المالية',
              icon: Icon(store.fiscalLockDate != null ? Icons.lock : Icons.lock_open),
              onPressed: () => _toggleFiscalLock(context),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'دليل الحسابات والعملاء'),
              Tab(text: 'الأصول الثابتة'),
              Tab(text: 'الموازنات'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAccountsTab(context),
            _buildFixedAssetsTab(context),
            _buildBudgetsTab(context),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAccountDialog(context),
          icon: const Icon(Icons.add),
          label: const Text('حساب / عميل جديد'),
        ),
      ),
    );
  }

  Widget _buildAccountsTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => _handleCustomerFileImport(context),
                  icon: const Icon(Icons.upload_file_outlined, size: 18),
                  label: Text(store.t('import_customers')),
                ),
                OutlinedButton.icon(
                  onPressed: () => MizanOutputs.exportCustomersCsv(store.accounts),
                  icon: const Icon(Icons.table_chart_outlined, size: 18),
                  label: const Text('قالب / تصدير العملاء'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        ...store.accounts.map((a) {
          final displayName = MizanL10n.localizedName(store.languageCode, a.name, a.nameI18n);
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              onTap: () => _openAccountDetailSheet(context, a),
              leading: CircleAvatar(
                backgroundColor: MizanColors.primarySoft,
                child: Text(
                  a.code.length >= 2 ? a.code.substring(0, 2) : a.code,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: MizanColors.primary),
                ),
              ),
              title: Text('$displayName (${a.code})', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  Text('${MizanL10n.accountTypeLabel(store.languageCode, a.type.name)} · ${a.currency}${a.phone.isNotEmpty ? " · ${a.phone}" : ""}'),
                  if (a.isOverCreditLimit)
                    const MizanBadge(text: 'تجاوز سقف المديونية!', color: MizanColors.danger),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${a.balance.toStringAsFixed(2)} ${a.currency}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: a.balance >= 0 ? MizanColors.primary : MizanColors.danger,
                    ),
                  ),
                  const Text('اضغط للتحرير / العهدة', style: TextStyle(fontSize: 10, color: MizanColors.muted)),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _openAccountDetailSheet(BuildContext context, MizanAccount acc) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${acc.name} (${acc.code})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('الهاتف: ${acc.phone.isEmpty ? "غير مسجل" : acc.phone} · الرصيد الحالي: ${acc.balance.toStringAsFixed(2)} ${acc.currency}'),
              Text('المخزن الافتراضي: ${acc.defaultWarehouse} · سقف المديونية: ${acc.creditLimit}'),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _openCustodyBalanceDialog(context, acc);
                },
                icon: const Icon(Icons.account_balance_wallet_outlined),
                label: const Text('إضافة عهدة / ذمة / رصيد افتتاحي على هذا الحساب'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _showAccountDialog(context, existing: acc);
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('تحرير بيانات العميل / الحساب'),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      final msg = '${store.entityName}\nكشف رصيد: ${acc.name}\nالرصيد الحالي: ${acc.balance.toStringAsFixed(2)} ${acc.currency}\n«${store.t('motto')}»';
                      MizanOutputs.sendDirectWhatsApp(acc.phone, msg);
                    },
                    icon: const Icon(Icons.chat_outlined, size: 17),
                    label: const Text('واتساب مباشر'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      final msg = '${store.entityName} - رصيد ${acc.name}: ${acc.balance.toStringAsFixed(2)} ${acc.currency}';
                      MizanOutputs.sendDirectSms(acc.phone, msg);
                    },
                    icon: const Icon(Icons.sms_outlined, size: 17),
                    label: const Text('رسالة SMS'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      final msg = '${store.entityName}\nAccount: ${acc.name}\nBalance: ${acc.balance.toStringAsFixed(2)} ${acc.currency}\n${store.t('motto')}';
                      MizanOutputs.sendDirectEmail(subject: '${store.entityName} — ${acc.name}', body: msg);
                    },
                    icon: const Icon(Icons.email_outlined, size: 17),
                    label: const Text('بريد إلكتروني'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openCustodyBalanceDialog(BuildContext context, MizanAccount party) {
    final amtCtrl = TextEditingController();
    final descCtrl = TextEditingController(text: 'إثبات عهدة / ذمة على ${party.name}');
    bool isDebit = true;
    String contraId = 'acc-eq';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text('إضافة عهدة / ذمة: ${party.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'المبلغ (${party.currency})'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<bool>(
                  value: isDebit,
                  decoration: const InputDecoration(labelText: 'طبيعة الحركة'),
                  items: const [
                    DropdownMenuItem(value: true, child: Text('مدين عليه (عهدة / ذمة لنا)')),
                    DropdownMenuItem(value: false, child: Text('دائن له (رصيد له / دفعة مقدمة)')),
                  ],
                  onChanged: (v) => setSt(() => isDebit = v ?? true),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: store.accounts.any((a) => a.id == contraId) ? contraId : store.accounts.first.id,
                  decoration: const InputDecoration(labelText: 'الحساب المقابل للترحيل'),
                  items: store.accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                  onChanged: (v) => setSt(() => contraId = v ?? contraId),
                ),
                const SizedBox(height: 8),
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'البيان')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(store.t('cancel'))),
            FilledButton(
              onPressed: () async {
                final err = await store.postPartyCustodyOrBalance(
                  party: party,
                  amount: double.tryParse(amtCtrl.text) ?? 0,
                  isDebitOnParty: isDebit,
                  description: descCtrl.text,
                  contraAccountId: contraId,
                );
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(err ?? 'تم إثبات العهدة/الذمة بقيد مزدوج موثّق بـ SHA-256.')),
                  );
                }
              },
              child: Text(store.t('save')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleCustomerFileImport(BuildContext context) async {
    final res = await MizanOutputs.pickMultiFormatFileForDryRun(includeContactsVcf: true);
    if (res == null || !context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('معاينة استيراد العملاء (${res.format})'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الملف: ${res.fileName}'),
              Text('عدد السجلات الجاهزة للاستيراد: ${res.previewRows.length}'),
              if (res.warnings.isNotEmpty)
                Text('ملاحظات: ${res.warnings.join(" | ")}', style: const TextStyle(color: MizanColors.danger)),
              const SizedBox(height: 8),
              ...res.previewRows.take(6).map(
                    (r) => Text(
                      '• ${r['Name'] ?? r['الاسم'] ?? r['name'] ?? ''} ${r['Phone'] ?? r['الهاتف'] ?? ''}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(store.t('cancel'))),
          FilledButton(
            onPressed: () async {
              final added = await store.importCustomersFromDryRun(res.previewRows);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم استيراد $added عميل بنجاح! اضغط على أي عميل لتحريره وإضافة العهد والذمم.')),
                );
              }
            },
            child: const Text('اعتماد الاستيراد'),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedAssetsTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        FilledButton.icon(
          onPressed: () => _showAddAssetDialog(context),
          icon: const Icon(Icons.add_business_outlined),
          label: const Text('تسجيل أصل ثابت جديد'),
        ),
        const SizedBox(height: 12),
        if (store.fixedAssets.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('لا توجد أصول ثابتة مسجلة بعد. أضف مركبة أو معدة لتشغيل الإهلاك الشهري الآلي.'),
            ),
          ),
        ...store.fixedAssets.map((fa) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(fa.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  'التكلفة: ${fa.acquisitionCost.toStringAsFixed(2)} · مجمع الإهلاك: ${fa.accumulatedDepreciation.toStringAsFixed(2)} · الصافي: ${fa.netBookValue.toStringAsFixed(2)}',
                ),
                trailing: OutlinedButton(
                  onPressed: () async {
                    final err = await store.runMonthlyDepreciation(fa.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(err ?? 'تم ترحيل قسط الإهلاك الشهري بقيد مزدوج متوازن.')),
                      );
                    }
                  },
                  child: const Text('إهلاك شهري'),
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildBudgetsTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        FilledButton.icon(
          onPressed: () => _showAddBudgetDialog(context),
          icon: const Icon(Icons.pie_chart_outline),
          label: const Text('إضافة بند موازنة تقديرية'),
        ),
        const SizedBox(height: 12),
        ...store.budgets.map((b) {
          final acc = store.accounts.where((a) => a.id == b.accountId).toList();
          final actual = acc.isNotEmpty ? acc.first.balance.abs() : 0.0;
          final pct = b.plannedAmount > 0 ? (actual / b.plannedAmount).clamp(0.0, 1.5) : 0.0;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${b.accountName} (${b.periodLabel})', style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: pct.clamp(0.0, 1.0)),
                  const SizedBox(height: 6),
                  Text('الفعلي: ${actual.toStringAsFixed(2)} / المخطط: ${b.plannedAmount.toStringAsFixed(2)} ${store.bookCurrency}'),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _toggleFiscalLock(BuildContext context) async {
    if (store.fiscalLockDate != null) {
      await store.setFiscalLockDate(null);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم فتح الفترة المالية.')));
      }
      return;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      await store.setFiscalLockDate(picked);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم إقفال الفترة المالية حتى ${picked.toIso8601String().substring(0, 10)}')),
        );
      }
    }
  }

  void _showAccountDialog(BuildContext context, {MizanAccount? existing}) {
    final codeCtrl = TextEditingController(text: existing?.code ?? '12${store.accounts.length + 10}');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final enCtrl = TextEditingController(text: existing?.nameI18n['en'] ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final limitCtrl = TextEditingController(text: (existing?.creditLimit ?? 0).toString());
    AccountType type = existing?.type ?? AccountType.customer;
    String wh = (existing != null && store.warehouses.contains(existing.defaultWarehouse))
        ? existing.defaultWarehouse
        : store.warehouses.first;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(existing == null ? 'إضافة حساب / طرف جديد' : 'تحرير بيانات العميل / الحساب'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'رقم الحساب')),
                const SizedBox(height: 8),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'الاسم')),
                const SizedBox(height: 8),
                TextField(controller: enCtrl, decoration: const InputDecoration(labelText: 'English Name (اختياري)')),
                const SizedBox(height: 8),
                TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
                const SizedBox(height: 8),
                DropdownButtonFormField<AccountType>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'تصنيف الحساب'),
                  isExpanded: true,
                  items: AccountType.values.map((e) => DropdownMenuItem(value: e, child: Text(MizanL10n.accountTypeLabel(store.languageCode, e.name)))).toList(),
                  onChanged: (v) => setSt(() => type = v ?? AccountType.customer),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: wh,
                  decoration: const InputDecoration(labelText: 'المخزن الافتراضي المرتبط'),
                  items: store.warehouses.map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
                  onChanged: (v) => setSt(() => wh = v ?? store.warehouses.first),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: limitCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'سقف المديونية (0 = بدون سقف)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(store.t('cancel'))),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final i18n = Map<String, String>.from(existing?.nameI18n ?? {});
                if (enCtrl.text.trim().isNotEmpty) i18n['en'] = enCtrl.text.trim();
                final acc = MizanAccount(
                  id: existing?.id ?? MizanUuidV7.next(),
                  code: codeCtrl.text.trim(),
                  name: nameCtrl.text.trim(),
                  nameI18n: i18n,
                  type: type,
                  currency: existing?.currency ?? store.bookCurrency,
                  phone: phoneCtrl.text.trim(),
                  creditLimit: double.tryParse(limitCtrl.text) ?? 0,
                  defaultWarehouse: wh,
                  balance: existing?.balance ?? 0.0,
                );
                if (existing == null) {
                  await store.addAccount(acc);
                } else {
                  await store.updateAccount(acc);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(store.t('save')),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddAssetDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final costCtrl = TextEditingController(text: '1000');
    final monthsCtrl = TextEditingController(text: '36');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسجيل أصل ثابت'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الأصل (مثال: سيارة توزيع)')),
            const SizedBox(height: 8),
            TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'تكلفة الشراء')),
            const SizedBox(height: 8),
            TextField(controller: monthsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العمر الإنتاجي (بالأشهر)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(store.t('cancel'))),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await store.addFixedAsset(FixedAsset(
                id: MizanUuidV7.next(),
                name: nameCtrl.text.trim(),
                accountId: 'acc-fa',
                acquisitionCost: double.tryParse(costCtrl.text) ?? 0,
                usefulLifeMonths: int.tryParse(monthsCtrl.text) ?? 36,
                acquisitionDate: DateTime.now(),
              ));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(store.t('save')),
          ),
        ],
      ),
    );
  }

  void _showAddBudgetDialog(BuildContext context) {
    final amtCtrl = TextEditingController(text: '5000');
    final periodCtrl = TextEditingController(text: '2026-Q4');
    String accId = store.accounts.isNotEmpty ? store.accounts.first.id : 'acc-exp';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('إضافة موازنة تقديرية'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: accId,
                items: store.accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                onChanged: (v) => setSt(() => accId = v ?? accId),
              ),
              const SizedBox(height: 8),
              TextField(controller: periodCtrl, decoration: const InputDecoration(labelText: 'الفترة')),
              const SizedBox(height: 8),
              TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ المخطط')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(store.t('cancel'))),
            FilledButton(
              onPressed: () async {
                final acc = store.accounts.firstWhere((a) => a.id == accId);
                await store.addBudget(BudgetLine(
                  id: MizanUuidV7.next(),
                  accountId: acc.id,
                  accountName: acc.name,
                  periodLabel: periodCtrl.text.trim(),
                  plannedAmount: double.tryParse(amtCtrl.text) ?? 0,
                ));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(store.t('save')),
            ),
          ],
        ),
      ),
    );
  }
}
