// To parse this JSON data, do
//
//     final userallsubscriptiondetails = userallsubscriptiondetailsFromJson(jsonString);

import 'dart:convert';

Userallsubscriptiondetails userallsubscriptiondetailsFromJson(String str) =>
    Userallsubscriptiondetails.fromJson(json.decode(str));

String userallsubscriptiondetailsToJson(Userallsubscriptiondetails data) =>
    json.encode(data.toJson());

class Userallsubscriptiondetails {
  var id;
  var userId;
  var moduleId;
  var storeId;
  var startDate;
  String? frequency;
  var itemId;
  String? status;
  String? address;
  String? pincode;
  var createdAt;
  var updatedAt;
  Item? item;
  List<Detail>? details;
  List<dynamic>? orders;

  Userallsubscriptiondetails({
    this.id,
    this.userId,
    this.moduleId,
    this.storeId,
    this.startDate,
    this.frequency,
    this.itemId,
    this.status,
    this.address,
    this.pincode,
    this.createdAt,
    this.updatedAt,
    this.item,
    this.details,
    this.orders,
  });

  factory Userallsubscriptiondetails.fromJson(Map<String, dynamic> json) =>
      Userallsubscriptiondetails(
        id: json["id"],
        userId: json["user_id"],
        moduleId: json["module_id"],
        storeId: json["store_id"],
        startDate: json["start_date"] == null
            ? null
            : DateTime.parse(json["start_date"]),
        frequency: json["frequency"],
        itemId: json["item_id"],
        status: json["status"],
        address: json["address"],
        pincode: json["pincode"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        item: json["item"] == null ? null : Item.fromJson(json["item"]),
        details: json["details"] == null
            ? []
            : List<Detail>.from(
                json["details"]!.map((x) => Detail.fromJson(x))),
        orders: json["orders"] == null
            ? []
            : List<dynamic>.from(json["orders"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "module_id": moduleId,
        "store_id": storeId,
        "start_date":
            "${startDate!.year.toString().padLeft(4, '0')}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}",
        "frequency": frequency,
        "item_id": itemId,
        "status": status,
        "address": address,
        "pincode": pincode,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "item": item?.toJson(),
        "details": details == null
            ? []
            : List<dynamic>.from(details!.map((x) => x.toJson())),
        "orders":
            orders == null ? [] : List<dynamic>.from(orders!.map((x) => x)),
      };
}

class Detail {
  var id;
  var subscriptionId;
  String? day;
  dynamic date;
  var quantity;
  var createdAt;
  var updatedAt;

  Detail({
    this.id,
    this.subscriptionId,
    this.day,
    this.date,
    this.quantity,
    this.createdAt,
    this.updatedAt,
  });

  factory Detail.fromJson(Map<String, dynamic> json) => Detail(
        id: json["id"],
        subscriptionId: json["subscription_id"],
        day: json["day"],
        date: json["date"],
        quantity: json["quantity"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "subscription_id": subscriptionId,
        "day": day,
        "date": date,
        "quantity": quantity,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}

class Item {
  var id;
  String? name;
  String? description;
  String? image;
  var categoryId;
  String? categoryIds;
  String? variations;
  String? addOns;
  String? attributes;
  String? choiceOptions;
  var price;
  var tax;
  String? taxType;
  double? discount;
  String? discountType;
  String? availableTimeStarts;
  String? availableTimeEnds;
  var veg;
  var status;
  var storeId;
  var createdAt;
  var updatedAt;
  var orderCount;
  var avgRating;
  var ratingCount;
  dynamic rating;
  var moduleId;
  var stock;
  dynamic unitId;
  List<dynamic>? images;
  String? foodVariations;
  dynamic slug;
  var recommended;
  var organic;
  dynamic maximumCartQuantity;
  var isApproved;
  var isHalal;
  var barcode;
  dynamic hsncode;
  dynamic unitType;
  dynamic imageFullUrl;
  List<dynamic>? imagesFullUrl;
  List<Storage>? storage;
  List<dynamic>? translations;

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
    this.hsncode,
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
        price: json["price"],
        tax: json["tax"],
        taxType: json["tax_type"],
        discount: json["discount"]?.toDouble(),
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
        unitId: json["unit_id"],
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
        hsncode: json["hsncode"],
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
        "unit_id": unitId,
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
        "hsncode": hsncode,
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
      };
}

class Storage {
  var id;
  String? dataType;
  String? dataId;
  String? key;
  String? value;
  var createdAt;
  var updatedAt;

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
