// To parse this JSON data, do
//
//     final listCouponModel = listCouponModelFromJson(jsonString);

import 'dart:convert';

List<ListCouponModel> listCouponModelFromJson(String str) =>
    List<ListCouponModel>.from(
        json.decode(str).map((x) => ListCouponModel.fromJson(x)));

String listCouponModelToJson(List<ListCouponModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ListCouponModel {
  int? id;
  String? title;
  String? code;
  String? cKey;
  String? cValue;
  DateTime? startDate;
  DateTime? expireDate;
  int? minPurchase;
  int? maxDiscount;
  int? discount;
  String? discountType;
  String? couponType;
  int? limit;
  int? status;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? data;
  int? totalUses;
  int? moduleId;
  String? createdBy;
  String? customerId;
  dynamic slug;
  int? storeId;
  Store? store;
  List<dynamic>? translations;

  ListCouponModel({
    this.id,
    this.title,
    this.code,
    this.cKey,
    this.cValue,
    this.startDate,
    this.expireDate,
    this.minPurchase,
    this.maxDiscount,
    this.discount,
    this.discountType,
    this.couponType,
    this.limit,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.data,
    this.totalUses,
    this.moduleId,
    this.createdBy,
    this.customerId,
    this.slug,
    this.storeId,
    this.store,
    this.translations,
  });

  factory ListCouponModel.fromJson(Map<String, dynamic> json) =>
      ListCouponModel(
        id: json["id"],
        title: json["title"],
        code: json["code"],
        cKey: json["c_key"],
        cValue: json["c_value"],
        startDate: json["start_date"] == null
            ? null
            : DateTime.parse(json["start_date"]),
        expireDate: json["expire_date"] == null
            ? null
            : DateTime.parse(json["expire_date"]),
        minPurchase: json["min_purchase"],
        maxDiscount: json["max_discount"],
        discount: json["discount"],
        discountType: json["discount_type"],
        couponType: json["coupon_type"],
        limit: json["limit"],
        status: json["status"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        data: json["data"],
        totalUses: json["total_uses"],
        moduleId: json["module_id"],
        createdBy: json["created_by"],
        customerId: json["customer_id"],
        slug: json["slug"],
        storeId: json["store_id"],
        store: json["store"] == null ? null : Store.fromJson(json["store"]),
        translations: json["translations"] == null
            ? []
            : List<dynamic>.from(json["translations"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "code": code,
        "c_key": cKey,
        "c_value": cValue,
        "start_date":
            "${startDate!.year.toString().padLeft(4, '0')}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}",
        "expire_date":
            "${expireDate!.year.toString().padLeft(4, '0')}-${expireDate!.month.toString().padLeft(2, '0')}-${expireDate!.day.toString().padLeft(2, '0')}",
        "min_purchase": minPurchase,
        "max_discount": maxDiscount,
        "discount": discount,
        "discount_type": discountType,
        "coupon_type": couponType,
        "limit": limit,
        "status": status,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "data": data,
        "total_uses": totalUses,
        "module_id": moduleId,
        "created_by": createdBy,
        "customer_id": customerId,
        "slug": slug,
        "store_id": storeId,
        "store": store?.toJson(),
        "translations": translations == null
            ? []
            : List<dynamic>.from(translations!.map((x) => x)),
      };
}

class Store {
  int? id;
  String? name;
  bool? gstStatus;
  String? gstCode;
  dynamic logoFullUrl;
  dynamic coverPhotoFullUrl;
  dynamic metaImageFullUrl;
  List<dynamic>? translations;
  List<Storage>? storage;

  Store({
    this.id,
    this.name,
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
        name: json["name"],
        gstStatus: json["gst_status"],
        gstCode: json["gst_code"],
        logoFullUrl: json["logo_full_url"],
        coverPhotoFullUrl: json["cover_photo_full_url"],
        metaImageFullUrl: json["meta_image_full_url"],
        translations: json["translations"] == null
            ? []
            : List<dynamic>.from(json["translations"]!.map((x) => x)),
        storage: json["storage"] == null
            ? []
            : List<Storage>.from(
                json["storage"]!.map((x) => Storage.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "gst_status": gstStatus,
        "gst_code": gstCode,
        "logo_full_url": logoFullUrl,
        "cover_photo_full_url": coverPhotoFullUrl,
        "meta_image_full_url": metaImageFullUrl,
        "translations": translations == null
            ? []
            : List<dynamic>.from(translations!.map((x) => x)),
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
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}
