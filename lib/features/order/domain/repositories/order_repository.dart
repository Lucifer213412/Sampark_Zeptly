import 'dart:typed_data';

import 'package:get/get_connect/connect.dart';
import 'package:grocery_app/helper/module_helper.dart';
import 'package:image_compression_flutter/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grocery_app/api/api_client.dart';
import 'package:grocery_app/features/order/domain/models/order_cancellation_body.dart';
import 'package:grocery_app/features/order/domain/models/order_details_model.dart';
import 'package:grocery_app/features/order/domain/models/order_model.dart';
import 'package:grocery_app/features/order/domain/models/refund_model.dart';
import 'package:grocery_app/features/order/domain/repositories/order_repository_interface.dart';
import 'package:grocery_app/helper/auth_helper.dart';
import 'package:grocery_app/util/app_constants.dart';
import 'package:grocery_app/common/widgets/custom_snackbar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderRepository implements OrderRepositoryInterface {
  final ApiClient apiClient;
  OrderRepository({required this.apiClient});

  @override
  Future<Response> submitRefundRequest(
      Map<String, String> body, XFile? data) async {
    return apiClient.postMultipartData(
        AppConstants.refundRequestUri, body, [MultipartBody('image[]', data)]);
  }

  @override
  Future<Response> trackOrder(String? orderID, String? guestId,
      {String? contactNumber}) async {
    return await apiClient.getData(
      '${AppConstants.trackUri}$orderID${guestId != null ? '&guest_id=$guestId' : ''}'
      '${contactNumber != null ? '&contact_number=$contactNumber' : ''}',
    );
  }

  @override
  Future<Response> switchToCOD(String? orderID, {String? guestId}) async {
    Map<String, String> data = {'_method': 'put', 'order_id': orderID!};
    if (AuthHelper.isGuestLoggedIn() || guestId != null) {
      data.addAll({'guest_id': guestId ?? AuthHelper.getGuestId()});
    }
    return await apiClient.postData(AppConstants.codSwitchUri, data);
  }

  @override
  Future add(value) {
    throw UnimplementedError();
  }

  @override
  Future delete(int? id) {
    throw UnimplementedError();
  }

  @override
  Future<bool> cancelOrder(String orderID, String? reason,
      {String? guestId}) async {
    bool success = false;
    Map<String, String> data = {
      '_method': 'put',
      'order_id': orderID,
      'reason': reason!
    };
    if (AuthHelper.isGuestLoggedIn() || guestId != null) {
      data.addAll({'guest_id': guestId ?? AuthHelper.getGuestId()});
    }
    Response response =
        await apiClient.postData(AppConstants.orderCancelUri, data);
    if (response.statusCode == 200) {
      success = true;
      showCustomSnackBar(response.body['message'], isError: false);
    }
    return success;
  }

  @override
  Future get(String? id, {String? guestId}) async {
    return await _getOrderDetails(id!, guestId);
  }

  Future<List<OrderDetailsModel>?> _getOrderDetails(
      String orderID, String? guestId) async {
    List<OrderDetailsModel>? orderDetails;
    Response response = await apiClient.getData(
        '${AppConstants.orderDetailsUri}$orderID${guestId != null ? '&guest_id=$guestId' : ''}');
    if (response.statusCode == 200) {
      orderDetails = [];
      response.body.forEach((orderDetail) =>
          orderDetails!.add(OrderDetailsModel.fromJson(orderDetail)));
    }
    return orderDetails;
  }

  @override
  Future getList(
      {int? offset,
      bool isRunningOrder = false,
      bool isHistoryOrder = false,
      bool isCancelReasons = false,
      bool isRefundReasons = false,
      bool fromDashboard = false}) async {
    if (isRunningOrder) {
      return await _getRunningOrderList(offset!, fromDashboard);
    } else if (isHistoryOrder) {
      return await _getHistoryOrderList(offset!);
    } else if (isCancelReasons) {
      return await _getCancelReasons();
    } else if (isRefundReasons) {
      return await _getRefundReasons();
    }
  }

  Future<PaginatedOrderModel?> _getRunningOrderList(
      int offset, bool fromDashboard) async {
    PaginatedOrderModel? runningOrderModel;
    Response response = await apiClient.getData(
        '${AppConstants.runningOrderListUri}?offset=$offset&limit=${fromDashboard ? 50 : 10}');
    if (response.statusCode == 200) {
      runningOrderModel = PaginatedOrderModel.fromJson(response.body);
    }
    return runningOrderModel;
  }

  Future<PaginatedOrderModel?> _getHistoryOrderList(int offset) async {
    PaginatedOrderModel? historyOrderModel;
    Response response = await apiClient
        .getData('${AppConstants.historyOrderListUri}?offset=$offset&limit=10');
    if (response.statusCode == 200) {
      historyOrderModel = PaginatedOrderModel.fromJson(response.body);
    }
    return historyOrderModel;
  }

  Future<List<CancellationData>?> _getCancelReasons() async {
    List<CancellationData>? orderCancelReasons;
    Response response = await apiClient.getData(
        '${AppConstants.orderCancellationUri}?offset=1&limit=30&type=customer');
    if (response.statusCode == 200) {
      OrderCancellationBody orderCancellationBody =
          OrderCancellationBody.fromJson(response.body);
      orderCancelReasons = [];
      for (var element in orderCancellationBody.reasons!) {
        orderCancelReasons.add(element);
      }
    }
    return orderCancelReasons;
  }

  Future<List<String?>?> _getRefundReasons() async {
    List<String?>? refundReasons;
    Response response = await apiClient.getData(AppConstants.refundReasonUri);
    if (response.statusCode == 200) {
      RefundModel refundModel = RefundModel.fromJson(response.body);
      refundReasons = [];
      refundReasons.insert(0, 'select_an_option');
      for (var element in refundModel.refundReasons!) {
        refundReasons.add(element.reason);
      }
    }
    return refundReasons;
  }

  @override
  Future update(Map<String, dynamic> body, int? id) {
    throw UnimplementedError();
  }

  @override
  Future<List<Map<String, String>>> uploadRefundImage(XFile image) async {
    // Compress the image to ensure it's under 500 KB
    Uint8List? compressedImageBytes =
        await compressImageToLimit(image, 500 * 1024);

    if (compressedImageBytes == null) {
      throw Exception('Image could not be compressed to under 500 KB');
    }

    // Create a new XFile with the compressed image
    XFile compressedImage =
        XFile.fromData(compressedImageBytes, name: image.name);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map<String, String>? header = {
      'Content-Type': 'application/json; charset=UTF-8',
      AppConstants.localizationKey: AppConstants.languages[0].languageCode!,
      AppConstants.moduleId: '${ModuleHelper.getCacheModule()?.id}',
      'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}'
    };

    // Upload the compressed image using your API client
    Response response = await apiClient.postMultipartData(
        AppConstants.refundImageUploadUri,
        {},
        [MultipartBody('image[]', compressedImage)],
        headers: header);

    if (response.statusCode == 200) {
      return List<Map<String, String>>.from(response.body);
    } else {
      throw Exception('Failed to upload image');
    }
  }

// Helper function to compress image iteratively
  Future<Uint8List?> compressImageToLimit(
      XFile image, int maxSizeInBytes) async {
    int quality = 90; // Start with high quality
    Uint8List? result;

    do {
      result = await FlutterImageCompress.compressWithFile(
        image.path,
        quality: quality,
      );

      if (result == null) break; // In case of an error

      quality -= 10; // Decrease quality step by step
    } while (result.lengthInBytes > maxSizeInBytes && quality > 10);

    return result!.lengthInBytes <= maxSizeInBytes ? result : null;
  }

  @override
  Future<void> submitPartialRefundRequest(Map<String, dynamic> body) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map<String, String>? header = {
      'Content-Type': 'application/json; charset=UTF-8',
      AppConstants.localizationKey: AppConstants.languages[0].languageCode!,
      AppConstants.moduleId: '${ModuleHelper.getCacheModule()?.id}',
      'Authorization': 'Bearer ${prefs.getString(AppConstants.token)}'
    };
    Response response = await apiClient
        .postData(AppConstants.refundItemUri, body, headers: header);
    if (response.statusCode != 200) {
      throw Exception('Failed to submit refund request');
    }
  }
}
