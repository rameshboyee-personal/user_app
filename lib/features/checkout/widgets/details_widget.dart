import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/models/config_model.dart';
import 'package:flutter_grocery/common/widgets/price_item_widget.dart';
import 'package:flutter_grocery/features/checkout/widgets/image_note_upload_widget.dart';
import 'package:flutter_grocery/features/splash/providers/splash_provider.dart';
import 'package:flutter_grocery/helper/price_converter_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/features/order/providers/order_provider.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:flutter_grocery/common/widgets/custom_shadow_widget.dart';
import 'package:flutter_grocery/common/widgets/custom_text_field_widget.dart';
import 'package:flutter_grocery/features/checkout/widgets/payment_section_widget.dart';
import 'package:provider/provider.dart';
import 'package:shimmer_animation/shimmer_animation.dart';


class DetailsWidget extends StatelessWidget {
  const DetailsWidget({
    super.key,
    required this.paymentList,
    required this.noteController,
    required this.weightCharge,
    required this.amount,
    required this.deliveryCharge,
    this.discount = 0,
    this.couponDiscount = 0,
    this.tax = 0,
    this.isLoading = false,
  });

  final List<PaymentMethod> paymentList;
  final TextEditingController noteController;
  final double weightCharge;
  final double amount;
  final double deliveryCharge;
  final double discount;
  final double couponDiscount;
  final double tax;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final ConfigModel? configModel = Provider.of<SplashProvider>(context, listen: false).configModel;
    final bool isTaxIncluded = configModel?.isVatTexInclude ?? false;
    final double platformFee = configModel?.effectivePlatformFee ?? 0.0;
    final double packagingFee = configModel?.effectivePackagingFee ?? 0.0;
    final double itemTotal = (amount + discount + couponDiscount - (isTaxIncluded ? 0.0 : tax) - platformFee - packagingFee)
        .clamp(0.0, double.infinity);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (isLoading)
        const _CheckoutBillShimmer()
      else
        Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          final double effectiveDelivery = (orderProvider.deliveryCharge != null && orderProvider.deliveryCharge! > 0)
              ? orderProvider.deliveryCharge!
              : deliveryCharge;
          final double totalDelivery = effectiveDelivery + weightCharge;
          final double liveTotal = amount + totalDelivery;

          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CustomShadowWidget(
              margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  getTranslated('bill_details', context) == 'bill_details'
                      ? 'Bill Details'
                      : getTranslated('bill_details', context),
                  style: poppinsBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Divider(thickness: 0.5, height: 0.5, color: Theme.of(context).hintColor.withValues(alpha: 0.3)),
                const SizedBox(height: Dimensions.paddingSizeSmall),

                PriceItemWidget(
                  title: getTranslated('subtotal', context),
                  subTitle: PriceConverterHelper.convertPrice(context, itemTotal),
                ),
                if (discount > 0) ...[
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  PriceItemWidget(
                    title: getTranslated('discount', context),
                    subTitle: '- ${PriceConverterHelper.convertPrice(context, discount)}',
                  ),
                ],
                if (couponDiscount > 0) ...[
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  PriceItemWidget(
                    title: getTranslated('coupon_discount', context),
                    subTitle: '- ${PriceConverterHelper.convertPrice(context, couponDiscount)}',
                  ),
                ],
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                PriceItemWidget(
                  title: '${configModel?.displayTaxLabelWithRate ?? 'GST'} ${isTaxIncluded ? '(${getTranslated('include', context)})' : ''}',
                  subTitle: '${isTaxIncluded ? '' : '+'} ${PriceConverterHelper.convertPrice(context, tax)}',
                ),
                if (platformFee > 0) ...[
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  PriceItemWidget(
                    title: getTranslated('platform_fee', context),
                    subTitle: '+ ${PriceConverterHelper.convertPrice(context, platformFee)}',
                  ),
                ],
                if (packagingFee > 0) ...[
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  PriceItemWidget(
                    title: getTranslated('packaging_fee', context),
                    subTitle: '+ ${PriceConverterHelper.convertPrice(context, packagingFee)}',
                  ),
                ],
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                PriceItemWidget(
                  title: getTranslated('delivery_fee', context),
                  subTitle: totalDelivery > 0
                      ? '+ ${PriceConverterHelper.convertPrice(context, totalDelivery)}'
                      : getTranslated('free', context),
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Divider(thickness: 0.8, height: 1, color: Theme.of(context).hintColor.withValues(alpha: 0.25)),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                PriceItemWidget(
                  title: getTranslated('total_amount', context),
                  subTitle: PriceConverterHelper.convertPrice(context, liveTotal),
                  style: poppinsBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                ),
              ]),
            ),

            PaymentSectionWidget(total: liveTotal),
          ]);
        },
      ),

      //PartialPayWidget(totalPrice: (checkOutData?.amount ?? 0) + (checkOutData?.deliveryCharge ?? 0)),

      const ImageNoteUploadWidget(),

      CustomShadowWidget(
        margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeDefault),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(getTranslated('add_delivery_note', context), style: poppinsRegular),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          CustomTextFieldWidget(
            fillColor: Theme.of(context).canvasColor,
            isShowBorder: true,
            controller: noteController,
            hintText: getTranslated('type', context),
            maxLines: 3,
            inputType: TextInputType.multiline,
            inputAction: TextInputAction.newline,
            capitalization: TextCapitalization.sentences,
          ),
        ]),
      ),


    ]);
  }
}

class _CheckoutBillShimmer extends StatelessWidget {
  const _CheckoutBillShimmer();

  @override
  Widget build(BuildContext context) {
    final Color shimmerColor = Theme.of(context).shadowColor.withValues(alpha: 0.4);
    Widget bar(double width, {double height = 14}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: shimmerColor,
        borderRadius: BorderRadius.circular(4),
      ),
    );

    return Shimmer(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CustomShadowWidget(
          margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            bar(90, height: 16),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Divider(thickness: 0.5, height: 0.5, color: Theme.of(context).hintColor.withValues(alpha: 0.2)),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [bar(80), bar(55)]),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [bar(60), bar(55)]),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [bar(95), bar(55)]),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Divider(thickness: 0.8, height: 1, color: Theme.of(context).hintColor.withValues(alpha: 0.2)),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [bar(110, height: 16), bar(70, height: 16)]),
          ]),
        ),
        CustomShadowWidget(
          margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            bar(130, height: 16),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [bar(120), bar(65)]),
          ]),
        ),
      ]),
    );
  }
}


