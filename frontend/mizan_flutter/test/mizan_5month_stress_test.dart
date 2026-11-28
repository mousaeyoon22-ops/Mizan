import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_app/db/mizan_database.dart';
import 'package:mizan_app/engine/ifrs_engine.dart';
import 'package:mizan_app/models/mizan_models.dart';

void main() {
  test('5-Month (150-Day) Heavy Endurance Stress Test: 3,000 compound journals & SHA-256 chain', () {
    final accounts = <MizanAccount>[
      MizanAccount(id: 'acc-cash', code: '1101', name: 'Main Cashbox', type: AccountType.cashbox),
      MizanAccount(id: 'acc-vat', code: '2201', name: 'VAT Payable', type: AccountType.liability),
      MizanAccount(id: 'acc-rev', code: '4101', name: 'Sales Revenue', type: AccountType.revenue),
    ];
    for (int i = 1; i <= 50; i++) {
      accounts.add(
        MizanAccount(id: 'cust-$i', code: '12${i.toString().padLeft(2, '0')}', name: 'Customer $i', type: AccountType.customer),
      );
    }

    final journals = <JournalHeader>[];
    final start = DateTime(2026, 7, 1, 8, 0);
    String prevHash = 'GENESIS_MIZAN_STRESS_5M';
    final sw = Stopwatch()..start();

    int jIdx = 0;
    for (int day = 0; day < 150; day++) {
      final dt = start.add(Duration(days: day));
      for (int op = 0; op < 20; op++) {
        jIdx++;
        final custId = 'cust-${(day * 7 + op) % 50 + 1}';
        final subtotal = 100.0 + ((day + op) % 15) * 25.0;
        final vat = subtotal * 0.05;
        final total = subtotal + vat;
        final paid = total * 0.6;
        final unpaid = total - paid;
        final jid = 'jv-$jIdx';
        final ref = 'JV-$jIdx';
        prevHash = MizanSha256.digestHex('$prevHash|$jid|$ref|$total');

        journals.add(
          JournalHeader(
            id: jid,
            refNo: ref,
            entryDate: dt.add(Duration(minutes: op * 15)),
            branchName: 'Branch ${(op % 5) + 1}',
            description: 'Stress Op $jIdx',
            category: 'SALE',
            sha256Hash: prevHash,
            lines: [
              JournalLine(id: 'l-$jIdx-1', headerId: jid, accountId: 'acc-cash', accountName: 'Main Cashbox', debit: paid, credit: 0),
              JournalLine(id: 'l-$jIdx-2', headerId: jid, accountId: custId, accountName: custId, debit: unpaid, credit: 0),
              JournalLine(id: 'l-$jIdx-3', headerId: jid, accountId: 'acc-rev', accountName: 'Sales Revenue', debit: 0, credit: subtotal),
              JournalLine(id: 'l-$jIdx-4', headerId: jid, accountId: 'acc-vat', accountName: 'VAT Payable', debit: 0, credit: vat),
            ],
          ),
        );
      }
    }

    final snap = IfrsEngine.compute(
      accounts: accounts,
      journals: journals,
      asOfDate: DateTime(2026, 12, 31),
    );
    sw.stop();

    expect(journals.length, equals(3000));
    expect(snap.verifiedEntryCount, equals(3000));
    expect(snap.isBalanced, isTrue);
    expect(snap.trialVariance.abs(), lessThan(0.01));
    expect(snap.latestChainHash.length, equals(64));
    expect(sw.elapsedMilliseconds, lessThan(15000));
  });
}
