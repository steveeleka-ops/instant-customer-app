import 'parents/model.dart';

/// A quote the customer asked a provider for.
class QuoteRequest extends Model {
  String? status; // pending | quoted | accepted | declined_by_provider | declined_by_customer | expired
  String? description;
  String? timing; // today | this_week | flexible
  double? price;
  String? providerNote;
  String? providerId;
  String? providerName;
  String? eServiceId;
  DateTime? quotedAt;
  DateTime? expiresAt;
  DateTime? createdAt;
  bool isNew = false;
  List<String> photos = [];

  QuoteRequest();

  QuoteRequest.fromJson(Map<String, dynamic> json) {
    super.fromJson(json);
    status = stringFromJson(json, 'status');
    description = stringFromJson(json, 'description');
    timing = stringFromJson(json, 'timing');
    price = json['price'] == null ? null : doubleFromJson(json, 'price');
    providerNote = json['provider_note'] == null ? null : stringFromJson(json, 'provider_note');
    eServiceId = json['e_service_id'] == null ? null : json['e_service_id'].toString();
    final prov = json['provider'];
    if (prov is Map) {
      providerId = prov['id']?.toString();
      providerName = prov['name']?.toString();
    }
    quotedAt = _date(json['quoted_at']);
    expiresAt = _date(json['expires_at']);
    createdAt = _date(json['created_at']);
    isNew = json['is_new'] == true;
    final ph = json['photos'];
    if (ph is List) {
      photos = ph.map((e) => e.toString()).toList();
    }
  }

  static DateTime? _date(dynamic v) {
    if (v == null) return null;
    try {
      return DateTime.parse(v.toString().replaceFirst(' ', 'T')).toLocal();
    } catch (_) {
      return null;
    }
  }

  String get timingLabel {
    switch (timing) {
      case 'today':
        return 'Today';
      case 'this_week':
        return 'This week';
      default:
        return 'Flexible';
    }
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Waiting for the provider';
      case 'quoted':
        return 'Quote received';
      case 'accepted':
        return 'Accepted';
      case 'declined_by_provider':
        return 'Declined by the provider';
      case 'declined_by_customer':
        return 'You declined';
      case 'expired':
        return 'Expired';
      default:
        return status ?? '';
    }
  }

  @override
  Map<String, dynamic> toJson() {
    return {'id': id, 'status': status, 'description': description};
  }
}
