import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/widgets/gst_breakdown_bottom_sheet.dart';
import 'package:flutter_grocery/common/widgets/price_item_widget.dart';
import 'package:flutter_grocery/features/address/domain/models/address_model.dart';
import 'package:flutter_grocery/features/address/providers/location_provider.dart';
import 'package:flutter_grocery/features/cart/widgets/coupon_widget.dart';
import 'package:flutter_grocery/features/cart/widgets/delivery_option_widget.dart';
import 'package:flutter_grocery/features/coupon/providers/coupon_provider.dart';
import 'package:flutter_grocery/features/splash/providers/splash_provider.dart';
import 'package:flutter_grocery/features/order/enums/delivery_charge_type.dart';
import 'package:flutter_grocery/features/order/providers/order_provider.dart';
import 'package:flutter_grocery/helper/checkout_helper.dart';
import 'package:flutter_grocery/helper/price_converter_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:provider/provider.dart';

class CartDetailsWidget extends StatelessWidget {
  const CartDetailsWidget({
    super.key,
    required TextEditingController couponController,
    required double total,
    required bool isFreeDelivery,
    required double itemPrice,
    required double tax,
    required double discount,
  }) : _couponController = couponController, _total = total, _isFreeDelivery = isFreeDelivery, _itemPrice = itemPrice, _tax = tax, _discount = discount;

  final TextEditingController _couponController;
  final double _total;
  final bool _isFreeDelivery;
  final double _itemPrice;
  final double _tax;
  final double _discount;

  @override
  Widget build(BuildContext context) {
    final configModel = Provider.of<SplashProvider>(context, listen: false).configModel!;
    return Column(children: [

      Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
          boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), spreadRadius: 1, blurRadius: 5, offset: const Offset(0, 1))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(getTranslated('delivery_option', context), style: poppinsSemiBold.copyWith(fontSize: Dimensions.fontSizeDefault)),

          Divider(color: Theme.of(context).hintColor.withValues(alpha: 0.1)),

          Row(children: [
            DeliveryOptionWidget(value: 'delivery', title: getTranslated('home_delivery', context)),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            if(configModel.selfPickup == 1)...[
              DeliveryOptionWidget(value: 'self_pickup', title: getTranslated('self_pickup', context)),
            ],
          ])


        ]),
      ),
      const SizedBox(height: Dimensions.paddingSizeDefault),

      Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
          boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), spreadRadius: 1, blurRadius: 5, offset: const Offset(0, 1))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          Consumer<CouponProvider>(
            builder: (context, couponProvider, child) {
              return CouponWidget(couponController: _couponController, discountedPrice: _itemPrice - _discount);
            },
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),

          PriceItemWidget(
            title: getTranslated('subtotal', context),
            subTitle: PriceConverterHelper.convertPrice(context, _itemPrice),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          PriceItemWidget(
            title: getTranslated('discount', context),
            subTitle: '- ${PriceConverterHelper.convertPrice(context, _discount)}',
            subTitleStyle: poppinsRegular.copyWith(fontSize: Dimensions.fontSizeLarge, color: const Color(0xFF1B8E3E)),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          Consumer<CouponProvider>(builder: (context, couponProvider, _) {
            return couponProvider.coupon?.couponType != 'free_delivery' && couponProvider.discount! > 0 ? Padding(
              padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
              child: PriceItemWidget(
                title: getTranslated('coupon_discount', context),
                subTitle: '- ${PriceConverterHelper.convertPrice(context, couponProvider.discount)}',
                subTitleStyle: poppinsRegular.copyWith(fontSize: Dimensions.fontSizeLarge, color: const Color(0xFF1B8E3E)),
              ),
            ) : const SizedBox();
          }),

          if (configModel.effectivePackagingFee > 0) ...[
            PriceItemWidget(
              title: getTranslated('packaging_fee', context),
              subTitle: '+ ${PriceConverterHelper.convertPrice(context, configModel.effectivePackagingFee)}',
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
          ],

          Consumer2<OrderProvider, LocationProvider>(builder: (context, orderProvider, locationProvider, _) {
            final SplashProvider splashProvider = Provider.of<SplashProvider>(context, listen: false);
            final AddressModel? activeAddress = (locationProvider.addressList?.isNotEmpty ?? false)
                ? ((orderProvider.addressIndex >= 0 && orderProvider.addressIndex < locationProvider.addressList!.length)
                    ? locationProvider.addressList![orderProvider.addressIndex]
                    : locationProvider.addressList!.first)
                : null;
            final int resolvedBranchIndex = CheckOutHelper.resolveBranchIndexForAddress(
              branches: splashProvider.configModel?.branches,
              address: activeAddress,
              fallbackIndex: orderProvider.branchIndex,
            );
            final deliverySetup = (splashProvider.deliveryInfoModelList != null &&
                    resolvedBranchIndex >= 0 &&
                    resolvedBranchIndex < splashProvider.deliveryInfoModelList!.length)
                ? splashProvider.deliveryInfoModelList![resolvedBranchIndex].deliveryChargeSetup
                : null;
            final bool isSelfPickup = orderProvider.orderType == 'self_pickup';
            final bool isFixed = deliverySetup?.deliveryChargeType == DeliveryChargeType.fixed.name;
            final double fixedFee = (!isSelfPickup && !_isFreeDelivery && isFixed)
                ? (deliverySetup?.fixedDeliveryCharge?.toDouble() ?? 0.0)
                : 0.0;
            final String feeText = (isSelfPickup || _isFreeDelivery)
                ? getTranslated('free', context)
                : (isFixed
                    ? '+ ${PriceConverterHelper.convertPrice(context, fixedFee)}'
                    : 'Calculated at checkout');
            return Column(children: [
              PriceItemWidget(
                title: getTranslated('delivery_fee', context),
                subTitle: feeText,
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              if (configModel.effectivePlatformFee > 0) ...[
                PriceItemWidget(
                  title: getTranslated('platform_fee', context),
                  subTitle: '+ ${PriceConverterHelper.convertPrice(context, configModel.effectivePlatformFee)}',
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],

              GstInfoRowWidget(
                taxableAmount: (_itemPrice - _discount).clamp(0.0, double.infinity),
                gstAmount: _tax,
                isTaxIncluded: configModel.isVatTexInclude ?? false,
              ),

              Divider(height: 30, thickness: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.1)),

              PriceItemWidget(
                title: getTranslated('total_amount', context),
                subTitle: PriceConverterHelper.convertPrice(context, _total + fixedFee),
                style: poppinsBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge),
              ),
            ]);
          }),

        ]),
      ),

    ]);
  }
}


