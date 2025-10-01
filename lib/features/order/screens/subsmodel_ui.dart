// To parse this JSON data, do
//
//     final subsmodels = subsmodelsFromJson(jsonString);

import 'dart:convert';

Subsmodels subsmodelsFromJson(String str) =>
    Subsmodels.fromJson(json.decode(str));

String subsmodelsToJson(Subsmodels data) => json.encode(data.toJson());

class Subsmodels {
  int? totalSize;
  String? limit;
  String? offset;
  List<Order>? orders;

  Subsmodels({
    this.totalSize,
    this.limit,
    this.offset,
    this.orders,
  });

  factory Subsmodels.fromJson(Map<String, dynamic> json) => Subsmodels(
        totalSize: json["total_size"],
        limit: json["limit"],
        offset: json["offset"],
        orders: json["orders"] == null
            ? []
            : List<Order>.from(json["orders"]!.map((x) => Order.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "total_size": totalSize,
        "limit": limit,
        "offset": offset,
        "orders": orders == null
            ? []
            : List<dynamic>.from(orders!.map((x) => x.toJson())),
      };
}

class Order {
  int? id;
  String? orderType;
  String? createdAt;
  String? updatedAt;
  int? subscriptionId;
  String? paymentStatus;
  String? orderStatus;
  int? storeId;
  int? detailsCount;
  String? moduleType;
  List<dynamic>? orderAttachmentFullUrl;
  List<dynamic>? orderProofFullUrl;
  Subscription? subscription;
  Store? store;
  List<dynamic>? storage;

  Order({
    this.id,
    this.orderType,
    this.createdAt,
    this.updatedAt,
    this.subscriptionId,
    this.paymentStatus,
    this.orderStatus,
    this.storeId,
    this.detailsCount,
    this.moduleType,
    this.orderAttachmentFullUrl,
    this.orderProofFullUrl,
    this.subscription,
    this.store,
    this.storage,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json["id"],
        orderType: json["order_type"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        subscriptionId: json["subscription_id"],
        paymentStatus: json["payment_status"],
        orderStatus: json["order_status"],
        storeId: json["store_id"],
        detailsCount: json["details_count"],
        moduleType: json["module_type"],
        orderAttachmentFullUrl: json["order_attachment_full_url"] == null
            ? []
            : List<dynamic>.from(
                json["order_attachment_full_url"]!.map((x) => x)),
        orderProofFullUrl: json["order_proof_full_url"] == null
            ? []
            : List<dynamic>.from(json["order_proof_full_url"]!.map((x) => x)),
        subscription: json["subscription"] == null
            ? null
            : Subscription.fromJson(json["subscription"]),
        store: json["store"] == null ? null : Store.fromJson(json["store"]),
        storage: json["storage"] == null
            ? []
            : List<dynamic>.from(json["storage"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "order_type": orderType,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "subscription_id": subscriptionId,
        "payment_status": paymentStatus,
        "order_status": orderStatus,
        "store_id": storeId,
        "details_count": detailsCount,
        "module_type": moduleType,
        "order_attachment_full_url": orderAttachmentFullUrl == null
            ? []
            : List<dynamic>.from(orderAttachmentFullUrl!.map((x) => x)),
        "order_proof_full_url": orderProofFullUrl == null
            ? []
            : List<dynamic>.from(orderProofFullUrl!.map((x) => x)),
        "subscription": subscription?.toJson(),
        "store": store?.toJson(),
        "storage":
            storage == null ? [] : List<dynamic>.from(storage!.map((x) => x)),
      };
}

class Store {
  int? id;
  String? logo;
  bool? gstStatus;
  String? gstCode;
  String? logoFullUrl;
  dynamic coverPhotoFullUrl;
  dynamic metaImageFullUrl;
  List<Translation>? translations;
  List<Storage>? storage;

  Store({
    this.id,
    this.logo,
    this.gstStatus,
    this.gstCode,
    this.logoFullUrl,
    this.coverPhotoFullUrl,
    this.metaImageFullUrl,
    this.translations,
    this.storage,
  });

  factory Store.fromJson(Map<String, dynamic> json) => Store(
        id: json["id"],
        logo: json["logo"],
        gstStatus: json["gst_status"],
        gstCode: json["gst_code"],
        logoFullUrl: json["logo_full_url"],
        coverPhotoFullUrl: json["cover_photo_full_url"],
        metaImageFullUrl: json["meta_image_full_url"],
        translations: json["translations"] == null
            ? []
            : List<Translation>.from(
                json["translations"]!.map((x) => Translation.fromJson(x))),
        storage: json["storage"] == null
            ? []
            : List<Storage>.from(
                json["storage"]!.map((x) => Storage.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "logo": logo,
        "gst_status": gstStatus,
        "gst_code": gstCode,
        "logo_full_url": logoFullUrl,
        "cover_photo_full_url": coverPhotoFullUrl,
        "meta_image_full_url": metaImageFullUrl,
        "translations": translations == null
            ? []
            : List<dynamic>.from(translations!.map((x) => x.toJson())),
        "storage": storage == null
            ? []
            : List<dynamic>.from(storage!.map((x) => x.toJson())),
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
        "created_at": createdAt,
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

class Subscription {
  int? id;
  String? frequency;

  Subscription({
    this.id,
    this.frequency,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
        id: json["id"],
        frequency: json["frequency"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "frequency": frequency,
      };
}

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
