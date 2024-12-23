// To parse this JSON data, do
//
//     final locationmodel = locationmodelFromJson(jsondynamic);

import 'dart:convert';

List<Locationmodel> locationmodelFromJson(dynamic str) =>
    List<Locationmodel>.from(
        json.decode(str).map((x) => Locationmodel.fromJson(x)));

dynamic locationmodelToJson(List<Locationmodel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Locationmodel {
  dynamic id;
  dynamic name;
  dynamic latitude;
  dynamic longitude;
  dynamic zoneId;
  dynamic country;
  dynamic state;
  dynamic city;
  dynamic pinCode;
  dynamic address;
  dynamic createdAt;
  dynamic updatedAt;
  dynamic distance;

  Locationmodel({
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
    this.distance,
  });

  factory Locationmodel.fromJson(Map<dynamic, dynamic> json) => Locationmodel(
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
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        distance: json["distance"]?.toDouble(),
      );

  Map<dynamic, dynamic> toJson() => {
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
        "created_at": createdAt,
        "updated_at": updatedAt,
        "distance": distance,
      };
}
