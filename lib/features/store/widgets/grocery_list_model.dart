import 'dart:convert';

class GroceryListModel {
  List<GroceryItemModel> orders;

  GroceryListModel({required this.orders});

  factory GroceryListModel.fromJson(Map<String, dynamic> json) {
    return GroceryListModel(
      orders: List<GroceryItemModel>.from(
          json['orders'].map((x) => GroceryItemModel.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orders': orders.map((x) => x.toJson()).toList(),
    };
  }
}

class GroceryItemModel {
  String itemName;
  String qty;
  String remark;
  String storeId;

  GroceryItemModel({
    required this.itemName,
    required this.qty,
    required this.remark,
    required this.storeId,
  });

  factory GroceryItemModel.fromJson(Map<String, dynamic> json) {
    return GroceryItemModel(
      itemName: json['item_name'],
      qty: json['qty'],
      remark: json['remark'],
      storeId: json['store_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_name': itemName,
      'qty': qty,
      'remark': remark,
      'store_id': storeId,
    };
  }
}
