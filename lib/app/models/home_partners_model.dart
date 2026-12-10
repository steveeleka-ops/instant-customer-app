/// Data for the home screen: "Provider of the Week" card and the "Home Partners" (sponsors) carousel.
/// Everything comes from GET /api/home_partners and is managed in the admin panel.

String _str(dynamic v) => v == null ? '' : v.toString();

String? _strOrNull(dynamic v) {
  final s = _str(v).trim();
  return s.isEmpty ? null : s;
}

class HomePartner {
  final String id;
  final String categoryLabel;
  final String name;
  final String? businessType;
  final String? offer;
  final String? imageUrl;
  final String? linkUrl;

  HomePartner({
    required this.id,
    required this.categoryLabel,
    required this.name,
    this.businessType,
    this.offer,
    this.imageUrl,
    this.linkUrl,
  });

  factory HomePartner.fromJson(Map<String, dynamic> json) {
    return HomePartner(
      id: _str(json['id']),
      categoryLabel: _str(json['category_label']),
      name: _str(json['name']),
      businessType: _strOrNull(json['business_type']),
      offer: _strOrNull(json['offer']),
      imageUrl: _strOrNull(json['image_url']),
      linkUrl: _strOrNull(json['link_url']),
    );
  }
}

class ProviderSpotlight {
  final String eProviderId;
  final String name;
  final String categoryLabel;
  final String? city;
  final double rate;
  final int totalReviews;
  final String? imageUrl;
  final String badge;
  final String button;

  ProviderSpotlight({
    required this.eProviderId,
    required this.name,
    required this.categoryLabel,
    this.city,
    required this.rate,
    required this.totalReviews,
    this.imageUrl,
    required this.badge,
    required this.button,
  });

  factory ProviderSpotlight.fromJson(Map<String, dynamic> json) {
    return ProviderSpotlight(
      eProviderId: _str(json['e_provider_id']),
      name: _str(json['name']),
      categoryLabel: _str(json['category_label']),
      city: _strOrNull(json['city']),
      rate: json['rate'] is num ? (json['rate'] as num).toDouble() : 0.0,
      totalReviews: json['total_reviews'] is num ? (json['total_reviews'] as num).toInt() : 0,
      imageUrl: _strOrNull(json['image_url']),
      badge: _str(json['badge']).isEmpty ? 'PROVIDER OF THE WEEK' : _str(json['badge']),
      button: _str(json['button']).isEmpty ? 'View services' : _str(json['button']),
    );
  }
}

class HomeCta {
  final String title;
  final String text;
  final String button;
  final String email;
  final String subject;

  HomeCta({
    required this.title,
    required this.text,
    required this.button,
    required this.email,
    required this.subject,
  });

  factory HomeCta.fromJson(Map<String, dynamic> json) {
    return HomeCta(
      title: _str(json['title']).isEmpty ? 'Your business here' : _str(json['title']),
      text: _str(json['text']).isEmpty ? 'Reach local homeowners on Instant Provider' : _str(json['text']),
      button: _str(json['button']).isEmpty ? 'Get started' : _str(json['button']),
      email: _str(json['email']).isEmpty ? 'info@instantproviderapp.com' : _str(json['email']),
      subject: _str(json['subject']).isEmpty ? 'Sponsor inquiry - Instant Provider' : _str(json['subject']),
    );
  }

  /// mailto: link that opens the business's mail app, addressed to us.
  Uri get mailtoUri => Uri.parse('mailto:$email?subject=${Uri.encodeComponent(subject)}');
}

class HomePartnersData {
  final String sectionTitle;
  final String sectionSubtitle;
  final int totalPartners;
  final List<HomePartner> partners;
  final ProviderSpotlight? spotlight;
  final HomeCta cta;

  HomePartnersData({
    required this.sectionTitle,
    required this.sectionSubtitle,
    required this.totalPartners,
    required this.partners,
    required this.spotlight,
    required this.cta,
  });

  factory HomePartnersData.fromJson(Map<String, dynamic> json) {
    final rawPartners = json['partners'] is List ? json['partners'] as List : <dynamic>[];
    final rawSpotlight = json['spotlight'];
    final rawCta = json['cta'];
    final title = _str(json['section_title']);
    return HomePartnersData(
      sectionTitle: title.isEmpty ? 'Home Partners' : title,
      sectionSubtitle: _str(json['section_subtitle']),
      totalPartners: json['total_partners'] is num ? (json['total_partners'] as num).toInt() : rawPartners.length,
      partners: rawPartners.whereType<Map>().map((e) => HomePartner.fromJson(Map<String, dynamic>.from(e))).toList(),
      spotlight: rawSpotlight is Map ? ProviderSpotlight.fromJson(Map<String, dynamic>.from(rawSpotlight)) : null,
      cta: HomeCta.fromJson(rawCta is Map ? Map<String, dynamic>.from(rawCta) : <String, dynamic>{}),
    );
  }
}
