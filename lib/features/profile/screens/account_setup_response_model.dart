// To parse this JSON data, do
//
//     final accountsetupinformation = accountsetupinformationFromJson(jsonString);

import 'dart:convert';

Accountsetupinformation accountsetupinformationFromJson(String str) =>
    Accountsetupinformation.fromJson(json.decode(str));

String accountsetupinformationToJson(Accountsetupinformation data) =>
    json.encode(data.toJson());

class Accountsetupinformation {
  String? message;
  Data? data;

  Accountsetupinformation({
    this.message,
    this.data,
  });

  factory Accountsetupinformation.fromJson(Map<String, dynamic> json) =>
      Accountsetupinformation(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  int? id;
  int? userId;
  String? name;
  String? email;
  String? businessType;
  String? businessName;
  String? latitude;
  String? longitude;
  String? address;
  String? pincode;
  String? floor;
  String? landmark;
  String? panNumber;
  String? legalEntityName;
  String? dob;
  String? gstImage;
  String? gstNumber;
  String? cinNumber;
  String? status;
  dynamic deletedAt;
  dynamic createdAt;
  DateTime? updatedAt;
  String? gstImageFullUrl;

  Data({
    this.id,
    this.userId,
    this.name,
    this.email,
    this.businessType,
    this.businessName,
    this.latitude,
    this.longitude,
    this.address,
    this.pincode,
    this.floor,
    this.landmark,
    this.panNumber,
    this.legalEntityName,
    this.dob,
    this.gstImage,
    this.gstNumber,
    this.cinNumber,
    this.status,
    this.deletedAt,
    this.createdAt,
    this.updatedAt,
    this.gstImageFullUrl,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        userId: json["user_id"],
        name: json["name"],
        email: json["email"],
        businessType: json["business_type"],
        businessName: json["business_name"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        address: json["address"],
        pincode: json["pincode"],
        floor: json["floor"],
        landmark: json["landmark"],
        panNumber: json["pan_number"],
        legalEntityName: json["legal_entity_name"],
        dob: json["dob"],
        gstImage: json["gst_image"],
        gstNumber: json["gst_number"],
        cinNumber: json["cin_number"],
        status: json["status"],
        deletedAt: json["deleted_at"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        gstImageFullUrl: json["gst_image_full_url"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "name": name,
        "email": email,
        "business_type": businessType,
        "business_name": businessName,
        "latitude": latitude,
        "longitude": longitude,
        "address": address,
        "pincode": pincode,
        "floor": floor,
        "landmark": landmark,
        "pan_number": panNumber,
        "legal_entity_name": legalEntityName,
        "dob": dob,
        "gst_image": gstImage,
        "gst_number": gstNumber,
        "cin_number": cinNumber,
        "status": status,
        "deleted_at": deletedAt,
        "created_at": createdAt,
        "updated_at": updatedAt?.toIso8601String(),
        "gst_image_full_url": gstImageFullUrl,
      };
}
