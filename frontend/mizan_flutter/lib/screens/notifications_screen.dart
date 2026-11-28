import 'package:flutter/material.dart';
import '../outputs/mizan_outputs.dart';
import '../state/mizan_store.dart';
import '../theme/mizan_theme.dart';
import '../widgets/mizan_guidance.dart';
import '../widgets/mizan_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  final MizanStore store;
  const NotificationsScreen({super.key, required this.store});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late bool _enableObligations;
  late bool _enableInventory;
  late bool _enableExpiry;
  late String _frequency;
  late String _tone;
  late int _leadDays;

  @override
  void initState() {
    super.initState();
    final r = widget.store.notificationPrefs;
    _enableObligations = r['obligations'] == true;
    _enableInventory = r['inventory'] == true;
    _enableExpiry = r['expiry'] == true;
    _frequency = r['frequency']?.toString() ?? 'يومي';
    _tone = r['tone']?.toString() ?? 'نغمة مالية هادئة';
    _leadDays = (r['leadDays'] as int?) ?? 3;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final overCredit = s.accounts.where((a) => a.isOverCreditLimit).toList();
    final lowStock = s.items.where((i) => !i.isService && i.stockQty <= i.minStock * 1.5).toList();
    final expiringSoon = s.items.where((i) {
      if (i.expiryDate.isEmpty) return false;
      final dt = DateTime.tryParse(i.expiryDate);
      if (dt == null) return false;
      return dt.difference(DateTime.now()).inDays <= 60;
    }).toList();
    final pendingOrders = s.storefrontOrders.where((o) => o.status == 'PENDING_APPROVAL').toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الإشعارات والتنبيهات الاستباقية'),
          actions: [MizanGuidance.helpButton(context, 'notifications')],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'التنبيهات النشطة'),
              Tab(text: 'إعدادات المدة والنغمة'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                if (_enableObligations) ...[
                  const Text('تنبيهات الالتزامات والمستحقات وسقف المديونية', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  if (overCredit.isEmpty && pendingOrders.isEmpty)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.check_circle_outline, color: MizanColors.success),
                        title: Text('لا توجد ذمم متجاوزة لسقف المديونية أو طلبات معلقة حالياً.'),
                      ),
                    ),
                  ...overCredit.map((a) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.warning_amber_rounded, color: MizanColors.danger),
                          title: Text('${a.name} — تجاوز السقف (${a.balance.toStringAsFixed(2)} / ${a.creditLimit})',
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text('العملة: ${a.currency} · التنبيه: $_frequency'),
                          trailing: OutlinedButton(
                            onPressed: () {
                              final msg = '${s.entityName}: تذكير بالرصيد المستحق (${a.balance.toStringAsFixed(2)} ${a.currency}) — «${s.t('motto')}»';
                              MizanOutputs.sendDirectWhatsApp(a.phone, msg);
                            },
                            child: const Text('تذكير واتساب'),
                          ),
                        ),
                      )),
                  ...pendingOrders.map((o) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.storefront_outlined, color: MizanColors.info),
                          title: Text('طلب متجر معلق للاعتماد: ${o.buyerName}'),
                          subtitle: Text('${o.itemTitle} × ${o.qty}'),
                        ),
                      )),
                  const SizedBox(height: 14),
                ],
                if (_enableInventory) ...[
                  const Text('تنبيهات المخازن ومعدل الاقتراب من النفاد (Days-to-Stockout)', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  if (lowStock.isEmpty)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.inventory_2_outlined, color: MizanColors.success),
                        title: Text('جميع كميات المخازن في المستوى الآمن حالياً.'),
                      ),
                    ),
                  ...lowStock.map((it) {
                    final dailyBurn = s.estimatedDailyBurnRate(it.id);
                    final daysLeft = dailyBurn > 0 ? (it.stockQty / dailyBurn).ceil() : null;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.trending_down_rounded, color: MizanColors.accent),
                        title: Text(it.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          'المتبقي: ${it.stockQty.toStringAsFixed(1)} ${it.baseUnit} (الحد الأدنى: ${it.minStock})'
                          '${daysLeft != null ? " · متوقع النفاد خلال ~$daysLeft أيام" : ""}',
                        ),
                        trailing: MizanBadge(
                          text: it.stockQty <= it.minStock ? 'حرج' : 'قريب النفاد',
                          color: it.stockQty <= it.minStock ? MizanColors.danger : MizanColors.accent,
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 14),
                ],
                if (_enableExpiry && expiringSoon.isNotEmpty) ...[
                  const Text('تنبيهات قرب انتهاء الصلاحية (خلال 60 يوماً)', style: TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  ...expiringSoon.map((it) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.event_busy_outlined, color: MizanColors.danger),
                          title: Text(it.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text('تاريخ الصلاحية: ${it.expiryDate} · الدفعة: ${it.batchNo}'),
                        ),
                      )),
                ],
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('إشعارات الالتزامات والمستحقات وسقف المديونية'),
                        value: _enableObligations,
                        onChanged: (v) => setState(() => _enableObligations = v),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('إشعارات نفاد المخازن ومعدل السحب (Burn Rate)'),
                        value: _enableInventory,
                        onChanged: (v) => setState(() => _enableInventory = v),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('إشعارات قرب انتهاء الصلاحية للدفعات'),
                        value: _enableExpiry,
                        onChanged: (v) => setState(() => _enableExpiry = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<String>(
                          value: _frequency,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'مدة وتكرار الإشعارات الدورية'),
                          items: const ['فوري', 'يومي', 'أسبوعي', 'شهري']
                              .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                              .toList(),
                          onChanged: (v) => setState(() => _frequency = v ?? 'يومي'),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<int>(
                          value: _leadDays,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'التنبيه المسبق قبل الاستحقاق أو النفاد'),
                          items: const [1, 3, 7, 14, 30]
                              .map((d) => DropdownMenuItem(value: d, child: Text('قبل $d أيام')))
                              .toList(),
                          onChanged: (v) => setState(() => _leadDays = v ?? 3),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: _tone,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'نغمة الإشعارات'),
                          items: const ['نغمة مالية هادئة', 'تنبيه عاجل للمخزون والسقف', 'نغمة النظام الافتراضية', 'صامت (مرئي فقط)']
                              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                              .toList(),
                          onChanged: (v) => setState(() => _tone = v ?? 'نغمة مالية هادئة'),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: () async {
                            await s.saveNotificationPrefs({
                              'obligations': _enableObligations,
                              'inventory': _enableInventory,
                              'expiry': _enableExpiry,
                              'frequency': _frequency,
                              'leadDays': _leadDays,
                              'tone': _tone,
                            });
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('تم حفظ قواعد الإشعارات والمدة والنغمة في SQLite!')),
                              );
                            }
                          },
                          icon: const Icon(Icons.notifications_active_outlined),
                          label: const Text('حفظ إعدادات الإشعارات'),
                        ),
                      ],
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
