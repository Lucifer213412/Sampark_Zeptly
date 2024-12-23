// To parse this JSON data, do
//
//     final scoietystores = scoietystoresFromJson(jsonString);

import 'dart:convert';

Scoietystores scoietystoresFromJson(String str) =>
    Scoietystores.fromJson(json.decode(str));

String scoietystoresToJson(Scoietystores data) => json.encode(data.toJson());

class Scoietystores {
  int? totalSize;
  int? limit;
  int? offset;
  List<Store>? stores;

  Scoietystores({
    this.totalSize,
    this.limit,
    this.offset,
    this.stores,
  });

  factory Scoietystores.fromJson(Map<String, dynamic> json) => Scoietystores(
        totalSize: json["total_size"],
        limit: json["limit"],
        offset: json["offset"],
        stores: json["stores"] == null
            ? []
            : List<Store>.from(json["stores"]!.map((x) => Store.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "total_size": totalSize,
        "limit": limit,
        "offset": offset,
        "stores": stores == null
            ? []
            : List<dynamic>.from(stores!.map((x) => x.toJson())),
      };
}

class Store {
  int? id;
  String? name;
  String? phone;
  String? email;
  String? logo;
  String? latitude;
  String? longitude;
  String? address;
  dynamic footerText;
  int? minimumOrder;
  dynamic comission;
  bool? scheduleOrder;
  int? status;
  int? vendorId;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? freeDelivery;
  String? coverPhoto;
  bool? delivery;
  bool? takeAway;
  bool? itemSection;
  int? tax;
  int? zoneId;
  bool? reviewsSection;
  bool? active;
  String? offDay;
  int? selfDeliverySystem;
  bool? posSystem;
  int? minimumShippingCharge;
  String? deliveryTime;
  int? veg;
  int? nonVeg;
  int? orderCount;
  int? totalOrder;
  int? moduleId;
  int? orderPlaceToScheduleInterval;
  int? featured;
  int? perKmShippingCharge;
  bool? prescriptionOrder;
  String? slug;
  int? maximumShippingCharge;
  bool? cutlery;
  dynamic metaTitle;
  dynamic metaDescription;
  dynamic metaImage;
  int? announcement;
  dynamic announcementMessage;
  String? storeBusinessModel;
  dynamic packageId;
  int? societyId;
  int? open;
  int? reviewsCount;
  int? ordersCount;
  List<int>? ratings;
  double? avgRating;
  int? ratingCount;
  int? positiveRating;
  int? totalItems;
  int? totalCampaigns;
  bool? isRecommended;
  bool? halalTagStatus;
  bool? extraPackagingStatus;
  int? extraPackagingAmount;
  String? currentOpeningTime;
  bool? gstStatus;
  String? gstCode;
  String? logoFullUrl;
  String? coverPhotoFullUrl;
  dynamic metaImageFullUrl;
  dynamic discount;
  List<Schedule>? schedules;
  List<Translation>? translations;
  List<Storage>? storage;
  Module? module;

  Store({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.logo,
    this.latitude,
    this.longitude,
    this.address,
    this.footerText,
    this.minimumOrder,
    this.comission,
    this.scheduleOrder,
    this.status,
    this.vendorId,
    this.createdAt,
    this.updatedAt,
    this.freeDelivery,
    this.coverPhoto,
    this.delivery,
    this.takeAway,
    this.itemSection,
    this.tax,
    this.zoneId,
    this.reviewsSection,
    this.active,
    this.offDay,
    this.selfDeliverySystem,
    this.posSystem,
    this.minimumShippingCharge,
    this.deliveryTime,
    this.veg,
    this.nonVeg,
    this.orderCount,
    this.totalOrder,
    this.moduleId,
    this.orderPlaceToScheduleInterval,
    this.featured,
    this.perKmShippingCharge,
    this.prescriptionOrder,
    this.slug,
    this.maximumShippingCharge,
    this.cutlery,
    this.metaTitle,
    this.metaDescription,
    this.metaImage,
    this.announcement,
    this.announcementMessage,
    this.storeBusinessModel,
    this.packageId,
    this.societyId,
    this.open,
    this.reviewsCount,
    this.ordersCount,
    this.ratings,
    this.avgRating,
    this.ratingCount,
    this.positiveRating,
    this.totalItems,
    this.totalCampaigns,
    this.isRecommended,
    this.halalTagStatus,
    this.extraPackagingStatus,
    this.extraPackagingAmount,
    this.currentOpeningTime,
    this.gstStatus,
    this.gstCode,
    this.logoFullUrl,
    this.coverPhotoFullUrl,
    this.metaImageFullUrl,
    this.discount,
    this.schedules,
    this.translations,
    this.storage,
    this.module,
  });

  factory Store.fromJson(Map<String, dynamic> json) => Store(
        id: json["id"],
        name: json["name"],
        phone: json["phone"],
        email: json["email"],
        logo: json["logo"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        address: json["address"],
        footerText: json["footer_text"],
        minimumOrder: json["minimum_order"],
        comission: json["comission"],
        scheduleOrder: json["schedule_order"],
        status: json["status"],
        vendorId: json["vendor_id"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        freeDelivery: json["free_delivery"],
        coverPhoto: json["cover_photo"],
        delivery: json["delivery"],
        takeAway: json["take_away"],
        itemSection: json["item_section"],
        tax: json["tax"],
        zoneId: json["zone_id"],
        reviewsSection: json["reviews_section"],
        active: json["active"],
        offDay: json["off_day"],
        selfDeliverySystem: json["self_delivery_system"],
        posSystem: json["pos_system"],
        minimumShippingCharge: json["minimum_shipping_charge"],
        deliveryTime: json["delivery_time"],
        veg: json["veg"],
        nonVeg: json["non_veg"],
        orderCount: json["order_count"],
        totalOrder: json["total_order"],
        moduleId: json["module_id"],
        orderPlaceToScheduleInterval: json["order_place_to_schedule_interval"],
        featured: json["featured"],
        perKmShippingCharge: json["per_km_shipping_charge"],
        prescriptionOrder: json["prescription_order"],
        slug: json["slug"],
        maximumShippingCharge: json["maximum_shipping_charge"],
        cutlery: json["cutlery"],
        metaTitle: json["meta_title"],
        metaDescription: json["meta_description"],
        metaImage: json["meta_image"],
        announcement: json["announcement"],
        announcementMessage: json["announcement_message"],
        storeBusinessModel: json["store_business_model"],
        packageId: json["package_id"],
        societyId: json["society_id"],
        open: json["open"],
        reviewsCount: json["reviews_count"],
        ordersCount: json["orders_count"],
        ratings: json["ratings"] == null
            ? []
            : List<int>.from(json["ratings"]!.map((x) => x)),
        avgRating: json["avg_rating"]?.toDouble(),
        ratingCount: json["rating_count"],
        positiveRating: json["positive_rating"],
        totalItems: json["total_items"],
        totalCampaigns: json["total_campaigns"],
        isRecommended: json["is_recommended"],
        halalTagStatus: json["halal_tag_status"],
        extraPackagingStatus: json["extra_packaging_status"],
        extraPackagingAmount: json["extra_packaging_amount"],
        currentOpeningTime: json["current_opening_time"],
        gstStatus: json["gst_status"],
        gstCode: json["gst_code"],
        logoFullUrl: json["logo_full_url"],
        coverPhotoFullUrl: json["cover_photo_full_url"],
        metaImageFullUrl: json["meta_image_full_url"],
        discount: json["discount"],
        schedules: json["schedules"] == null
            ? []
            : List<Schedule>.from(
                json["schedules"]!.map((x) => Schedule.fromJson(x))),
        translations: json["translations"] == null
            ? []
            : List<Translation>.from(
                json["translations"]!.map((x) => Translation.fromJson(x))),
        storage: json["storage"] == null
            ? []
            : List<Storage>.from(
                json["storage"]!.map((x) => Storage.fromJson(x))),
        module: json["module"] == null ? null : Module.fromJson(json["module"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "phone": phone,
        "email": email,
        "logo": logo,
        "latitude": latitude,
        "longitude": longitude,
        "address": address,
        "footer_text": footerText,
        "minimum_order": minimumOrder,
        "comission": comission,
        "schedule_order": scheduleOrder,
        "status": status,
        "vendor_id": vendorId,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "free_delivery": freeDelivery,
        "cover_photo": coverPhoto,
        "delivery": delivery,
        "take_away": takeAway,
        "item_section": itemSection,
        "tax": tax,
        "zone_id": zoneId,
        "reviews_section": reviewsSection,
        "active": active,
        "off_day": offDay,
        "self_delivery_system": selfDeliverySystem,
        "pos_system": posSystem,
        "minimum_shipping_charge": minimumShippingCharge,
        "delivery_time": deliveryTime,
        "veg": veg,
        "non_veg": nonVeg,
        "order_count": orderCount,
        "total_order": totalOrder,
        "module_id": moduleId,
        "order_place_to_schedule_interval": orderPlaceToScheduleInterval,
        "featured": featured,
        "per_km_shipping_charge": perKmShippingCharge,
        "prescription_order": prescriptionOrder,
        "slug": slug,
        "maximum_shipping_charge": maximumShippingCharge,
        "cutlery": cutlery,
        "meta_title": metaTitle,
        "meta_description": metaDescription,
        "meta_image": metaImage,
        "announcement": announcement,
        "announcement_message": announcementMessage,
        "store_business_model": storeBusinessModel,
        "package_id": packageId,
        "society_id": societyId,
        "open": open,
        "reviews_count": reviewsCount,
        "orders_count": ordersCount,
        "ratings":
            ratings == null ? [] : List<dynamic>.from(ratings!.map((x) => x)),
        "avg_rating": avgRating,
        "rating_count": ratingCount,
        "positive_rating": positiveRating,
        "total_items": totalItems,
        "total_campaigns": totalCampaigns,
        "is_recommended": isRecommended,
        "halal_tag_status": halalTagStatus,
        "extra_packaging_status": extraPackagingStatus,
        "extra_packaging_amount": extraPackagingAmount,
        "current_opening_time": currentOpeningTime,
        "gst_status": gstStatus,
        "gst_code": gstCode,
        "logo_full_url": logoFullUrl,
        "cover_photo_full_url": coverPhotoFullUrl,
        "meta_image_full_url": metaImageFullUrl,
        "discount": discount,
        "schedules": schedules == null
            ? []
            : List<dynamic>.from(schedules!.map((x) => x.toJson())),
        "translations": translations == null
            ? []
            : List<dynamic>.from(translations!.map((x) => x.toJson())),
        "storage": storage == null
            ? []
            : List<dynamic>.from(storage!.map((x) => x.toJson())),
        "module": module?.toJson(),
      };
}

class Module {
  int? id;
  String? moduleName;
  String? moduleType;
  String? thumbnail;
  String? status;
  int? storesCount;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? icon;
  int? themeId;
  String? description;
  int? allZoneService;
  dynamic iconFullUrl;
  dynamic thumbnailFullUrl;
  List<Storage>? storage;
  List<Translation>? translations;

  Module({
    this.id,
    this.moduleName,
    this.moduleType,
    this.thumbnail,
    this.status,
    this.storesCount,
    this.createdAt,
    this.updatedAt,
    this.icon,
    this.themeId,
    this.description,
    this.allZoneService,
    this.iconFullUrl,
    this.thumbnailFullUrl,
    this.storage,
    this.translations,
  });

  factory Module.fromJson(Map<String, dynamic> json) => Module(
        id: json["id"],
        moduleName: json["module_name"],
        moduleType: json["module_type"],
        thumbnail: json["thumbnail"],
        status: json["status"],
        storesCount: json["stores_count"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        icon: json["icon"],
        themeId: json["theme_id"],
        description: json["description"],
        allZoneService: json["all_zone_service"],
        iconFullUrl: json["icon_full_url"],
        thumbnailFullUrl: json["thumbnail_full_url"],
        storage: json["storage"] == null
            ? []
            : List<Storage>.from(
                json["storage"]!.map((x) => Storage.fromJson(x))),
        translations: json["translations"] == null
            ? []
            : List<Translation>.from(
                json["translations"]!.map((x) => Translation.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "module_name": moduleName,
        "module_type": moduleType,
        "thumbnail": thumbnail,
        "status": status,
        "stores_count": storesCount,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "icon": icon,
        "theme_id": themeId,
        "description": description,
        "all_zone_service": allZoneService,
        "icon_full_url": iconFullUrl,
        "thumbnail_full_url": thumbnailFullUrl,
        "storage": storage == null
            ? []
            : List<dynamic>.from(storage!.map((x) => x.toJson())),
        "translations": translations == null
            ? []
            : List<dynamic>.from(translations!.map((x) => x.toJson())),
      };
}

class Storage {
  int? id;
  String? dataType;
  String? dataId;
  String? key;
  String? value;
  DateTime? createdAt;
  DateTime? updatedAt;

  Storage({
    this.id,
    this.dataType,
    this.dataId,
    this.key,
    this.value,
    this.createdAt,
    this.updatedAt,
  });

  factory Storage.fromJson(Map<String, dynamic> json) => Storage(
        id: json["id"],
        dataType: json["data_type"],
        dataId: json["data_id"],
        key: json["key"],
        value: json["value"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "data_type": dataType,
        "data_id": dataId,
        "key": key,
        "value": value,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}

class Translation {
  int? id;
  String? translationableType;
  int? translationableId;
  String? locale;
  String? key;
  String? value;
  dynamic createdAt;
  dynamic updatedAt;

  Translation({
    this.id,
    this.translationableType,
    this.translationableId,
    this.locale,
    this.key,
    this.value,
    this.createdAt,
    this.updatedAt,
  });

  factory Translation.fromJson(Map<String, dynamic> json) => Translation(
        id: json["id"],
        translationableType: json["translationable_type"],
        translationableId: json["translationable_id"],
        locale: json["locale"],
        key: json["key"],
        value: json["value"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "translationable_type": translationableType,
        "translationable_id": translationableId,
        "locale": locale,
        "key": key,
        "value": value,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
}

class Schedule {
  int? id;
  int? storeId;
  int? day;
  String? openingTime;
  String? closingTime;
  DateTime? createdAt;
  DateTime? updatedAt;

  Schedule({
    this.id,
    this.storeId,
    this.day,
    this.openingTime,
    this.closingTime,
    this.createdAt,
    this.updatedAt,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
        id: json["id"],
        storeId: json["store_id"],
        day: json["day"],
        openingTime: json["opening_time"],
        closingTime: json["closing_time"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "store_id": storeId,
        "day": day,
        "opening_time": openingTime,
        "closing_time": closingTime,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}
