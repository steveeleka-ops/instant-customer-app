import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../models/home_partners_model.dart';
import '../../../repositories/home_partners_repository.dart';
import '../widgets/home_partners_widget.dart';

/// "View All" of Home Partners: every active sponsor, one card per row, then the "Your business here" card.
class HomePartnersListPage extends StatefulWidget {
  @override
  State<HomePartnersListPage> createState() => _HomePartnersListPageState();
}

class _HomePartnersListPageState extends State<HomePartnersListPage> {
  HomePartnersData? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = await HomePartnersRepository().get(all: true);
      if (mounted) {
        setState(() {
          _data = d;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    return Scaffold(
      appBar: AppBar(
        title: Text(d?.sectionTitle ?? 'Home Partners', style: Get.textTheme.titleLarge),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Get.theme.hintColor),
          onPressed: () => Get.back(),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : (d == null || d.partners.isEmpty)
              ? Center(child: Text('Nothing to show right now.', style: Get.textTheme.bodyMedium))
              : ListView(
                  padding: EdgeInsets.fromLTRB(20, 8, 8, 30),
                  children: [
                    for (final p in d.partners)
                      Padding(
                        padding: EdgeInsets.only(bottom: 14),
                        child: PartnerCard(partner: p, imageHeight: 160),
                      ),
                    PartnerCtaCard(cta: d.cta, height: 150),
                  ],
                ),
    );
  }
}
