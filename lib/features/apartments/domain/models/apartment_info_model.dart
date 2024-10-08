// To parse this JSON data, do
//
//     final apartmentInfo = apartmentInfoFromJson(jsonString);

import 'dart:convert';

List<ApartmentInfo> apartmentInfoFromJson(String str) =>
    List<ApartmentInfo>.from(
        json.decode(str).map((x) => ApartmentInfo.fromJson(x)));

String apartmentInfoToJson(List<ApartmentInfo> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ApartmentInfo {
  int id;
  String name;
  String latitude;
  String longitude;
  int? zoneId;
  String? country;
  String? state;
  String? city;
  String? pinCode;
  String? address;
  DateTime? createdAt;
  DateTime? updatedAt;

  ApartmentInfo({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.zoneId,
    required this.country,
    required this.state,
    required this.city,
    required this.pinCode,
    required this.address,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ApartmentInfo.fromJson(Map<String, dynamic> json) => ApartmentInfo(
        id: json["id"],
        name: json["name"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        zoneId: json["zone_id"] ?? 1,
        country: json["country"],
        state: json["state"],
        city: json["city"],
        pinCode: json["pin_code"],
        address: json["address"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "latitude": latitude,
        "longitude": longitude,
        "zone_id": zoneId,
        "country": country,
        "state": state,
        "city": city,
        "pin_code": pinCode,
        "address": address,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}
