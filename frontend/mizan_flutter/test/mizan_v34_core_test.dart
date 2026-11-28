import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_app/db/mizan_database.dart';
import 'package:mizan_app/engine/ifrs_engine.dart';
import 'package:mizan_app/l10n/mizan_l10n.dart';
import 'package:mizan_app/models/mizan_models.dart';
import 'package:mizan_app/models/seal_config.dart';
import 'package:mizan_app/outputs/mizan_outputs.dart';

void main() {
  test('SHA-256 and MGID are deterministic', () {
    final h1 = MizanSha256.digestHex('mizan-v3.5');
    final h2 = MizanSha256.digestHex('mizan-v3.5');
    expect(h1, equals(h2));
    expect(h1.length, equals(64));
    expect(MizanSha256.generateMgid('WTR', 'Seha Water', 'Bottle').startsWith('MGID-WTR-'), isTrue);
  });

  test('IFRS Engine computes balanced trial balance and IAS 1 profit', () {
    final accounts = [
      MizanAccount(id: 'c1', code: '1101', name: 'Cash', type: AccountType.cashbox),
      MizanAccount(id: 'r1', code: '4101', name: 'Sales', type: AccountType.revenue),
    ];
    final journals = [
      JournalHeader(
        id: 'j1', refNo: 'JV-1', entryDate: DateTime(2026, 11, 28),
        branchName: 'Main', description: 'Sale', category: 'SALE', sha256Hash: 'abc',
        lines: [
          JournalLine(id: 'l1', headerId: 'j1', accountId: 'c1', accountName: 'Cash', debit: 500, credit: 0),
          JournalLine(id: 'l2', headerId: 'j1', accountId: 'r1', accountName: 'Sales', debit: 0, credit: 500),
        ],
      ),
    ];
    final snap = IfrsEngine.compute(accounts: accounts, journals: journals, asOfDate: DateTime(2026, 12, 1));
    expect(snap.isBalanced, isTrue);
    expect(snap.netProfit, equals(500.0));
  });

  test('Smart remittance parser extracts amount after keyword over reference number', () {
    final rem = IfrsEngine.parseRemittanceText('حوالة رقم 7788 بمبلغ 250 ريال سعودي من النور');
    expect(rem.amount, equals(250.0));
    expect(rem.currency, equals('SAR'));
  });

  test('vCard (.vcf) contacts and JSON items parsers work cleanly', () {
    const vcf = 'BEGIN:VCARD\nFN:شركة الأمل\nTEL:+967771112233\nEND:VCARD';
    final resVcf = MizanOutputs.parseStructuredContent(fileName: 'contacts.vcf', content: vcf);
    expect(resVcf.previewRows.length, equals(1));
    expect(resVcf.previewRows.first['Name'], equals('شركة الأمل'));

    const jsonItems = '[{"SKU":"A1","Name":"مياه 500مل","SalePrice":"2.5"}]';
    final resJson = MizanOutputs.parseStructuredContent(fileName: 'items.json', content: jsonItems);
    expect(resJson.previewRows.length, equals(1));
    expect(resJson.previewRows.first['SKU'], equals('A1'));
  });

  test('Approved Option 2 motto, OfficialSealConfig, WhatsApp URI & custom languages work', () {
    expect(MizanL10n.tr('ar', 'motto'), contains('لكل تعامل سجل، ولكل رصيد دليل'));
    expect(MizanL10n.tr('ar', 'charter'), contains('تُبنى'));
    expect(MizanL10n.accountTypeLabel('ar', 'customer'), equals('عميل'));
    expect(MizanL10n.tr('zh', 'motto').isNotEmpty, isTrue);

    const cfg = OfficialSealConfig(sealTitle: 'MIZAN LAUNCH SEAL', licenseNo: 'CR-2026-99');
    final decoded = OfficialSealConfig.decodeOrDefault(cfg.encode());
    expect(decoded.licenseNo, equals('CR-2026-99'));

    final wa = MizanOutputs.buildWhatsAppUri('+967 771-112-233', 'Hello Mizan');
    expect(wa.toString(), contains('wa.me/967771112233'));

    MizanL10n.registerCustomLanguage(
      code: 'es',
      nativeName: 'Español',
      isRtl: false,
      translations: {'motto': 'Cada operación registrada, cada saldo probado'},
    );
    expect(MizanL10n.tr('es', 'motto'), contains('registrada'));
  });
}
