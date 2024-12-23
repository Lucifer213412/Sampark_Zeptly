// To parse this JSON data, do
//
//     final homesocietymarkets = homesocietymarketsFromJson(jsonString);

import 'dart:convert';

List<Homesocietymarkets> homesocietymarketsFromJson(String str) =>
    List<Homesocietymarkets>.from(
        json.decode(str).map((x) => Homesocietymarkets.fromJson(x)));

String homesocietymarketsToJson(List<Homesocietymarkets> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Homesocietymarkets {
  int? id;
  String? name;
  String? latitude;
  String? longitude;
  int? zoneId;
  String? country;
  String? state;
  String? city;
  String? pinCode;
  String? address;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? typeOfPlace;
  int? isOutsideAllowed;
  double? distance;

  Homesocietymarkets({
    this.id,
    this.name,
    this.latitude,
    this.longitude,
    this.zoneId,
    this.country,
    this.state,
    this.city,
    this.pinCode,
    this.address,
    this.createdAt,
    this.updatedAt,
    this.typeOfPlace,
    this.isOutsideAllowed,
    this.distance,
  });

  factory Homesocietymarkets.fromJson(Map<String, dynamic> json) =>
      Homesocietymarkets(
        id: json["id"],
        name: json["name"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        zoneId: json["zone_id"],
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
        typeOfPlace: json["type_of_place"],
        isOutsideAllowed: json["is_outside_allowed"],
        distance: json["distance"]?.toDouble(),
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
        "type_of_place": typeOfPlace,
        "is_outside_allowed": isOutsideAllowed,
        "distance": distance,
      };
}
