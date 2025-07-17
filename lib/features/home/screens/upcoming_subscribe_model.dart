// To parse this JSON data, do
//
//     final upcomingsubsciptionModel = upcomingsubsciptionModelFromJson(jsonString);

import 'dart:convert';

List<UpcomingsubsciptionModel> upcomingsubsciptionModelFromJson(String str) =>
    List<UpcomingsubsciptionModel>.from(
        json.decode(str).map((x) => UpcomingsubsciptionModel.fromJson(x)));

String upcomingsubsciptionModelToJson(List<UpcomingsubsciptionModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class UpcomingsubsciptionModel {
  var id;
  var subscriptionId;
  var userId;
  var moduleId;
  var storeId;
  var itemId;
  double? price;
  var quantity;
  var orderDate;
  var createdAt;
  var updatedAt;
  Item? item;

  UpcomingsubsciptionModel({
    this.id,
    this.subscriptionId,
    this.userId,
    this.moduleId,
    this.storeId,
    this.itemId,
    this.price,
    this.quantity,
    this.orderDate,
    this.createdAt,
    this.updatedAt,
    this.item,
  });

  factory UpcomingsubsciptionModel.fromJson(Map<String, dynamic> json) =>
      UpcomingsubsciptionModel(
        id: json["id"],
        subscriptionId: json["subscription_id"],
        userId: json["user_id"],
        moduleId: json["module_id"],
        storeId: json["store_id"],
        itemId: json["item_id"],
        price: json["price"]?.toDouble(),
        quantity: json["quantity"],
        orderDate: json["order_date"],
        // == null ? null : DateTime.parse(json["order_date"]),
        createdAt: json["created_at"],
        //  == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"],
        // == null ? null : DateTime.parse(json["updated_at"]),
        item: json["item"] == null ? null : Item.fromJson(json["item"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "subscription_id": subscriptionId,
        "user_id": userId,
        "module_id": moduleId,
        "store_id": storeId,
        "item_id": itemId,
        "price": price,
        "quantity": quantity,
        "order_date":
            "${orderDate!.year.toString().padLeft(4, '0')}-${orderDate!.month.toString().padLeft(2, '0')}-${orderDate!.day.toString().padLeft(2, '0')}",
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "item": item?.toJson(),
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
  String? rating;
  var moduleId;
  var stock;
  dynamic unitId;
  List<dynamic>? images;
  String? foodVariations;
  String? slug;
  var recommended;
  var organic;
  dynamic maximumCartQuantity;
  var isApproved;
  var isHalal;
  var barcode;
  dynamic hsncode;
  dynamic unitType;
  String? imageFullUrl;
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
        createdAt: json["created_at"],
        // == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"],
        // == null ? null : DateTime.parse(json["updated_at"]),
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
        createdAt: json["created_at"],
        // == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"],
        //  == null ? null : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "data_type": dataType,
        "data_id": dataId,
        "key": key,
        "value": value,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
}
