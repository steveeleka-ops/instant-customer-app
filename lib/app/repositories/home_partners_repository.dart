import 'package:get/get.dart';

import '../models/home_partners_model.dart';
import '../providers/laravel_provider.dart';

class HomePartnersRepository {
  late LaravelApiClient _laravelApiClient;

  HomePartnersRepository() {
    this._laravelApiClient = Get.find<LaravelApiClient>();
  }

  Future<HomePartnersData> get({bool all = false}) {
    return _laravelApiClient.getHomePartners(all: all);
  }

  void trackClick(String partnerId) {
    _laravelApiClient.trackPartnerClick(partnerId);
  }
}
