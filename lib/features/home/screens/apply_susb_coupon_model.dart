// To parse this JSON data, do
//
//     final applysubscritpioncoupon = applysubscritpioncouponFromJson(jsonString);

import 'dart:convert';

Applysubscritpioncoupon applysubscritpioncouponFromJson(String str) =>
    Applysubscritpioncoupon.fromJson(json.decode(str));

String applysubscritpioncouponToJson(Applysubscritpioncoupon data) =>
    json.encode(data.toJson());

class Applysubscritpioncoupon {
  var id;
  String? title;
  String? code;
  String? cKey;
  String? cValue;
  DateTime? startDate;
  DateTime? expireDate;
  var minPurchase;
  var maxDiscount;
  var discount;
  String? discountType;
  String? couponType;
  var limit;
  var status;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? data;
  var totalUses;
  var moduleId;
  String? createdBy;
  String? customerId;
  dynamic slug;
  var storeId;
  List<Translation>? translations;

  Applysubscritpioncoupon({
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
    this.translations,
  });

  factory Applysubscritpioncoupon.fromJson(Map<String, dynamic> json) =>
      Applysubscritpioncoupon(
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
        translations: json["translations"] == null
            ? []
            : List<Translation>.from(
                json["translations"]!.map((x) => Translation.fromJson(x))),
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
        "translations": translations == null
            ? []
            : List<dynamic>.from(translations!.map((x) => x.toJson())),
      };
}

class Translation {
  var id;
  String? translationableType;
  var translationableId;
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
