// To parse this JSON data, do
//
//     final barcodemodelsdetails = barcodemodelsdetailsFromJson(jsonString);

import 'dart:convert';

Barcodemodelsdetails barcodemodelsdetailsFromJson(String str) =>
    Barcodemodelsdetails.fromJson(json.decode(str));

String barcodemodelsdetailsToJson(Barcodemodelsdetails data) =>
    json.encode(data.toJson());

class Barcodemodelsdetails {
  bool? success;
  Item? product;

  Barcodemodelsdetails({
    this.success,
    this.product,
  });

  factory Barcodemodelsdetails.fromJson(Map<String, dynamic> json) =>
      Barcodemodelsdetails(
        success: json["success"],
        product:
            json["product"] == null ? null : Item.fromJson(json["product"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "product": product?.toJson(),
      };
}

class Item {
  int? id;
  String? name;
  String? description;
  String? image;
  int? categoryId;
  String? categoryIds;
  String? variations;
  String? addOns;
  String? attributes;
  String? choiceOptions;
  double? price;
  int? tax;
  String? taxType;
  int? discount;
  String? discountType;
  String? availableTimeStarts;
  String? availableTimeEnds;
  int? veg;
  int? status;
  int? storeId;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? orderCount;
  int? avgRating;
  int? ratingCount;
  String? rating;
  int? moduleId;
  int? stock;
  UnitId? unitId;
  List<dynamic>? images;
  String? foodVariations;
  String? slug;
  int? recommended;
  int? organic;
  dynamic maximumCartQuantity;
  String? availableDateStarts;

  int? isApproved;
  int? isHalal;
  int? barcode;
  String? tags;
  int? lowStock;
  int? hsncode;
  dynamic lotNo;
  dynamic lotDate;
  dynamic mfgDate;
  dynamic expiryDate;
  String? availableFor;
  List<String>? availableUnit;
  String? weight;
  String? unitType;
  String? imageFullUrl;
  List<dynamic>? imagesFullUrl;
  List<Storage>? storage;
  List<Translation>? translations;

  Item({
    this.id,
    this.name,
    this.description,
    this.image,
    this.categoryId,
    this.categoryIds,
    this.variations,
    this.addOns,
    this.attributes,
    this.choiceOptions,
    this.price,
    this.tax,
    this.taxType,
    this.discount,
    this.discountType,
    this.availableTimeStarts,
    this.availableTimeEnds,
    this.veg,
    this.status,
    this.storeId,
    this.availableDateStarts,
    this.createdAt,
    this.updatedAt,
    this.orderCount,
    this.avgRating,
    this.ratingCount,
    this.rating,
    this.moduleId,
    this.stock,
    this.unitId,
    this.images,
    this.foodVariations,
    this.slug,
    this.recommended,
    this.organic,
    this.maximumCartQuantity,
    this.isApproved,
    this.isHalal,
    this.barcode,
    this.tags,
    this.lowStock,
    this.hsncode,
    this.lotNo,
    this.lotDate,
    this.mfgDate,
    this.expiryDate,
    this.availableFor,
    this.availableUnit,
    this.weight,
    this.unitType,
    this.imageFullUrl,
    this.imagesFullUrl,
    this.storage,
    this.translations,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        image: json["image"],
        categoryId: json["category_id"],
        categoryIds: json["category_ids"],
        variations: json["variations"],
        addOns: json["add_ons"],
        attributes: json["attributes"],
        choiceOptions: json["choice_options"],
        price: json["price"]?.toDouble(),
        tax: json["tax"],
        taxType: json["tax_type"],
        discount: json["discount"],
        availableDateStarts: json['available_date_starts'],
        discountType: json["discount_type"],
        availableTimeStarts: json["available_time_starts"],
        availableTimeEnds: json["available_time_ends"],
        veg: json["veg"],
        status: json["status"],
        storeId: json["store_id"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        orderCount: json["order_count"],
        avgRating: json["avg_rating"],
        ratingCount: json["rating_count"],
        rating: json["rating"],
        moduleId: json["module_id"],
        stock: json["stock"],
        unitId:
            json["unit_id"] == null ? null : UnitId.fromJson(json["unit_id"]),
        images: json["images"] == null
            ? []
            : List<dynamic>.from(json["images"]!.map((x) => x)),
        foodVariations: json["food_variations"],
        slug: json["slug"],
        recommended: json["recommended"],
        organic: json["organic"],
        maximumCartQuantity: json["maximum_cart_quantity"],
        isApproved: json["is_approved"],
        isHalal: json["is_halal"],
        barcode: json["barcode"],
        tags: json["tags"],
        lowStock: json["low_stock"],
        hsncode: json["hsncode"],
        lotNo: json["lot_no"],
        lotDate: json["lot_date"],
        mfgDate: json["mfg_date"],
        expiryDate: json["expiry_date"],
        availableFor: json["available_for"],
        availableUnit: json["available_unit"] == null
            ? []
            : List<String>.from(json["available_unit"]!.map((x) => x)),
        weight: json["weight"],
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
            : List<Translation>.from(
                json["translations"]!.map((x) => Translation.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "image": image,
        "category_id": categoryId,
        "category_ids": categoryIds,
        "variations": variations,
        "add_ons": addOns,
        "attributes": attributes,
        "choice_options": choiceOptions,
        "price": price,
        "tax": tax,
        'available_date_starts': availableDateStarts,
        "tax_type": taxType,
        "discount": discount,
        "discount_type": discountType,
        "available_time_starts": availableTimeStarts,
        "available_time_ends": availableTimeEnds,
        "veg": veg,
        "status": status,
        "store_id": storeId,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "order_count": orderCount,
        "avg_rating": avgRating,
        "rating_count": ratingCount,
        "rating": rating,
        "module_id": moduleId,
        "stock": stock,
        "unit_id": unitId?.toJson(),
        "images":
            images == null ? [] : List<dynamic>.from(images!.map((x) => x)),
        "food_variations": foodVariations,
        "slug": slug,
        "recommended": recommended,
        "organic": organic,
        "maximum_cart_quantity": maximumCartQuantity,
        "is_approved": isApproved,
        "is_halal": isHalal,
        "barcode": barcode,
        "tags": tags,
        "low_stock": lowStock,
        "hsncode": hsncode,
        "lot_no": lotNo,
        "lot_date": lotDate,
        "mfg_date": mfgDate,
        "expiry_date": expiryDate,
        "available_for": availableFor,
        "available_unit": availableUnit == null
            ? []
            : List<dynamic>.from(availableUnit!.map((x) => x)),
        "weight": weight,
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

class UnitId {
  int? id;
  String? unit;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<dynamic>? translations;

  UnitId({
    this.id,
    this.unit,
    this.createdAt,
    this.updatedAt,
    this.translations,
  });

  factory UnitId.fromJson(Map<String, dynamic> json) => UnitId(
        id: json["id"],
        unit: json["unit"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        translations: json["translations"] == null
            ? []
            : List<dynamic>.from(json["translations"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "unit": unit,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "translations": translations == null
            ? []
            : List<dynamic>.from(translations!.map((x) => x)),
      };
}
