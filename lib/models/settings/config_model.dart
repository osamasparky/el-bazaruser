import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/models/models.dart';

/// The home screen blocks as the app shipped them; used until the admin saves a layout.
const kDefaultHomeLayout = <String>[
  'slider',
  'categories',
  'flash_sale',
  'campaigns',
  'suggested',
  'todays_deal',
  'best_selling',
  'banner_1',
  'new_arrivals',
  'brands',
  'digital',
  'stores',
  'banner_2',
  'category_sections',
];

class ConfigModel {
  const ConfigModel({
    required this.settings,
    required this.paymentMethods,
    required this.languages,
    required this.defaultLanguage,
    required this.currency,
    required this.shippingData,
    required this.extraPages,
    required this.socialContacts,
    required this.promotionalBanners,
    required this.coupons,
    required this.frontendSection,
    required this.countries,
    required this.offlinePaymentMethods,
    required this.defaultCurrency,
    required this.zones,
    this.deliveryArea,
    this.homeLayout = kDefaultHomeLayout,
  });

  factory ConfigModel.fromJson(String source) => ConfigModel.fromMap(json.decode(source));

  factory ConfigModel.fromMap(Map<String, dynamic> map) {
    return ConfigModel(
      countries: Country.fromList(map['countries']),
      settings: SettingsModel.fromMap(map['settings']),
      paymentMethods: List<PaymentData>.from(
        map['payment_methods']['data']?.map((x) => PaymentData.fromMap(x)),
      ),
      languages: List<Languages>.from(
        map['languages']['data']?.map((x) => Languages.fromMap(x)),
      ),
      defaultLanguage: Languages.fromMap(map['default_language']),
      defaultCurrency: Currency.fromMap(map['default_currency']),
      currency: List<Currency>.from(
        map['currency']['data']?.map((x) => Currency.fromMap(x)) ?? [],
      ),
      shippingData: List<ShippingData>.from(
        map['shipping_data']?['data']?.map((x) => ShippingData.fromMap(x)),
      ),
      extraPages: List<ExtraPagesModel>.from(map['pages']['data']?.map((x) => ExtraPagesModel.fromMap(x))),
      socialContacts: _parseSocialIcons(map),
      promotionalBanners: _parsePromotionalOffer(map),
      coupons: List<Coupon>.from(
        map['coupons']?['data'].map((x) => Coupon.fromMap(x)),
      ),
      frontendSection: FrontendSection.fromMap(map['frontend_section']),
      offlinePaymentMethods: List<PaymentData>.from(
        map['manual_payment_methods']?['data']?.map((x) => PaymentData.fromMap(x)),
      ),
      zones: ShippingZone.fromList(map['shipping_zones']),
      deliveryArea: DeliveryArea.fromMap(map['delivery_area']),
      homeLayout: _parseHomeLayout(map['app_home_layout']),
    );
  }

  final List<Country> countries;
  final List<Coupon> coupons;
  final List<Currency> currency;
  final Currency defaultCurrency;
  final Languages defaultLanguage;
  final List<ExtraPagesModel> extraPages;
  final FrontendSection frontendSection;
  final List<Languages> languages;
  final List<PaymentData> offlinePaymentMethods;
  final List<PaymentData> paymentMethods;
  final List<String?> promotionalBanners;
  final SettingsModel settings;
  final List<ShippingData> shippingData;
  final List<SocialIcon> socialContacts;
  final List<ShippingZone> zones;

  /// Home screen blocks, in order (Admin > App home screen). Hidden blocks are left out.
  final List<String> homeLayout;

  static List<String> _parseHomeLayout(Object? value) {
    if (value is! List) return kDefaultHomeLayout;
    return value.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
  }

  /// The one area El-Bazar delivers to; null when the server has none set.
  final DeliveryArea? deliveryArea;

  Country? get areaCountry => countries.firstWhereOrNull((c) => c.id == deliveryArea?.countryId);
  CountryState? get areaState => areaCountry?.states.firstWhereOrNull((s) => s.id == deliveryArea?.stateId);

  /// The governorate's cities, or empty when there is no delivery area.
  List<StateCity> get areaCities => areaState?.cities ?? const [];
  StateCity? get areaDefaultCity =>
      areaCities.firstWhereOrNull((c) => c.id == deliveryArea?.cityId) ?? areaCities.firstOrNull;

  List<ShippingData> get validShipping {
    return shippingData.where((x) => x.priceConfigs.isNotEmpty || x.isFreeShipping).toList();
  }

  /// The terms page people agree to. Found by name: its id changes when the
  /// page is made again in the admin.
  ExtraPagesModel? get tncPage => extraPages
      .where((x) => x.name.contains('الشروط') || x.name.toLowerCase().contains('terms'))
      .firstOrNull;

  Map<String, dynamic> toMap() {
    final data = {
      'countries': {'data': countries.map((x) => x.toMap()).toList()},
      'settings': settings.toMap(),
      'payment_methods': {'data': paymentMethods.map((x) => x.toMap()).toList()},
      'manual_payment_methods': {'data': offlinePaymentMethods.map((x) => x.toMap()).toList()},
      'languages': {'data': languages.map((e) => e.toMap()).toList()},
      'default_language': defaultLanguage.toMap(),
      'currency': {'data': currency.map((e) => e.toMap()).toList()},
      'default_currency': defaultCurrency.toMap(),
      'shipping_data': {'data': shippingData.map((e) => e.toMap()).toList()},
      'pages': {'data': extraPages.map((x) => x.toMap()).toList()},
      'coupons': {'data': coupons.map((x) => x.toMap()).toList()},
      'frontend_section': {
        'data': [
          {
            'slug': 'promotional-offer',
            'value': {
              for (int i = 0; i < promotionalBanners.length; i++) 'image$i': {'value': promotionalBanners[i]}
            },
          },
          {
            'slug': 'social-icon',
            'value': {
              for (var icon in socialContacts) icon.name: icon.toMap(),
            },
          },
          ...frontendSection.toMappedList()
        ],
      },
      'shipping_zones': {'data': zones.map((e) => e.toMap()).toList()},
      if (deliveryArea != null) 'delivery_area': deliveryArea!.toMap(),
      'app_home_layout': homeLayout,
    };
    return data;
  }

  String toJson() => json.encode(toMap());

  static Map<String, dynamic>? _parseFrontEnd(
    Map<String, dynamic> map,
    String slug,
  ) {
    final frontEndData = List<Map<String, dynamic>>.from(map['frontend_section']['data']);
    final parsed = frontEndData.firstWhere(
      (map) => map['slug'] == slug,
      orElse: () => {'slug': 404},
    );

    return parsed[slug] == 404 ? null : parsed['value'];
  }

  static List<String?> _parsePromotionalOffer(Map<String, dynamic> map) {
    final data = _parseFrontEnd(map, 'promotional-offer');

    final imgs = data?.entries
        .where((e) => e.key.contains('image'))
        .map((e) => <String, dynamic>{'name': e.key, ...e.value})
        .map((e) => e['value'])
        .toList();

    return List<String?>.from(imgs ?? [null, null]);
  }

  static List<SocialIcon> _parseSocialIcons(Map<String, dynamic> map) {
    final data = _parseFrontEnd(map, 'social-icon');

    final parsed = data?.entries
        .where((element) => (element.value).keys.contains('icon'))
        .map((e) => <String, dynamic>{'name': e.key, ...e.value})
        .map((e) => SocialIcon.fromMap(e))
        .toList();

    return List<SocialIcon>.from(parsed ?? []);
  }
}

class ExtraPagesModel {
  ExtraPagesModel({
    required this.description,
    required this.name,
    required this.uid,
  });

  factory ExtraPagesModel.fromJson(String source) => ExtraPagesModel.fromMap(json.decode(source));

  factory ExtraPagesModel.fromMap(Map<String, dynamic> map) {
    return ExtraPagesModel(
      uid: map['uid'],
      name: map['name'] ?? '',
      description: map['description'] ?? '',
    );
  }

  final String description;
  final String name;
  final String uid;

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'description': description,
      };

  String toJson() => json.encode(toMap());
}

class SocialIcon {
  SocialIcon({
    required this.icon,
    required this.url,
    required this.name,
  });

  factory SocialIcon.fromMap(Map<String, dynamic> map) {
    return SocialIcon(
      icon: map['icon'],
      url: map['url'],
      name: map['name'],
    );
  }

  final String icon;
  final String name;
  final String url;

  Map<String, dynamic> toMap() => {
        'icon': icon,
        'url': url,
        'name': name,
      };
}

class OneBoardingData {
  OneBoardingData({
    required this.image,
    required this.heading,
    required this.description,
  });

  factory OneBoardingData.fromJson(String source) => OneBoardingData.fromMap(json.decode(source));

  factory OneBoardingData.fromMap(Map<String, dynamic> map) {
    return OneBoardingData(
      image: map['image'] ?? '',
      heading: map['heading'] ?? '',
      description: map['description'] ?? '',
    );
  }

  final String description;
  final String heading;
  final String image;

  Map<String, dynamic> toMap() => {
        'image': image,
        'heading': heading,
        'description': description,
      };

  String toJson() => json.encode(toMap());
}

class GoogleOAuth {
  GoogleOAuth({
    required this.gClientId,
    required this.gClientSecret,
    required this.gStatus,
  });

  final String gClientId;
  final String gClientSecret;
  final String gStatus;

  static GoogleOAuth? fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return null;
    if (map.isEmpty) return null;
    return GoogleOAuth(
      gClientId: map['g_client_id'] ?? '',
      gClientSecret: map['g_client_secret'] ?? '',
      gStatus: map['g_status'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'g_client_id': gClientId,
        'g_client_secret': gClientSecret,
        'g_status': gStatus,
      };

  String toJson() => json.encode(toMap());
}

class FacebookOAuth {
  FacebookOAuth({
    required this.fClientId,
    required this.fClientSecret,
    required this.fStatus,
  });

  final String fClientId;
  final String fClientSecret;
  final String fStatus;

  static FacebookOAuth? fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return null;
    if (map.isEmpty) return null;
    return FacebookOAuth(
      fClientId: map['f_client_id'] ?? '',
      fClientSecret: map['f_client_secret'] ?? '',
      fStatus: map['f_status'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'f_client_id': fClientId,
        'f_client_secret': fClientSecret,
        'f_status': fStatus,
      };

  String toJson() => json.encode(toMap());
}

class Coupon {
  Coupon({
    required this.uid,
    required this.name,
    required this.code,
    required this.discount,
    required this.discountType,
  });

  factory Coupon.fromMap(Map<String, dynamic> map) {
    return Coupon(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      discount: intFromAny(map['discount']),
      discountType: map['discount_type'] ?? '',
    );
  }

  final String code;
  final int discount;
  final String discountType;
  final String name;
  final String uid;

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'code': code,
        'discount': discount,
        'discount_type': discountType,
      };
}

/// Country, governorate and default city ids from the server (config/elbazar.php).
class DeliveryArea {
  const DeliveryArea({required this.countryId, required this.stateId, this.cityId});

  static DeliveryArea? fromMap(dynamic map) {
    if (map is! Map) return null;
    final country = int.tryParse('${map['country_id']}');
    final state = int.tryParse('${map['state_id']}');
    if (country == null || state == null) return null;
    return DeliveryArea(countryId: country, stateId: state, cityId: int.tryParse('${map['city_id']}'));
  }

  final int countryId;
  final int stateId;
  final int? cityId;

  Map<String, dynamic> toMap() => {'country_id': countryId, 'state_id': stateId, 'city_id': cityId};
}
