/// BillSummary model for bill summary data
class BillSummary {
  final double totalAmount;
  final int totalBills;
  final int pendingBills;
  final int paidBills;
  final int overdueBills;
  final double pendingAmount;
  final double paidAmount;
  final double overdueAmount;

  BillSummary({
    required this.totalAmount,
    required this.totalBills,
    required this.pendingBills,
    required this.paidBills,
    required this.overdueBills,
    required this.pendingAmount,
    required this.paidAmount,
    required this.overdueAmount,
  });

  factory BillSummary.fromJson(Map<String, dynamic> json) {
    return BillSummary(
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      totalBills: json['totalBills'] ?? 0,
      pendingBills: json['pendingBills'] ?? 0,
      paidBills: json['paidBills'] ?? 0,
      overdueBills: json['overdueBills'] ?? 0,
      pendingAmount: (json['pendingAmount'] ?? 0).toDouble(),
      paidAmount: (json['paidAmount'] ?? 0).toDouble(),
      overdueAmount: (json['overdueAmount'] ?? 0).toDouble(),
    );
  }
}
