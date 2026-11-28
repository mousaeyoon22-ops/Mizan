import 'package:flutter/material.dart';
import '../db/mizan_database.dart';
import '../models/mizan_models.dart';
import '../state/mizan_store.dart';
import '../theme/mizan_theme.dart';
import '../widgets/mizan_guidance.dart';
import '../widgets/mizan_widgets.dart';

class StructureScreen extends StatelessWidget {
  final MizanStore store;
  const StructureScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(store.t('structure_hub')),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'الصناديق والبنوك'),
              Tab(text: 'المخازن والفروع'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCashboxesTab(context),
            _buildWarehousesTab(context),
          ],
        ),
      ),
    );
  }

  Widget _buildCashboxesTab(BuildContext context) {
    final boxes = store.cashboxesAndBanks;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        FilledButton.icon(
          onPressed: () => _openAddOrEditCashboxDialog(context),
          icon: const Icon(Icons.add_card_rounded),
          label: const Text('إضافة صندوق أو حساب بنكي جديد'),
        ),
        const SizedBox(height: 12),
        ...boxes.map((b) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: MizanColors.primarySoft,
                  child: Icon(
                    b.type == AccountType.bank ? Icons.account_balance : Icons.point_of_sale,
                    color: MizanColors.primary,
                    size: 20,
                  ),
                ),
                title: Text('${b.name} (${b.code})', style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('العملة: ${b.currency} · المخزن المرتبط: ${b.defaultWarehouse} · الرصيد: ${b.balance.toStringAsFixed(2)}'),
                trailing: IconButton(
                  tooltip: 'إعادة تسمية وهيكلة',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _openAddOrEditCashboxDialog(context, existing: b),
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildWarehousesTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _openAddWarehouseDialog(context),
                icon: const Icon(Icons.add_home_work_outlined),
                label: const Text('إضافة مخزن جديد'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openAddBranchDialog(context),
                icon: const Icon(Icons.add_location_alt_outlined),
                label: const Text('إضافة فرع'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...store.warehouseRecords.map((w) {
          final whId = w['id'].toString();
          final whName = w['name'].toString();
          final whBranch = w['branch_name'].toString();
          final itemCount = store.items.where((i) => i.warehouse == whName).length;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: MizanColors.accentSoft,
                child: Icon(Icons.warehouse_outlined, color: MizanColors.accent, size: 20),
              ),
              title: Text(whName, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Wrap(
                spacing: 6,
                children: [
                  Text('الفرع: $whBranch'),
                  MizanBadge(text: '$itemCount صنف', color: MizanColors.primary),
                ],
              ),
              trailing: IconButton(
                tooltip: 'إعادة تسمية المخزن ونقل فرعه',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _openRenameWarehouseDialog(context, whId, whName, whBranch),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _openAddOrEditCashboxDialog(BuildContext context, {MizanAccount? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(
      text: existing?.code ?? '11${store.cashboxesAndBanks.length + 10}',
    );
    AccountType type = existing?.type ?? AccountType.cashbox;
    String curr = existing?.currency ?? store.bookCurrency;
    String wh = existing?.defaultWarehouse ?? store.warehouses.first;
    final currencies = store.availableCurrencies;
    if (!currencies.contains(curr)) currencies.add(curr);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(existing == null ? 'إضافة صندوق / بنك جديد' : 'إعادة تسمية وهيكلة الصندوق'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الصندوق أو البنك')),
                const SizedBox(height: 8),
                TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'الرقم المحاسبي')),
                const SizedBox(height: 8),
                DropdownButtonFormField<AccountType>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'النوع'),
                  items: const [
                    DropdownMenuItem(value: AccountType.cashbox, child: Text('صندوق نقدي (Cashbox)')),
                    DropdownMenuItem(value: AccountType.bank, child: Text('حساب بنكي / محفظة (Bank)')),
                  ],
                  onChanged: (v) => setSt(() => type = v ?? AccountType.cashbox),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: curr,
                  decoration: InputDecoration(labelText: store.t('currency')),
                  items: currencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setSt(() => curr = v ?? store.bookCurrency),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: store.warehouses.contains(wh) ? wh : store.warehouses.first,
                  decoration: const InputDecoration(labelText: 'المخزن الافتراضي المرتبط'),
                  items: store.warehouses.map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
                  onChanged: (v) => setSt(() => wh = v ?? store.warehouses.first),
                ),
              ],
            ),
          ),
          actions: [
          MizanGuidance.helpButton(context, 'structure'),
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(store.t('cancel'))),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final acc = MizanAccount(
                  id: existing?.id ?? MizanUuidV7.next(),
                  code: codeCtrl.text.trim(),
                  name: nameCtrl.text.trim(),
                  nameI18n: existing?.nameI18n ?? {},
                  type: type,
                  currency: curr,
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

  void _openAddWarehouseDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    String branch = store.currentBranch;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('إضافة مخزن جديد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم المخزن')),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: store.branches.contains(branch) ? branch : store.branches.first,
                decoration: InputDecoration(labelText: store.t('branch')),
                items: store.branches.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                onChanged: (v) => setSt(() => branch = v ?? store.currentBranch),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(store.t('cancel'))),
            FilledButton(
              onPressed: () async {
                await store.addWarehouse(nameCtrl.text, branchName: branch);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(store.t('save')),
            ),
          ],
        ),
      ),
    );
  }

  void _openRenameWarehouseDialog(
    BuildContext context,
    String whId,
    String oldName,
    String oldBranch,
  ) {
    final nameCtrl = TextEditingController(text: oldName);
    String branch = store.branches.contains(oldBranch) ? oldBranch : store.branches.first;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('إعادة تسمية وهيكلة المخزن'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'سيتم تحديث الاسم تلقائياً في جميع الأصناف والحسابات والمستندات المرتبطة بهذا المخزن.',
                style: TextStyle(fontSize: 12, color: MizanColors.muted),
              ),
              const SizedBox(height: 10),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'الاسم الجديد للمخزن')),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: branch,
                decoration: InputDecoration(labelText: store.t('branch')),
                items: store.branches.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                onChanged: (v) => setSt(() => branch = v ?? branch),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(store.t('cancel'))),
            FilledButton(
              onPressed: () async {
                await store.renameAndRestructureWarehouse(
                  warehouseId: whId,
                  oldName: oldName,
                  newName: nameCtrl.text,
                  newBranchName: branch,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(store.t('save')),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddBranchDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة فرع جديد'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'اسم الفرع')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(store.t('cancel'))),
          FilledButton(
            onPressed: () async {
              await store.addBranch(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(store.t('save')),
          ),
        ],
      ),
    );
  }
}
