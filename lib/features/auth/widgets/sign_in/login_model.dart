// To parse this JSON data, do
//
//     final loginmodel = loginmodelFromJson(jsonString);

import 'dart:convert';

Loginmodel loginmodelFromJson(String str) =>
    Loginmodel.fromJson(json.decode(str));

String loginmodelToJson(Loginmodel data) => json.encode(data.toJson());

class Loginmodel {
  String? token;
  Data? data;
  int? isPhoneVerified;

  Loginmodel({
    this.token,
    this.data,
    this.isPhoneVerified,
  });

  factory Loginmodel.fromJson(Map<String, dynamic> json) => Loginmodel(
        token: json["token"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        isPhoneVerified: json["is_phone_verified"],
      );

  Map<String, dynamic> toJson() => {
        "token": token,
        "data": data?.toJson(),
        "is_phone_verified": isPhoneVerified,
      };
}

class Data {
  int? id;
  String? fName;
  String? lName;
  String? phone;
  String? email;
  dynamic image;
  int? isPhoneVerified;
  dynamic emailVerifiedAt;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? cmFirebaseToken;
  int? status;
  int? orderCount;
  dynamic loginMedium;
  dynamic socialId;
  int? zoneId;
  int? walletBalance;
  int? loyaltyPoint;
  String? refCode;
  String? currentLanguageKey;
  dynamic refBy;
  dynamic tempToken;
  dynamic moduleIds;
  dynamic imageFullUrl;
  List<dynamic>? storage;

  Data({
    this.id,
    this.fName,
    this.lName,
    this.phone,
    this.email,
    this.image,
    this.isPhoneVerified,
    this.emailVerifiedAt,
    this.createdAt,
    this.updatedAt,
    this.cmFirebaseToken,
    this.status,
    this.orderCount,
    this.loginMedium,
    this.socialId,
    this.zoneId,
    this.walletBalance,
    this.loyaltyPoint,
    this.refCode,
    this.currentLanguageKey,
    this.refBy,
    this.tempToken,
    this.moduleIds,
    this.imageFullUrl,
    this.storage,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        fName: json["f_name"],
        lName: json["l_name"],
        phone: json["phone"],
        email: json["email"],
        image: json["image"],
        isPhoneVerified: json["is_phone_verified"],
        emailVerifiedAt: json["email_verified_at"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        cmFirebaseToken: json["cm_firebase_token"],
        status: json["status"],
        orderCount: json["order_count"],
        loginMedium: json["login_medium"],
        socialId: json["social_id"],
        zoneId: json["zone_id"],
        walletBalance: json["wallet_balance"],
        loyaltyPoint: json["loyalty_point"],
        refCode: json["ref_code"],
        currentLanguageKey: json["current_language_key"],
        refBy: json["ref_by"],
        tempToken: json["temp_token"],
        moduleIds: json["module_ids"],
        imageFullUrl: json["image_full_url"],
        storage: json["storage"] == null
            ? []
            : List<dynamic>.from(json["storage"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "f_name": fName,
        "l_name": lName,
        "phone": phone,
        "email": email,
        "image": image,
        "is_phone_verified": isPhoneVerified,
        "email_verified_at": emailVerifiedAt,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "cm_firebase_token": cmFirebaseToken,
        "status": status,
        "order_count": orderCount,
        "login_medium": loginMedium,
        "social_id": socialId,
        "zone_id": zoneId,
        "wallet_balance": walletBalance,
        "loyalty_point": loyaltyPoint,
        "ref_code": refCode,
        "current_language_key": currentLanguageKey,
        "ref_by": refBy,
        "temp_token": tempToken,
        "module_ids": moduleIds,
        "image_full_url": imageFullUrl,
        "storage":
            storage == null ? [] : List<dynamic>.from(storage!.map((x) => x)),
      };
}
