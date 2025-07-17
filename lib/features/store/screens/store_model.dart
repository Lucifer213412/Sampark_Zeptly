// To parse this JSON data, do
//
//     final searchingmodel = searchingmodelFromJson(jsonString);

import 'dart:convert';

Searchingmodel searchingmodelFromJson(String str) =>
    Searchingmodel.fromJson(json.decode(str));

String searchingmodelToJson(Searchingmodel data) => json.encode(data.toJson());

class Searchingmodel {
  var totalSize;
  var limit;
  var offset;
  List<Product>? products;

  Searchingmodel({
    this.totalSize,
    this.limit,
    this.offset,
    this.products,
  });

  factory Searchingmodel.fromJson(Map<String, dynamic> json) => Searchingmodel(
        totalSize: json["total_size"],
        limit: json["limit"],
        offset: json["offset"],
        products: json["products"] == null
            ? []
            : List<Product>.from(
                json["products"]!.map((x) => Product.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "total_size": totalSize,
        "limit": limit,
        "offset": offset,
        "products": products == null
            ? []
            : List<dynamic>.from(products!.map((x) => x.toJson())),
      };
}

class Product {
  String? name;

  Product({
    // this.id,
    this.name,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        // id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        // "id": id,
        "name": name,
      };
}

class CategoryId {
  int? id;
  int? position;
  String? name;

  CategoryId({
    this.id,
    this.position,
    this.name,
  });

  factory CategoryId.fromJson(Map<String, dynamic> json) => CategoryId(
        id: json["id"],
        position: json["position"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "position": position,
        "name": name,
      };
}
