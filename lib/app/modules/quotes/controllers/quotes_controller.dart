import 'package:get/get.dart';

import '../../../../common/ui.dart';
import '../../../models/option_model.dart';
import '../../../models/quote_model.dart';
import '../../../providers/laravel_provider.dart';
import '../../../repositories/quote_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';

class QuotesController extends GetxController {
  final _repo = QuoteRepository();
  final quotes = <QuoteRequest>[].obs;
  final loading = true.obs;
  final newCount = 0.obs;

  String _msg(Object e) => e.toString().replaceFirst('Exception: ', '');

  Future<void> refreshQuotes() async {
    try {
      loading.value = quotes.isEmpty;
      quotes.assignAll(await _repo.all());
      newCount.value = quotes.where((q) => q.isNew).length;
    } catch (e) {
      Get.showSnackbar(Ui.ErrorSnackBar(message: _msg(e)));
    } finally {
      loading.value = false;
    }
  }

  /// Quietly refreshes the number shown in the side menu.
  Future<void> refreshBadge() async {
    try {
      if (!Get.find<AuthService>().isAuth) {
        newCount.value = 0;
        return;
      }
      newCount.value = await _repo.newCount();
    } catch (_) {}
  }

  Future<QuoteRequest?> open(String id) async {
    try {
      final q = await _repo.get(id); // also marks it as seen
      refreshBadge();
      return q;
    } catch (e) {
      Get.showSnackbar(Ui.ErrorSnackBar(message: _msg(e)));
      return null;
    }
  }

  /// Sends a new quote request. Returns true on success.
  Future<bool> create(Map<String, dynamic> body) async {
    try {
      await _repo.create(body);
      Get.showSnackbar(Ui.SuccessSnackBar(message: "Your request was sent. You will be notified when the provider answers.".tr));
      return true;
    } catch (e) {
      Get.showSnackbar(Ui.ErrorSnackBar(message: _msg(e)));
      return false;
    }
  }

  /// Accepts the quote, then opens the normal booking screens with the service locked at the quoted price.
  Future<void> accept(QuoteRequest q) async {
    try {
      final serviceId = await _repo.accept(q.id ?? '');
      final service = await Get.find<LaravelApiClient>().getEService(serviceId);
      await Get.toNamed(Routes.BOOK_E_SERVICE, arguments: {'eService': service, 'options': <Option>[], 'quantity': 1});
      refreshQuotes();
    } catch (e) {
      Get.showSnackbar(Ui.ErrorSnackBar(message: _msg(e)));
    }
  }

  Future<bool> decline(QuoteRequest q) async {
    try {
      await _repo.decline(q.id ?? '');
      await refreshQuotes();
      return true;
    } catch (e) {
      Get.showSnackbar(Ui.ErrorSnackBar(message: _msg(e)));
      return false;
    }
  }
}
