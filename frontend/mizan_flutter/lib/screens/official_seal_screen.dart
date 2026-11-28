import 'package:flutter/material.dart';
import '../models/seal_config.dart';
import '../state/mizan_store.dart';
import '../theme/mizan_theme.dart';
import '../widgets/mizan_widgets.dart';

class OfficialSealScreen extends StatefulWidget {
  final MizanStore store;
  const OfficialSealScreen({super.key, required this.store});

  @override
  State<OfficialSealScreen> createState() => _OfficialSealScreenState();
}

class _OfficialSealScreenState extends State<OfficialSealScreen> {
  late bool _enabled;
  late TextEditingController _titleCtrl;
  late TextEditingController _issuerCtrl;
  late TextEditingController _licenseCtrl;
  late TextEditingController _taxCtrl;
  late TextEditingController _approverCtrl;
  late TextEditingController _customLineCtrl;
  bool _thermalMonoPreview = false;

  @override
  void initState() {
    super.initState();
    final c = widget.store.sealConfig;
    _enabled = c.enabled;
    _titleCtrl = TextEditingController(text: c.sealTitle);
    _issuerCtrl = TextEditingController(text: c.issuerName);
    _licenseCtrl = TextEditingController(text: c.licenseNo);
    _taxCtrl = TextEditingController(text: c.taxId);
    _approverCtrl = TextEditingController(text: c.approverName);
    _customLineCtrl = TextEditingController(text: c.customLine);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _issuerCtrl.dispose();
    _licenseCtrl.dispose();
    _taxCtrl.dispose();
    _approverCtrl.dispose();
    _customLineCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    final snap = s.auditSnapshot();
    final hashShort = snap.latestChainHash.substring(0, 14).toUpperCase();

    return Scaffold(
      appBar: AppBar(title: Text(s.t('official_seal'))),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('معاينة حية للختم المعتمد', style: TextStyle(fontWeight: FontWeight.w800)),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: false, label: Text('PDF ملون')),
                          ButtonSegment(value: true, label: Text('حراري 80مم')),
                        ],
                        selected: {_thermalMonoPreview},
                        onSelectionChanged: (v) => setState(() => _thermalMonoPreview = v.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildSealPreview(hashShort),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('تفعيل طباعة الختم الرسمي على الفواتير والتقارير'),
                    value: _enabled,
                    onChanged: (v) => setState(() => _enabled = v),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'عنوان الختم الرسمي'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _issuerCtrl,
                    decoration: const InputDecoration(labelText: 'اسم الجهة / الشركة المعتمدة'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _licenseCtrl,
                          decoration: const InputDecoration(labelText: 'رقم السجل / الترخيص'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _taxCtrl,
                          decoration: const InputDecoration(labelText: 'الرقم الضريبي'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _approverCtrl,
                    decoration: const InputDecoration(labelText: 'اسم المعتمد / المراجع'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _customLineCtrl,
                    decoration: const InputDecoration(labelText: 'عبارة التوثيق داخل الختم'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () async {
                      await s.updateOfficialSeal(OfficialSealConfig(
                        enabled: _enabled,
                        sealTitle: _titleCtrl.text.trim(),
                        issuerName: _issuerCtrl.text.trim(),
                        licenseNo: _licenseCtrl.text.trim(),
                        taxId: _taxCtrl.text.trim(),
                        approverName: _approverCtrl.text.trim(),
                        customLine: _customLineCtrl.text.trim(),
                      ));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم حفظ بيانات الختم الرسمي وتوثيق تاريخ سريانها!')),
                        );
                      }
                    },
                    icon: const Icon(Icons.verified_outlined),
                    label: const Text('حفظ واعتماد بيانات الختم'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSealPreview(String hashShort) {
    final borderColor = _thermalMonoPreview ? Colors.black : MizanColors.primary;
    final accentColor = _thermalMonoPreview ? Colors.black : MizanColors.accent;
    final textColor = _thermalMonoPreview ? Colors.black : MizanColors.primaryDark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 2.2),
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: accentColor, width: 1.0),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ColorFiltered(
                colorFilter: _thermalMonoPreview
                    ? const ColorFilter.matrix([
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0, 0, 0, 1, 0,
                      ])
                    : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
                child: Image.asset(
                  'assets/images/mizan_logo.jpg',
                  width: 58,
                  height: 58,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _titleCtrl.text,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: textColor),
                  ),
                  Text(
                    _issuerCtrl.text,
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: textColor),
                  ),
                  Text(
                    'CR: ${_licenseCtrl.text} · TAX: ${_taxCtrl.text}',
                    style: const TextStyle(fontSize: 10, color: Colors.black87),
                  ),
                  Text(
                    'By: ${_approverCtrl.text} · SHA: $hashShort',
                    style: const TextStyle(fontSize: 9.5, fontFamily: 'monospace', color: Colors.black54),
                  ),
                  Text(
                    _customLineCtrl.text,
                    style: TextStyle(fontSize: 9.5, fontStyle: FontStyle.italic, color: textColor),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            MizanVisualQrBox(data: 'MIZAN-SEAL|$hashShort|${_licenseCtrl.text}', size: 58),
          ],
        ),
      ),
    );
  }
}
