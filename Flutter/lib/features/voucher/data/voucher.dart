class Voucher {
  final String id, code, category, status; // status: unused | used | expired
  final int discountPercent;
  final DateTime expiresAt;

  Voucher({
    required this.id,
    required this.code,
    required this.category,
    required this.status,
    required this.discountPercent,
    required this.expiresAt,
  });

  factory Voucher.fromJson(Map<String, dynamic> j) => Voucher(
        id: j['id'],
        code: j['code'],
        category: j['category'],
        status: j['status'],
        discountPercent: j['discountPercent'],
        expiresAt: DateTime.parse(j['expiresAt']).toLocal(),
      );
}