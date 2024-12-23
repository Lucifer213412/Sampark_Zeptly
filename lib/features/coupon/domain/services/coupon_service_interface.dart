import 'package:zapitly_store_at_door/features/coupon/domain/models/coupon_model.dart';

abstract class CouponServiceInterface {
  Future<List<CouponModel>?> getCouponList();
  Future<List<CouponModel>?> getTaxiCouponList();
  Future<CouponModel?> applyCoupon(String couponCode, int? storeID);
  Future<CouponModel?> applyTaxiCoupon(String couponCode, int? providerId);
}
