// To parse this JSON data, do
//
//     final searchmodelsuggest = searchmodelsuggestFromJson(jsonString);

import 'dart:convert';

Searchmodelsuggest searchmodelsuggestFromJson(String str) =>
    Searchmodelsuggest.fromJson(json.decode(str));

String searchmodelsuggestToJson(Searchmodelsuggest data) =>
    json.encode(data.toJson());

class Searchmodelsuggest {
  String? limit;
  String? offset;
  List<Item>? items;

  Searchmodelsuggest({
    this.limit,
    this.offset,
    this.items,
  });

  factory Searchmodelsuggest.fromJson(Map<String, dynamic> json) =>
      Searchmodelsuggest(
        limit: json["limit"],
        offset: json["offset"],
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "limit": limit,
        "offset": offset,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
      };
}

class Item {
  int? id;
  String? name;
  String? image;
  dynamic unitType;
  String? imageFullUrl;
  List<dynamic>? imagesFullUrl;
  List<Storage>? storage;
  List<dynamic>? translations;
  dynamic unitId;

  Item({
    this.id,
    this.name,
    this.image,
    this.unitType,
    this.imageFullUrl,
    this.imagesFullUrl,
    this.storage,
    this.translations,
    this.unitId,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: json["id"],
        name: json["name"],
        image: json["image"],
        unitType: json["unit_type"],
        imageFullUrl: json["image_full_url"],
        imagesFullUrl: json["images_full_url"] == null
            ? []
            : List<dynamic>.from(json["images_full_url"]!.map((x) => x)),
        storage: json["storage"] == null
            ? []
            : List<Storage>.from(
                json["storage"]!.map((x) => Storage.fromJson(x))),
        translations: json["translations"] == null
            ? []
            : List<dynamic>.from(json["translations"]!.map((x) => x)),
        unitId: json["unit_id"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "image": image,
        "unit_type": unitType,
        "image_full_url": imageFullUrl,
        "images_full_url": imagesFullUrl == null
            ? []
            : List<dynamic>.from(imagesFullUrl!.map((x) => x)),
        "storage": storage == null
            ? []
            : List<dynamic>.from(storage!.map((x) => x.toJson())),
        "translations": translations == null
            ? []
            : List<dynamic>.from(translations!.map((x) => x)),
        "unit_id": unitId,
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
