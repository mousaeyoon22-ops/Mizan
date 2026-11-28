import 'dart:convert';

class OfficialSealConfig {
  final bool enabled;
  final String sealTitle;
  final String issuerName;
  final String licenseNo;
  final String taxId;
  final String approverName;
  final String customLine;

  const OfficialSealConfig({
    this.enabled = true,
    this.sealTitle = 'MIZAN OFFICIAL VERIFIED SEAL',
    this.issuerName = 'Mizan Universal Platform',
    this.licenseNo = 'CR-PENDING-LAUNCH',
    this.taxId = 'TAX-PENDING',
    this.approverName = 'System Owner / Auditor',
    this.customLine = 'Every transaction recorded, every balance proven',
  });

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'sealTitle': sealTitle,
        'issuerName': issuerName,
        'licenseNo': licenseNo,
        'taxId': taxId,
        'approverName': approverName,
        'customLine': customLine,
      };

  factory OfficialSealConfig.fromJson(Map<String, dynamic> m) => OfficialSealConfig(
        enabled: m['enabled'] != false,
        sealTitle: m['sealTitle']?.toString() ?? 'MIZAN OFFICIAL VERIFIED SEAL',
        issuerName: m['issuerName']?.toString() ?? 'Mizan Universal Platform',
        licenseNo: m['licenseNo']?.toString() ?? 'CR-PENDING-LAUNCH',
        taxId: m['taxId']?.toString() ?? 'TAX-PENDING',
        approverName: m['approverName']?.toString() ?? 'System Owner / Auditor',
        customLine: m['customLine']?.toString() ?? 'Every transaction recorded, every balance proven',
      );

  String encode() => jsonEncode(toJson());

  static OfficialSealConfig decodeOrDefault(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const OfficialSealConfig();
    try {
      return OfficialSealConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const OfficialSealConfig();
    }
  }
}
