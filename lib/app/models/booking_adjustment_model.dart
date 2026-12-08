import 'parents/model.dart';

class AdjustmentLine {
  String type; // add | reduce
  String description;
  double amount;

  AdjustmentLine.fromJson(Map<String, dynamic> json)
      : type = (json['type'] ?? 'add').toString(),
        description = (json['description'] ?? '').toString(),
        amount = double.tryParse((json['amount'] ?? 0).toString()) ?? 0;
}

/// A change of the bill proposed by the provider; the customer approves or declines it.
class BookingAdjustment extends Model {
  String? bookingId;
  String? status; // pending | approved | declined | cancelled
  List<AdjustmentLine> lines = [];
  double delta = 0;
  double totalBefore = 0;
  double totalAfter = 0;

  BookingAdjustment();

  BookingAdjustment.fromJson(Map<String, dynamic> json) {
    super.fromJson(json);
    bookingId = stringFromJson(json, 'booking_id');
    status = stringFromJson(json, 'status');
    delta = doubleFromJson(json, 'delta');
    totalBefore = doubleFromJson(json, 'total_before');
    totalAfter = doubleFromJson(json, 'total_after');
    lines = listFromJson(json, 'lines', (v) => AdjustmentLine.fromJson(v));
  }

  @override
  Map<String, dynamic> toJson() => {'id': id, 'status': status};
}
