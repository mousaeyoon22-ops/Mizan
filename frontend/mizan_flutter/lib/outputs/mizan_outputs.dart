import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../db/mizan_database.dart';
import '../engine/ifrs_engine.dart';
import '../l10n/mizan_l10n.dart';
import '../models/mizan_models.dart';
import '../models/seal_config.dart';

class FileDryRunResult {
  final String fileName;
  final String format;
  final List<Map<String, String>> previewRows;
  final List<String> warnings;

  FileDryRunResult({
    required this.fileName,
    required this.format,
    required this.previewRows,
    required this.warnings,
  });
}

class CustomLangPackFile {
  final String code;
  final String nativeName;
  final bool isRtl;
  final Map<String, String> translations;

  CustomLangPackFile({
    required this.code,
    required this.nativeName,
    required this.isRtl,
    required this.translations,
  });
}

class MizanOutputs {
  static const String pdfMottoEn =
      'Every dealing has a record, every balance has proof — Mizan: Trust continuously built on source-clear decisions';

  static Future<pw.MemoryImage?> _loadLogoImage() async {
    try {
      final data = await rootBundle.load('assets/images/mizan_logo.jpg');
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  /// Direct one-tap WhatsApp message URL builder & launcher.
  static Uri buildWhatsAppUri(String phone, String message) {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final encoded = Uri.encodeComponent(message);
    return Uri.parse(cleaned.isNotEmpty ? 'https://wa.me/$cleaned?text=$encoded' : 'https://wa.me/?text=$encoded');
  }

  static Future<bool> sendDirectWhatsApp(String phone, String message) async {
    return launchUrl(buildWhatsAppUri(phone, message), mode: LaunchMode.externalApplication);
  }

  static Future<bool> sendDirectSms(String phone, String message) async {
    final uri = Uri(scheme: 'sms', path: phone.trim(), queryParameters: {'body': message});
    return launchUrl(uri);
  }

  static Future<bool> sendDirectEmail({
    String to = '',
    required String subject,
    required String body,
  }) async {
    final uri = Uri(scheme: 'mailto', path: to.trim(), queryParameters: {'subject': subject, 'body': body});
    return launchUrl(uri);
  }

  /// Renders the official editable thermal & digital verification seal block inside PDFs.
  static pw.Widget _buildPdfOfficialSeal({
    required OfficialSealConfig seal,
    required String verificationHash,
    required String bookCurrency,
    required String docRef,
    required pw.MemoryImage? logo,
    required bool thermal80mm,
  }) {
    final stampDate = DateTime.now().toIso8601String().substring(0, 16);
    final qrData = 'MIZAN|$docRef|${seal.licenseNo}|$verificationHash';
    return pw.Container(
      padding: pw.EdgeInsets.all(thermal80mm ? 5 : 8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(width: 1.5, color: PdfColors.black),
      ),
      child: pw.Container(
        padding: pw.EdgeInsets.all(thermal80mm ? 4 : 6),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(width: 0.6, color: PdfColors.grey700),
        ),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            if (logo != null) ...[
              pw.Image(logo, width: thermal80mm ? 26 : 42, height: thermal80mm ? 26 : 42),
              pw.SizedBox(width: 6),
            ],
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    seal.sealTitle,
                    style: pw.TextStyle(fontSize: thermal80mm ? 7.2 : 9.5, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    '${seal.issuerName} · CR: ${seal.licenseNo} · TAX: ${seal.taxId}',
                    style: pw.TextStyle(fontSize: thermal80mm ? 6.2 : 8),
                  ),
                  pw.Text(
                    'Approved By: ${seal.approverName} · $stampDate · Book: $bookCurrency',
                    style: pw.TextStyle(fontSize: thermal80mm ? 6.0 : 7.5),
                  ),
                  pw.Text(
                    'SHA-256: ${verificationHash.substring(0, 16).toUpperCase()} · ${seal.customLine}',
                    style: pw.TextStyle(fontSize: thermal80mm ? 5.8 : 7.2, fontStyle: pw.FontStyle.italic),
                  ),
                ],
              ),
            ),
            pw.SizedBox(width: 5),
            pw.BarcodeWidget(
              barcode: pw.Barcode.qrCode(),
              data: qrData,
              width: thermal80mm ? 28 : 42,
              height: thermal80mm ? 28 : 42,
            ),
          ],
        ),
      ),
    );
  }

  /// Generates an A4 or 80mm Thermal PDF for any MizanDocument with official logo & editable seal.
  static Future<Uint8List> buildDocumentPdf({
    required MizanDocument doc,
    required String entityName,
    required String bookCurrency,
    OfficialSealConfig seal = const OfficialSealConfig(),
    bool thermal80mm = false,
  }) async {
    final logo = await _loadLogoImage();
    final pdf = pw.Document();
    final pageFormat = thermal80mm
        ? const PdfPageFormat(
            80 * PdfPageFormat.mm,
            220 * PdfPageFormat.mm,
            marginAll: 4 * PdfPageFormat.mm,
          )
        : PdfPageFormat.a4;

    final docHash = MizanSha256.digestHex('${doc.id}|${doc.docNo}|${doc.totalAmount}|${doc.currency}');

    pdf.addPage(
      pw.Page(
        pageFormat: pageFormat,
        build: (ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Row(
                    children: [
                      if (logo != null) ...[
                        pw.Image(logo, width: thermal80mm ? 24 : 36, height: thermal80mm ? 24 : 36),
                        pw.SizedBox(width: 6),
                      ],
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'MIZAN v3.5',
                            style: pw.TextStyle(
                              fontSize: thermal80mm ? 11 : 16,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(entityName, style: pw.TextStyle(fontSize: thermal80mm ? 8.5 : 11)),
                        ],
                      ),
                    ],
                  ),
                  pw.Text(
                    doc.docNo,
                    style: pw.TextStyle(
                      fontSize: thermal80mm ? 9 : 13,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              pw.Divider(),
              pw.Text(
                'Type: ${doc.docType.name} | Cycle: ${doc.sectorCycle.name}',
                style: pw.TextStyle(fontSize: thermal80mm ? 7.8 : 10),
              ),
              pw.Text(
                'Date: ${doc.docDate.toIso8601String().substring(0, 10)} | Branch: ${doc.branchName}',
                style: pw.TextStyle(fontSize: thermal80mm ? 7.8 : 10),
              ),
              pw.Text(
                'Party: ${doc.partyName.isEmpty ? "Walk-in Cash Customer" : doc.partyName} | Currency: ${doc.currency} (FX ${doc.fxRate})',
                style: pw.TextStyle(fontSize: thermal80mm ? 7.8 : 10),
              ),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontSize: thermal80mm ? 7.2 : 9.5, fontWeight: pw.FontWeight.bold),
                cellStyle: pw.TextStyle(fontSize: thermal80mm ? 7.2 : 9),
                headers: ['Item / MGID', 'Unit', 'Qty', 'Price', 'Total'],
                data: doc.lines
                    .map((l) => [
                          '${l.itemName} (${l.mgid})',
                          l.unitName,
                          l.qty.toStringAsFixed(2),
                          l.unitPrice.toStringAsFixed(2),
                          l.lineTotal.toStringAsFixed(2),
                        ])
                    .toList(),
              ),
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal:', style: pw.TextStyle(fontSize: thermal80mm ? 8.2 : 10)),
                  pw.Text('${doc.subtotal.toStringAsFixed(2)} ${doc.currency}',
                      style: pw.TextStyle(fontSize: thermal80mm ? 8.2 : 10)),
                ],
              ),
              if (doc.taxPercent > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Tax (${doc.taxPercent}%):', style: pw.TextStyle(fontSize: thermal80mm ? 8.2 : 10)),
                    pw.Text(
                      '${(doc.subtotal * doc.taxPercent / 100).toStringAsFixed(2)} ${doc.currency}',
                      style: pw.TextStyle(fontSize: thermal80mm ? 8.2 : 10),
                    ),
                  ],
                ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL:', style: pw.TextStyle(fontSize: thermal80mm ? 9.5 : 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text(
                    '${doc.totalAmount.toStringAsFixed(2)} ${doc.currency}',
                    style: pw.TextStyle(fontSize: thermal80mm ? 9.5 : 12, fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Paid:', style: pw.TextStyle(fontSize: thermal80mm ? 8.2 : 10)),
                  pw.Text('${doc.paidAmount.toStringAsFixed(2)} ${doc.currency}',
                      style: pw.TextStyle(fontSize: thermal80mm ? 8.2 : 10)),
                ],
              ),
              if (seal.enabled) ...[
                pw.SizedBox(height: 12),
                _buildPdfOfficialSeal(
                  seal: seal,
                  verificationHash: docHash,
                  bookCurrency: bookCurrency,
                  docRef: doc.docNo,
                  logo: logo,
                  thermal80mm: thermal80mm,
                ),
              ],
            ],
          );
        },
      ),
    );
    return pdf.save();
  }

  static Future<void> sharePdfToWhatsApp({
    required Uint8List bytes,
    required String fileName,
    required String caption,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await Share.shareXFiles([XFile(file.path)], text: caption);
  }


  /// Direct LAN/Wi-Fi ESC/POS thermal receipt print via TCP Port 9100 (zero native plugins).
  static Future<String?> printRawLan9100({
    required String printerIp,
    int port = 9100,
    required MizanDocument doc,
    required String entityName,
    required OfficialSealConfig seal,
  }) async {
    try {
      final socket = await Socket.connect(printerIp.trim(), port, timeout: const Duration(seconds: 4));
      final buf = StringBuffer()
        ..writeln('==============================')
        ..writeln('MIZAN v3.5 - $entityName')
        ..writeln('Doc: ${doc.docNo} | ${doc.docDate.toIso8601String().substring(0, 10)}')
        ..writeln('Party: ${doc.partyName.isEmpty ? "Cash Customer" : doc.partyName}')
        ..writeln('------------------------------');
      for (final l in doc.lines) {
        buf.writeln('${l.itemName} x${l.qty} (${l.unitName}) = ${l.lineTotal.toStringAsFixed(2)}');
      }
      buf
        ..writeln('------------------------------')
        ..writeln('TOTAL: ${doc.totalAmount.toStringAsFixed(2)} ${doc.currency}')
        ..writeln('PAID:  ${doc.paidAmount.toStringAsFixed(2)} ${doc.currency}')
        ..writeln('==============================');
      if (seal.enabled) {
        buf
          ..writeln(seal.sealTitle)
          ..writeln('${seal.issuerName} | CR: ${seal.licenseNo}')
          ..writeln(seal.customLine);
      }
      buf.writeln('\n\n\n');
      socket.add(utf8.encode(buf.toString()));
      await socket.flush();
      await socket.close();
      return null;
    } catch (e) {
      return 'تعذر الاتصال بالطابعة الشبكية ($printerIp:$port): $e';
    }
  }

  static Future<void> printPdfDocument({
    required Uint8List bytes,
    required String jobName,
  }) async {
    await Printing.layoutPdf(name: jobName, onLayout: (_) async => bytes);
  }

  static Future<Uint8List> buildIfrsReportPdf({
    required FinancialAuditSnapshot snap,
    required String entityName,
    required String bookCurrency,
    OfficialSealConfig seal = const OfficialSealConfig(),
  }) async {
    final logo = await _loadLogoImage();
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => [
          pw.Row(
            children: [
              if (logo != null) ...[
                pw.Image(logo, width: 38, height: 38),
                pw.SizedBox(width: 10),
              ],
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('MIZAN v3.5 — IFRS / IAS AUDIT REPORT',
                      style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
                  pw.Text(pdfMottoEn, style: pw.TextStyle(fontSize: 8.5, fontStyle: pw.FontStyle.italic)),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Text('$entityName | As Of: ${snap.asOfDate.toIso8601String().substring(0, 10)} | Book: $bookCurrency'),
          pw.Text('SHA-256 Chain Head: ${snap.latestChainHash}'),
          pw.Text('Ledger Trust Score: ${snap.trustScore.toStringAsFixed(1)} / 100 | Balanced: ${snap.isBalanced}'),
          pw.Divider(),
          pw.SizedBox(height: 8),
          pw.Text('Trial Balance', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Account ID', 'Account', 'Debit', 'Credit', 'Net'],
            data: snap.trialBalance
                .map((r) => [
                      r.accountId,
                      r.accountName,
                      r.debit.toStringAsFixed(2),
                      r.credit.toStringAsFixed(2),
                      r.net.toStringAsFixed(2),
                    ])
                .toList(),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'IAS 1 Income Statement — Revenue: ${snap.totalRevenue.toStringAsFixed(2)} | Expense: ${snap.totalExpense.toStringAsFixed(2)} | Net Profit: ${snap.netProfit.toStringAsFixed(2)}',
          ),
          pw.Text(
            'Balance Sheet — Assets: ${snap.totalAssets.toStringAsFixed(2)} | Liabilities: ${snap.totalLiabilities.toStringAsFixed(2)} | Equity: ${snap.totalEquity.toStringAsFixed(2)}',
          ),
          if (seal.enabled) ...[
            pw.SizedBox(height: 16),
            _buildPdfOfficialSeal(
              seal: seal,
              verificationHash: snap.latestChainHash,
              bookCurrency: bookCurrency,
              docRef: 'IFRS-${snap.asOfDate.toIso8601String().substring(0, 10)}',
              logo: logo,
              thermal80mm: false,
            ),
          ],
        ],
      ),
    );
    return pdf.save();
  }

  static Future<void> exportItemsCsv(List<MizanItem> items) async {
    final buf = StringBuffer('\uFEFFSKU,MGID,Name,BaseUnit,Warehouse,CostPrice,SalePrice,StockQty,Barcode\n');
    if (items.isEmpty) {
      buf.writeln('"SKU-001","","Sample Item","Piece","المخزن الرئيسي",1.00,1.50,100,"629100000001"');
    } else {
      for (final it in items) {
        buf.writeln(
          '"${it.sku}","${it.mgid}","${it.name.replaceAll('"', '""')}","${it.baseUnit}","${it.warehouse}",${it.costPrice},${it.salePrice},${it.stockQty},"${it.barcode}"',
        );
      }
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/mizan_items_template.csv');
    await file.writeAsString(buf.toString(), encoding: utf8);
    await Share.shareXFiles([XFile(file.path)], text: 'Mizan v3.5 Items Excel/CSV Export & Template');
  }

  static Future<void> exportCustomersCsv(List<MizanAccount> accounts) async {
    final buf = StringBuffer('\uFEFFCode,Name,Phone,Type,CreditLimit,Balance,DefaultWarehouse\n');
    final parties = accounts
        .where((a) => a.type == AccountType.customer || a.type == AccountType.supplier)
        .toList();
    if (parties.isEmpty) {
      buf.writeln('"1201","عميل تجريبي","+967770000000","customer",5000,0,"المخزن الرئيسي"');
    } else {
      for (final a in parties) {
        buf.writeln(
          '"${a.code}","${a.name.replaceAll('"', '""')}","${a.phone}","${a.type.name}",${a.creditLimit},${a.balance},"${a.defaultWarehouse}"',
        );
      }
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/mizan_customers_export.csv');
    await file.writeAsString(buf.toString(), encoding: utf8);
    await Share.shareXFiles([XFile(file.path)], text: 'Mizan v3.5 Customers Excel/CSV Export');
  }

  static List<Map<String, String>> parseVcardContacts(String content) {
    final List<Map<String, String>> rows = [];
    final cards = content.split(RegExp(r'BEGIN:VCARD', caseSensitive: false));
    for (final card in cards) {
      if (card.trim().isEmpty) continue;
      final fnMatch = RegExp(r'^FN[^:]*:(.*)$', multiLine: true, caseSensitive: false).firstMatch(card);
      final telMatch = RegExp(r'^TEL[^:]*:(.*)$', multiLine: true, caseSensitive: false).firstMatch(card);
      final name = fnMatch?.group(1)?.trim() ?? '';
      final phone = telMatch?.group(1)?.trim() ?? '';
      if (name.isEmpty && phone.isEmpty) continue;
      rows.add({'Name': name.isEmpty ? phone : name, 'Phone': phone, 'Type': 'customer', 'CreditLimit': '0'});
    }
    return rows;
  }

  static FileDryRunResult parseStructuredContent({required String fileName, required String content}) {
    final lower = fileName.toLowerCase();
    final List<String> warnings = [];

    if (lower.endsWith('.vcf') || content.toUpperCase().contains('BEGIN:VCARD')) {
      final contacts = parseVcardContacts(content);
      if (contacts.isEmpty) warnings.add('لم يتم العثور على جهات اتصال صالحة داخل ملف vCard.');
      return FileDryRunResult(fileName: fileName, format: 'VCF (Contacts)', previewRows: contacts, warnings: warnings);
    }

    if (lower.endsWith('.json') || content.trimLeft().startsWith('[') || content.trimLeft().startsWith('{')) {
      try {
        final decoded = jsonDecode(content);
        final List rawList = decoded is List
            ? decoded
            : (decoded is Map && decoded['items'] is List)
                ? decoded['items'] as List
                : (decoded is Map && decoded['customers'] is List)
                    ? decoded['customers'] as List
                    : [decoded];
        final rows = rawList
            .whereType<Map>()
            .map((m) => m.map((k, v) => MapEntry(k.toString(), v?.toString() ?? '')))
            .toList();
        return FileDryRunResult(fileName: fileName, format: 'JSON', previewRows: rows, warnings: warnings);
      } catch (e) {
        return FileDryRunResult(fileName: fileName, format: 'JSON', previewRows: [], warnings: ['تعذر قراءة JSON: $e']);
      }
    }

    final lines = const LineSplitter()
        .convert(content.replaceFirst('\uFEFF', ''))
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.length < 2) {
      return FileDryRunResult(fileName: fileName, format: 'CSV/TXT', previewRows: [], warnings: ['لا توجد صفوف بيانات بعد العناوين.']);
    }

    final sep = lines.first.contains('\t') ? '\t' : (lines.first.contains(';') && !lines.first.contains(',')) ? ';' : ',';
    final headers = lines.first.split(sep).map((h) => h.replaceAll('"', '').trim()).toList();
    final List<Map<String, String>> preview = [];
    for (int i = 1; i < lines.length; i++) {
      final cols = lines[i].split(sep).map((c) => c.replaceAll('"', '').trim()).toList();
      if (cols.isEmpty || cols.every((c) => c.isEmpty)) continue;
      final Map<String, String> row = {};
      for (int c = 0; c < headers.length && c < cols.length; c++) {
        row[headers[c]] = cols[c];
      }
      preview.add(row);
    }
    return FileDryRunResult(fileName: fileName, format: sep == '\t' ? 'TSV' : 'CSV/TXT', previewRows: preview, warnings: warnings);
  }

  static Future<FileDryRunResult?> pickMultiFormatFileForDryRun({bool includeContactsVcf = false}) async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: includeContactsVcf ? ['vcf', 'csv', 'tsv', 'json', 'txt'] : ['csv', 'tsv', 'json', 'txt'],
    );
    if (picked == null || picked.files.isEmpty) return null;
    final path = picked.files.single.path;
    if (path == null) return null;
    final content = await File(path).readAsString();
    return parseStructuredContent(fileName: picked.files.single.name, content: content);
  }

  static Future<void> exportLanguageTemplateJson({
    String sampleCode = 'zh',
    String sampleName = '中文 (简体)',
    String direction = 'ltr',
  }) async {
    final jsonText = MizanL10n.buildLanguagePackTemplateJson(
      sampleCode: sampleCode,
      sampleName: sampleName,
      direction: direction,
    );
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/mizan_lang_pack_$sampleCode.json');
    await file.writeAsString(jsonText, encoding: utf8);
    await Share.shareXFiles([XFile(file.path)], text: 'Mizan v3.5 Custom Language Pack Template (.json)');
  }

  static Future<CustomLangPackFile?> pickCustomLanguagePackJson() async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (picked == null || picked.files.isEmpty) return null;
    final path = picked.files.single.path;
    if (path == null) return null;
    final content = await File(path).readAsString();
    final decoded = jsonDecode(content) as Map<String, dynamic>;
    final rawTr = Map<String, dynamic>.from(decoded['translations'] as Map? ?? {});
    return CustomLangPackFile(
      code: (decoded['code']?.toString() ?? 'custom').trim().toLowerCase(),
      nativeName: decoded['nativeName']?.toString() ?? 'Custom Language',
      isRtl: (decoded['direction']?.toString().toLowerCase() ?? 'ltr') == 'rtl',
      translations: rawTr.map((k, v) => MapEntry(k, v.toString())),
    );
  }
}
