import 'dart:convert';
import 'dart:developer';
// Get.find<ItemController>()
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:lottie/lottie.dart';
import 'package:http/http.dart' as http;
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:zapitly_store_at_door/common/widgets/cart_snackbar.dart';
import 'package:zapitly_store_at_door/common/widgets/confirmation_dialog.dart';
import 'package:zapitly_store_at_door/features/cart/controllers/cart_controller.dart';
import 'package:zapitly_store_at_door/features/cart/domain/models/cart_model.dart';
import 'package:zapitly_store_at_door/features/checkout/domain/models/place_order_body_model.dart';
import 'package:zapitly_store_at_door/features/checkout/screens/checkout_screen.dart';
import 'package:zapitly_store_at_door/features/checkout/widgets/coupon_models.dart';
import 'package:zapitly_store_at_door/features/home/screens/bar_code_model.dart';
import 'package:zapitly_store_at_door/features/home/screens/bar_code_model.dart';
import 'package:zapitly_store_at_door/features/item/controllers/item_controller.dart';
import 'package:zapitly_store_at_door/features/item/domain/models/item_model.dart';
import 'package:zapitly_store_at_door/features/item/widgets/details_app_bar_widget.dart';
import 'package:zapitly_store_at_door/features/splash/controllers/splash_controller.dart';
import 'package:zapitly_store_at_door/helper/price_converter.dart';
import 'package:zapitly_store_at_door/helper/route_helper.dart';
import 'package:zapitly_store_at_door/util/app_constants.dart';
import 'package:zapitly_store_at_door/util/dimensions.dart';
import 'package:zapitly_store_at_door/util/images.dart';
import 'package:zapitly_store_at_door/util/styles.dart';

import '../../item/domain/models/item_model.dart' as itemModel;

class Barcodeui extends StatefulWidget {
  const Barcodeui({super.key});

  @override
  State<Barcodeui> createState() => _BarcodeuiState();
}

class _BarcodeuiState extends State<Barcodeui> {
  final GlobalKey<DetailsAppBarWidgetState> _key = GlobalKey();
  int? cartId;
  void getcartidfun() async {
    cartId = await Get.find<CartController>()
        .getCartId(Get.find<ItemController>().cartIndex);
    log("the cart id is the ${cartId}");
  }

  @override
  void initState() {
    super.initState();
    getcartidfun();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fa),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff6ee7b7), Color(0xff3b82f6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          "Scan Code",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: GetBuilder<CartController>(builder: (cartController) {
        return GetBuilder<ItemController>(builder: (itemController) {
          double _getItemDetailsDiscountPrice({required CartModel cart}) {
            double discountedPrice = 0;

            double? discount = cart.item!.storeDiscount == 0
                ? cart.item!.discount!
                : cart.item!.storeDiscount!;
            String? discountType = (cart.item!.storeDiscount == 0)
                ? cart.item!.discountType
                : 'percent';
            String variationType =
                cart.variation != null && cart.variation!.isNotEmpty
                    ? cart.variation![0].type!
                    : '';

            if (cart.variation != null && cart.variation!.isNotEmpty) {
              for (Variation variation in cart.item!.variations!) {
                if (variation.type == variationType) {
                  discountedPrice = (PriceConverter.convertWithDiscount(
                          variation.afterdiscountpackprize.toDouble()!!,
                          discount,
                          discountType)! *
                      cart.quantity!);
                  break;
                }
              }
            } else {
              discountedPrice = (PriceConverter.convertWithDiscount(
                      cart.item!.price!, discount, discountType)! *
                  cart.quantity!);
            }

            return discountedPrice;
          }

          String _scanResult = 'Not scan yet';
          Barcodemodelsdetails? couponModel;
          int? stock = 0;

          OnlineCart cart;
          CartModel? cartModel;

          double priceWithAddons = 0;

          List<AddOns> addOnsList = [];

          List<int?> _getSelectedAddonIds({required List<AddOn> addOnIdList}) {
            return addOnIdList.map((addOn) => addOn.id).toList();
          }

          List<int?> _getSelectedAddonQtnList(
              {required List<AddOn> addOnIdList}) {
            return addOnIdList.map((addOn) => addOn.quantity).toList();
          }

          cartId = Get.find<CartController>()
              .getCartId(Get.find<ItemController>().cartIndex);

          void _showBottomBar({
            Barcodemodelsdetails? couponModel,
            required String name,
            var price,
            required String description,
            required String imageUrl,
          }) async {
            Variation? variation;
            String variationType = '';
            List<AddOn> addOnIdList = [];
            List<AddOns> addOnsList = [];
            if (itemController.item != null &&
                itemController.variationIndex != null) {
              List<String> variationList = [];
              for (int index = 0;
                  index < itemController.item!.choiceOptions!.length;
                  index++) {
                variationList.add(itemController.item!.choiceOptions![index]
                    .options![itemController.variationIndex![index]]
                    .replaceAll(' ', ''));
              }
              variationType = '';
              bool isFirst = true;
              for (var variation in variationList) {
                if (isFirst) {
                  variationType = '$variationType$variation';
                  isFirst = false;
                } else {
                  variationType = '$variationType-$variation';
                }
              }

              double? price = itemController.item!.price;
              variation;
              stock = itemController.item!.stock ?? 0;
              for (Variation v in itemController.item!.variations!) {
                if (v.type == variationType) {
                  price = v.price;
                  variation = v;
                  stock = v.stock;
                  break;
                }
              }

              double? discount =
                  (itemController.item!.availableDateStarts != null ||
                          itemController.item!.storeDiscount == 0)
                      ? itemController.item!.discount
                      : itemController.item!.storeDiscount;
              String? discountType =
                  (itemController.item!.availableDateStarts != null ||
                          itemController.item!.storeDiscount == 0)
                      ? itemController.item!.discountType
                      : 'percent';
              double priceWithDiscount = PriceConverter.convertWithDiscount(
                  price, discount, discountType)!;
              double priceWithQuantity =
                  priceWithDiscount * itemController.quantity!;
              double addonsCost = 0;
              for (int index = 0;
                  index < itemController.item!.addOns!.length;
                  index++) {
                if (itemController.addOnActiveList[index]) {
                  addonsCost = addonsCost +
                      (itemController.item!.addOns![index].price! *
                          itemController.addOnQtyList[index]!);
                  addOnIdList.add(AddOn(
                      id: itemController.item!.addOns![index].id,
                      quantity: itemController.addOnQtyList[index]));
                  addOnsList.add(itemController.item!.addOns![index]);
                }
              }
              log("behrod ki hiri ${itemController.cartIndex}");
              cartModel = CartModel(
                  null,
                  price,
                  priceWithDiscount,
                  variation != null ? [variation] : [],
                  [],
                  (price! -
                      PriceConverter.convertWithDiscount(
                          price, discount, discountType)!),
                  itemController.quantity,
                  addOnIdList,
                  addOnsList,
                  itemController.item!.availableDateStarts != null,
                  stock,
                  itemController.item,
                  itemController.item?.quantityLimit);

              List<int?> listOfAddOnId =
                  _getSelectedAddonIds(addOnIdList: addOnIdList);
              List<int?> listOfAddOnQty =
                  _getSelectedAddonQtnList(addOnIdList: addOnIdList);
              cartId = Get.find<CartController>()
                  .getCartId(Get.find<ItemController>().cartIndex);
              cart = OnlineCart(
                  cartId,
                  couponModel?.product?.id ?? 0,
                  null,
                  priceWithDiscount.toString(),
                  '',
                  variation != null ? [variation] : [],
                  null,
                  itemController.cartIndex != -1
                      ? cartController
                          .cartList[itemController.cartIndex].quantity
                      : itemController.quantity,
                  listOfAddOnId,
                  addOnsList,
                  listOfAddOnQty,
                  'Item');
              priceWithAddons = priceWithQuantity +
                  (Get.find<SplashController>()
                          .configModel!
                          .moduleConfig!
                          .module!
                          .addOn!
                      ? addonsCost
                      : 0);
            }
            log('Error: Item is  one one ${couponModel!.product!.id}');

            log('Error: Item is null ${itemController.cartIndex}');

            itemModel.Item newItem = itemModel.Item(
              id: couponModel?.product?.id,
              name: couponModel?.product?.name,
              weightz: couponModel?.product?.weight,
              description: couponModel?.product?.description,
              imageFullUrl: couponModel?.product?.imageFullUrl ??
                  couponModel?.product?.image,
              imagesFullUrl:
                  couponModel?.product?.imagesFullUrl?.cast<String>(),
              availableUnit: couponModel?.product?.availableUnit,
              categoryId: couponModel?.product?.categoryId,
              price: couponModel?.product?.price,
              tax: couponModel?.product?.tax?.toDouble(),
              discount: couponModel?.product?.discount?.toDouble(),
              discountType: couponModel?.product?.discountType,
              availableTimeStarts: couponModel?.product?.availableTimeStarts,
              availableTimeEnds: couponModel?.product?.availableTimeEnds,
              storeId: couponModel?.product?.storeId,
              avgRating: couponModel?.product?.avgRating?.toDouble(),
              ratingCount: couponModel?.product?.ratingCount,
              veg: couponModel?.product?.veg,
              moduleId: couponModel?.product?.moduleId,
              stock: couponModel?.product?.stock,
              unitType: couponModel?.product?.unitType,
              organic: couponModel?.product?.organic,
              quantityLimit: couponModel?.product?.maximumCartQuantity is int
                  ? couponModel?.product?.maximumCartQuantity
                  : int.tryParse(
                      couponModel?.product?.maximumCartQuantity?.toString() ??
                          ''),
              isHalalItem: couponModel?.product?.isHalal == 1,
            );

            itemController.cartIndex = Get.find<CartController>().isExistInCart(
                couponModel?.product?.id, variationType ?? "", false, null);
            log("rao sabh ka balak ${itemController.cartIndex}  ustaad ${cartId}");

            cartModel = CartModel(
                null,
                price,
                double.parse(couponModel?.product?.discount.toString() ?? ""),
                variation != null ? [variation] : [],
                [],
                (price! -
                    PriceConverter.convertWithDiscount(
                        price,
                        double.parse(
                            couponModel?.product?.discount.toString() ?? ""),
                        couponModel?.product?.discountType.toString() ?? "")!),
                itemController.quantity,
                addOnIdList,
                addOnsList,
                couponModel!.product!.availableDateStarts != null,
                couponModel?.product?.stock,
                newItem,
                couponModel!.product?.stock);

            cart = OnlineCart(
              cartId,
              couponModel?.product?.id ?? 0,
              null,
              couponModel?.product?.discount.toString() ?? "",
              '',
              [],
              null,
              itemController.cartIndex != -1
                  ? cartController.cartList[itemController.cartIndex].quantity
                  : itemController.quantity,
              [],
              addOnsList,
              [],
              'Item',
            );

            log("the ahirs 1111111111111 ${itemController.cartIndex}");
            if (itemController.cartIndex != -1 &&
                itemController.cartIndex < cartController.cartList.length) {
              log("the ahirs 22222222222 ${cartController.cartList[itemController.cartIndex].quantity}");
            } else {
              log("the ahirs 22222222222: cartIndex is invalid (${itemController.cartIndex})");
            }

            showModalBottomSheet(
              context: context,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              backgroundColor: Colors.white,
              builder: (context) => Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 6,
                      width: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (imageUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          imageUrl,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1f2937),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '₹$price',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '/${couponModel.product?.weight ?? '1'} ${couponModel.product?.unitType}',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: (couponModel?.product?.stock)! > 0
                          ? () async {
                              log("stock check kro ${couponModel.product?.stock}");
                              log("the ahirs one one phla ${itemController.cartIndex}");

                              if (!Get.find<SplashController>()
                                      .configModel!
                                      .moduleConfig!
                                      .module!
                                      .stock! ||
                                  (couponModel?.product?.stock)! > 0) {
                                log("the ahirs one one dusra");

                                if (couponModel?.product?.availableDateStarts !=
                                    null) {
                                  Get.toNamed(
                                      RouteHelper.getCheckoutRoute('campaign'),
                                      arguments: CheckoutScreen(
                                        storeId: null,
                                        fromCart: false,
                                        cartList: [cartModel],
                                      ));
                                } else {
                                  log("the ahirs one one teesra");

                                  if (cartController.existAnotherStoreItem(
                                      cartModel!.item!.storeId,
                                      Get.find<SplashController>().module ==
                                              null
                                          ? Get.find<SplashController>()
                                              .cacheModule!
                                              .id
                                          : Get.find<SplashController>()
                                              .module!
                                              .id)) {
                                    Get.dialog(
                                        ConfirmationDialog(
                                          icon: Images.warning,
                                          title: 'are_you_sure_to_reset'.tr,
                                          description: Get.find<
                                                      SplashController>()
                                                  .configModel!
                                                  .moduleConfig!
                                                  .module!
                                                  .showRestaurantText!
                                              ? 'if_you_continue'.tr
                                              : 'if_you_continue_without_another_store'
                                                  .tr,
                                          onYesPressed: () {
                                            Get.back();
                                            cartController
                                                .clearCartOnline()
                                                .then((success) async {
                                              if (success) {
                                                await cartController
                                                    .addToCartOnline(cart!);
                                                itemController.setExistInCart(
                                                    couponModel.product, null);
                                                showCartSnackBar();
                                              }
                                            });
                                          },
                                        ),
                                        barrierDismissible: false);
                                  } else {
                                    if (itemController.cartIndex == -1) {
                                      log("the ahirs one one");
                                      await cartController
                                          .addToCartOnline(cart!)
                                          .then((success) {
                                        log("the ahirs Rao  Rao");

                                        if (success) {
                                          log("the ahirs Yadu  Yadu");
                                          Navigator.pop(context);
                                          // Navigator.pop(
                                          //     context); // closes the bottom sheet
                                          Get.offNamed(RouteHelper
                                              .getCartRoute()); // replaces current with cart screen

                                          itemController.setExistInCart(
                                              couponModel.product, null);
                                          log("the ahirs numberddaar  numberddaar");

                                          showCartSnackBar();
                                          _key.currentState!.shake();
                                        }
                                      });
                                    } else {
                                      log("the ahirs two two");
                                      Navigator.pop(context);
                                      Navigator.pop(context);

                                      // Navigator.pop(context);
                                      Get.toNamed(RouteHelper.getCartRoute());
                                      // await cartController
                                      //     .updateCartOnline(cart!)
                                      //     .then((success) {
                                      //   if (success) {
                                      //     showCartSnackBar();
                                      //     _key.currentState!.shake();
                                      //   }
                                      // });
                                    }
                                  }
                                }
                              }
                            }
                          : null,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(12.0),
                          child: Center(
                              child: Text(
                            (couponModel?.product?.stock ?? 0) == 0
                                ? 'out_of_stock'.tr
                                : (itemController.item?.availableDateStarts !=
                                        null)
                                    ? 'order_now'.tr
                                    : (itemController.cartIndex != -1)
                                        ? 'Already in cart'
                                        : 'add_to_cart'.tr,
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          )),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            );
          }

          Future<void> _scanCode() async {
            try {
              // yha simple baar code ka data likh kr do mujhe
              // aur usko api mei pass kro
              String? res = await SimpleBarcodeScanner.scanBarcode(
                context,
                barcodeAppBar: const BarcodeAppBar(
                  appBarTitle: 'Test',
                  centerTitle: false,
                  enableBackButton: true,
                  backButtonIcon: Icon(Icons.arrow_back_ios),
                ),
                isShowFlashIcon: true,
                delayMillis: 500,
                cameraFace: CameraFace.back,
                scanFormat: ScanFormat.ONLY_BARCODE,
              );

              // Step 2: Use scanned barcode in API call
              final response = await http.get(
                Uri.parse(
                  '${AppConstants.baseUrl}/api/v1/items/find-product-by-barcode?barcode=${res}',
                ),
                headers: {
                  'zoneId': '1',
                  'Accept': 'application/json',
                  'latitude': '21.9065',
                  'longitude': '26.7957',
                  'moduleId': '1',
                },
              );

              if (response.statusCode == 200) {
                int? cartId = await Get.find<CartController>()
                    .getCartId(Get.find<ItemController>().cartIndex);
                couponModel = barcodemodelsdetailsFromJson(response.body);

                if (couponModel?.success == true &&
                    couponModel?.product != null) {
                  final product = couponModel!.product!;

                  _showBottomBar(
                    name: product.name ?? 'No name',
                    price:
                        double.tryParse(product.price?.toString() ?? '0') ?? 0,
                    description:
                        product.description ?? 'No description available.',
                    imageUrl: product.imageFullUrl ?? '',
                    couponModel: couponModel,
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        duration: Duration(seconds: 1),
                        backgroundColor: Colors.red,
                        content: Text('Product not found.')),
                  );
                }
              } else if (response.statusCode == 404) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      backgroundColor: Colors.red,
                      content: Text('Product not found (404).')),
                );
              } else if (response.statusCode == 500) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      backgroundColor: Colors.red,
                      content: Text('Server error (500).')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      backgroundColor: Colors.red,
                      content:
                          Text('Unexpected error: ${response.statusCode}')),
                );
              }
            } catch (e) {
              log(e.toString());
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    backgroundColor: Colors.red,
                    content: Text('Error: ${e.toString()}')),
              );
            }
          }

          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE0F7FA),
                  Color.fromARGB(255, 203, 178, 242),
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  children: [
                    _buildScanOption(
                      label: "",
                      animationPath:
                          'assets/map/Animation - 1744006382779.json',
                      onTap: _scanCode,
                      color: const Color.fromARGB(255, 125, 168, 163),
                    ),
                    const Text(
                      "Scan the Item Bar Code and you will",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1f2937),
                      ),
                    ),
                    const Center(
                      child: Text(
                        "get item details",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff1f2937),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Enjoy a fast, easy experience with a simple",
                      style: TextStyle(
                        fontSize: 18, // You can adjust the font size as needed
                        color: Colors.black, // Or any color you prefer
                      ),
                    ),
                    const Center(
                      child: Text(
                        "reliable scanning and intuitive interface",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.normal,
                          color: Color(0xff1f2937),
                        ),
                      ),
                    ),
                    const Text(
                      "flashlight for scanning in the dark.",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.normal,
                        color: Color(0xff1f2937),
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: _scanCode,
                      child: Container(
                        decoration: BoxDecoration(
                            color: Colors.purple,
                            borderRadius: BorderRadius.circular(20)),
                        child: const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: Text(
                              "Scan BarCode",
                              style:
                                  TextStyle(color: Colors.white, fontSize: 17),
                            ),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        });
      }),
    );
  }

  Widget _buildScanOption({
    required String label,
    required String animationPath,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Lottie.asset(
              animationPath,
              repeat: true,
              animate: true,
              height: 300,
              width: 300,
            ),
          ),
        ],
      ),
    );
  }
}
