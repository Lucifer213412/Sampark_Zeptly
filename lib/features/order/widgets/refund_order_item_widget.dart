import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/features/item/domain/models/item_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grocery_app/features/order/controllers/order_controller.dart';
import 'package:grocery_app/features/order/domain/models/order_details_model.dart';
import 'package:grocery_app/util/dimensions.dart';
import 'package:grocery_app/util/styles.dart';
import 'package:grocery_app/common/widgets/custom_image.dart';
import 'package:grocery_app/common/widgets/custom_text_field.dart';
import 'package:grocery_app/helper/price_converter.dart';

class RefundOrderItemWidget extends StatefulWidget {
  final OrderDetailsModel orderDetails;
  final OrderController orderController;

  const RefundOrderItemWidget({
    Key? key,
    required this.orderDetails,
    required this.orderController,
  }) : super(key: key);

  @override
  State<RefundOrderItemWidget> createState() => _RefundOrderItemWidgetState();
}

class _RefundOrderItemWidgetState extends State<RefundOrderItemWidget> {
  final TextEditingController _noteController = TextEditingController();
  XFile? _refundImage;
  String? _uploadedImagePath;
  int _selectedReasonIndex = 0;

  @override
  Widget build(BuildContext context) {
    String addOnText = '';
    for (var addOn in widget.orderDetails.addOns!) {
      addOnText =
          '$addOnText${(addOnText.isEmpty) ? '' : ',  '}${addOn.name} (${addOn.quantity})';
    }

    String? variationText = '';
    if (widget.orderDetails.variation!.isNotEmpty) {
      if (widget.orderDetails.variation!.isNotEmpty) {
        List<String> variationTypes =
            widget.orderDetails.variation![0].type!.split('-');
        if (variationTypes.length ==
            widget.orderDetails.itemDetails!.choiceOptions!.length) {
          int index = 0;
          for (var choice in widget.orderDetails.itemDetails!.choiceOptions!) {
            variationText =
                '${variationText!}${(index == 0) ? '' : ',  '}${choice.title} - ${variationTypes[index]}';
            index = index + 1;
          }
        } else {
          variationText = widget.orderDetails.itemDetails!.variations![0].type;
        }
      }
    } else if (widget.orderDetails.foodVariation!.isNotEmpty) {
      for (FoodVariation variation in widget.orderDetails.foodVariation!) {
        variationText =
            '${variationText!}${variationText.isNotEmpty ? ', ' : ''}${variation.name} (';
        if (variation.variationValues != null) {
          for (VariationValue value in variation.variationValues!) {
            variationText =
                '${variationText!}${variationText.endsWith('(') ? '' : ', '}${value.level}';
          }
        }
        variationText = '${variationText!})';
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        boxShadow: [
          BoxShadow(
              color: Theme.of(context).primaryColor.withOpacity(0.05),
              blurRadius: 10)
        ],
      ),
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
            child: CustomImage(
              height: 50,
              width: 50,
              fit: BoxFit.cover,
              image: '${widget.orderDetails.imageFullUrl}',
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(
                  widget.orderDetails.itemDetails!.name!,
                  style:
                      robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )),
                // Text('${'quantity'.tr}:',
                //     style: robotoRegular.copyWith(
                //         fontSize: Dimensions.fontSizeSmall)),
                // Text(
                //   orderDetails.quantity.toString(),
                //   style: robotoMedium.copyWith(
                //       color: Theme.of(context).primaryColor,
                //       fontSize: Dimensions.fontSizeSmall),
                // ),
              ]),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              Row(children: [
                Expanded(
                    child: Text(
                  PriceConverter.convertPrice(widget.orderDetails.price),
                  style: robotoMedium,
                  textDirection: TextDirection.ltr,
                )),
              ]),
            ]),
          ),
        ]),
        CheckboxListTile(
          value: widget.orderController.selectedRefundsDetailList
              .contains(widget.orderDetails.itemId),
          onChanged: (val) {
            setState(() {
              if (val == true) {
                widget.orderController.selectedRefundsDetailList
                    .add(widget.orderDetails.itemId);
                widget.orderController.selectedRefundList.add({
                  "item_id": widget.orderDetails.itemId.toString(),
                  "quantity": widget.orderDetails.quantity.toString(),
                  "customer_reason": "",
                  "customer_note": "",
                  "refund_method": "",
                  "image": []
                });
                widget.orderController.update();
              } else if (val == false) {
                widget.orderController.selectedRefundsDetailList
                    .remove(widget.orderDetails.itemId);
                int index =
                    widget.orderController.selectedRefundList.indexWhere(
                  (item) =>
                      item["item_id"] == widget.orderDetails.itemId.toString(),
                );
                widget.orderController.selectedRefundList.removeAt(index);
              }
            });
          },
          title: Text('Request refund for this item'),
        ),
        if (widget.orderController.selectedRefundsDetailList
            .contains(widget.orderDetails.itemId))
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButton<String>(
                value:
                    widget.orderController.refundReasons![_selectedReasonIndex],
                items:
                    widget.orderController.refundReasons!.map((String? items) {
                  return DropdownMenuItem(value: items, child: Text(items!.tr));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedReasonIndex =
                        widget.orderController.refundReasons!.indexOf(value!);
                  });
                  int index =
                      widget.orderController.selectedRefundList.indexWhere(
                    (item) =>
                        item["item_id"] ==
                        widget.orderDetails.itemId.toString(),
                  );
                  widget.orderController.updateAField(
                      index,
                      'customer_reason',
                      widget.orderController
                          .refundReasons![_selectedReasonIndex]);
                },
              ),
              SizedBox(height: Dimensions.paddingSizeSmall),
              CustomTextField(
                controller: _noteController,
                hintText: 'Additional note',
                maxLines: 3,
                onChanged: (_) {
                  int index =
                      widget.orderController.selectedRefundList.indexWhere(
                    (item) =>
                        item["item_id"] ==
                        widget.orderDetails.itemId.toString(),
                  );
                  widget.orderController.updateAField(
                      index, 'customer_note', _noteController.text);
                },
              ),
              SizedBox(height: Dimensions.paddingSizeSmall),
              if (_refundImage == null)
                ElevatedButton(
                  onPressed: () async {
                    XFile? image = await ImagePicker()
                        .pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setState(() {
                        _refundImage = image;
                      });
                      // Upload the image
                      dynamic imageInfo = await widget.orderController
                          .uploadRefundImage(_refundImage!);
                      int index =
                          widget.orderController.selectedRefundList.indexWhere(
                        (item) =>
                            item["item_id"] ==
                            widget.orderDetails.itemId.toString(),
                      );
                      widget.orderController
                          .updateAField(index, 'image', imageInfo);

                      // if ( imageInfo) {
                      //   setState(() {
                      //     _uploadedImagePath = uploadedPath;
                      //   });
                      // }
                    }
                    setState(() {});
                  },
                  child: Text('Upload Image'),
                ),
              if (_refundImage != null)
                Image.file(File(_refundImage!.path), height: 100),
            ],
          ),
      ]),
    );
  }
}
