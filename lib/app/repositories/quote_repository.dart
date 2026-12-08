import 'package:get/get.dart';

import '../models/booking_adjustment_model.dart';
import '../models/quote_model.dart';
import '../providers/laravel_provider.dart';

class QuoteRepository {
  late LaravelApiClient _api;

  QuoteRepository() {
    _api = Get.find<LaravelApiClient>();
  }

  Future<QuoteRequest> create(Map<String, dynamic> body) => _api.createQuote(body);

  Future<List<QuoteRequest>> all() => _api.getQuotes();

  Future<int> newCount() => _api.getQuotesNewCount();

  Future<QuoteRequest> get(String id) => _api.getQuote(id);

  Future<String> accept(String id) => _api.acceptQuote(id);

  Future<QuoteRequest> decline(String id) => _api.declineQuote(id);

  Future<List<BookingAdjustment>> adjustments(String bookingId) => _api.getBookingAdjustments(bookingId);

  Future<BookingAdjustment> approveAdjustment(String id) => _api.approveAdjustment(id);

  Future<BookingAdjustment> declineAdjustment(String id) => _api.declineAdjustment(id);
}
