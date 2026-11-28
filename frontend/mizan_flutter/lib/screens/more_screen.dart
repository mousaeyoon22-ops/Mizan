import 'package:flutter/material.dart';
import '../l10n/mizan_l10n.dart';
import '../models/mizan_models.dart';
import '../outputs/mizan_outputs.dart';
import '../state/mizan_store.dart';
import '../theme/mizan_theme.dart';
import '../widgets/mizan_guidance.dart';
import 'notifications_screen.dart';
import 'official_seal_screen.dart';
import 'structure_screen.dart';

class MoreScreen extends StatelessWidget {
  final MizanStore store;
  const MoreScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(store.t('nav_more'))),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.storage_rounded, color: MizanColors.success),
              title: Text(store.t('sqlite_active'), style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('الجداول العلائقية الفعلية: ${store.activeSqliteTables} · الإصدار v3.5.0'),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_active_outlined, color: MizanColors.info),
              title: const Text('الإشعارات والتنبيهات الاستباقية', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('الالتزامات والمستحقات · نفاد المخزون · المدة والنغمة'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NotificationsScreen(store: store))),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_rounded, color: MizanColors.primary),
              title: const Text('دليل تهيئة النظام من البداية', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('الخطوات الصحيحة لإعداد المنشأة وتجنّب أخطاء الإدخال'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => MizanGuidance.showSetupWizardDialog(context),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.verified_outlined, color: MizanColors.accent),
              title: Text(store.t('official_seal'), style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${store.sealConfig.sealTitle} · قابل للتعديل عند الإطلاق الكبير'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OfficialSealScreen(store: store))),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_balance_outlined, color: MizanColors.primary),
              title: Text(store.t('structure_hub'), style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('الصناديق/البنوك: ${store.cashboxesAndBanks.length} · المخازن: ${store.warehouses.length} · إعادة التسمية والهيكلة'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StructureScreen(store: store))),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(store.t('language'), style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: MizanL10n.supported.map((lang) {
                      return ChoiceChip(
                        label: Text(lang.isCustom ? '${lang.nativeName} ★' : lang.nativeName),
                        selected: lang.code == store.languageCode,
                        onSelected: (_) => store.setLanguage(lang.code),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _handleLoadCustomLanguage(context),
                        icon: const Icon(Icons.translate_rounded, size: 18),
                        label: const Text('تحميل ملف لغة خارجي (.json)'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => MizanOutputs.exportLanguageTemplateJson(),
                        icon: const Icon(Icons.download_outlined, size: 18),
                        label: const Text('تصدير قالب لغة (.json)'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.public_rounded, color: MizanColors.info),
              title: Text('عملة النظام والدفاتر الحالية: ${store.bookCurrency}', style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('اضغط لتغيير عملة النظام لأي عملة في العالم (مثل CNY ¥، SAR، GBP، JPY، YER أو رمز حر)'),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _openGlobalCurrencyDialog(context),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: SwitchListTile(
              title: Text(store.t('dark_mode')),
              value: store.isDarkMode,
              onChanged: (_) => store.toggleDarkMode(),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('أوضاع الواجهة المتكيفة (5 Modes)', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: WorkspaceMode.values.map((m) {
                      return ChoiceChip(
                        label: Text(MizanL10n.workspaceModeLabel(store.languageCode, m.name)),
                        selected: store.mode == m,
                        onSelected: (_) => store.setMode(m),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: MizanColors.danger),
            onPressed: () => _openZeroStartDialog(context),
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(store.t('zero_start')),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => store.logout(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLoadCustomLanguage(BuildContext context) async {
    try {
      final pack = await MizanOutputs.pickCustomLanguagePackJson();
      if (pack == null || !context.mounted) return;
      await store.installAndActivateCustomLanguage(
        code: pack.code,
        nativeName: pack.nativeName,
        isRtl: pack.isRtl,
        translations: pack.translations,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم تحميل وتفعيل حزمة اللغة «${pack.nativeName}» (${pack.code}) بنجاح!')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تحميل ملف اللغة: $e')),
        );
      }
    }
  }

  void _openGlobalCurrencyDialog(BuildContext context) {
    String selected = store.bookCurrency;
    final customCodeCtrl = TextEditingController();
    final customNameCtrl = TextEditingController();
    final list = store.availableCurrencies;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('تغيير عملة النظام (أي عملة عالمية)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: list.contains(selected) ? selected : list.first,
                  decoration: const InputDecoration(labelText: 'اختر من العملات العالمية'),
                  items: list.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setSt(() => selected = v ?? selected),
                ),
                const SizedBox(height: 12),
                const Text('أو أدخل رمز أي عملة أخرى في العالم (مثال: CNY, RUB, MYR, BRL):', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 6),
                TextField(controller: customCodeCtrl, decoration: const InputDecoration(labelText: 'رمز العملة الحر (اختياري)')),
                const SizedBox(height: 8),
                TextField(controller: customNameCtrl, decoration: const InputDecoration(labelText: 'اسم العملة (اختياري)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(store.t('cancel'))),
            FilledButton(
              onPressed: () async {
                final code = customCodeCtrl.text.trim().isNotEmpty ? customCodeCtrl.text.trim() : selected;
                await store.setGlobalBookCurrency(newCurrencyCode: code, currencyName: customNameCtrl.text);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('تم تغيير عملة النظام والدفاتر إلى ${code.toUpperCase()} وحفظ تاريخ السريان.')),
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

  void _openZeroStartDialog(BuildContext context) {
    final entityCtrl = TextEditingController(text: store.entityName);
    final branchCtrl = TextEditingController(text: store.currentBranch);
    final currCtrl = TextEditingController(text: store.bookCurrency);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(store.t('zero_start')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('سيتم تصفير جميع القيود والمديونيات والأصناف التجريبية للبدء من 0.00 نظيف تماماً مع إبقاء الجداول العلائقية الـ 18 جاهزة.'),
            const SizedBox(height: 10),
            TextField(controller: entityCtrl, decoration: InputDecoration(labelText: store.t('entity'))),
            const SizedBox(height: 8),
            TextField(controller: branchCtrl, decoration: InputDecoration(labelText: store.t('branch'))),
            const SizedBox(height: 8),
            TextField(controller: currCtrl, decoration: InputDecoration(labelText: '${store.t('currency')} (USD / SAR / CNY / YER...)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(store.t('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: MizanColors.danger),
            onPressed: () async {
              await store.startFreshEntity(
                newEntityName: entityCtrl.text,
                newBranchName: branchCtrl.text,
                newBookCurrency: currCtrl.text.trim().isEmpty ? 'USD' : currCtrl.text.trim(),
              );
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تصفير المنشأة بالكامل إلى 0.00 بنجاح.')),
                );
              }
            },
            child: const Text('تأكيد التصفير 0.00'),
          ),
        ],
      ),
    );
  }
}
