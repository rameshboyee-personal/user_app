import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/models/config_model.dart';
import 'package:flutter_grocery/features/checkout/widgets/image_note_upload_widget.dart';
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

          return PaymentSectionWidget(total: liveTotal);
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
      child: CustomShadowWidget(
        margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          bar(130, height: 16),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [bar(120), bar(65)]),
        ]),
      ),
    );
  }
}


