import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_grocery/features/address/domain/models/address_model.dart';
import 'package:flutter_grocery/common/models/config_model.dart';
import 'package:flutter_grocery/features/order/enums/delivery_charge_type.dart';
import 'package:flutter_grocery/features/profile/providers/profile_provider.dart';
import 'package:flutter_grocery/helper/checkout_helper.dart';
import 'package:flutter_grocery/helper/route_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/features/address/providers/location_provider.dart';
import 'package:flutter_grocery/features/order/providers/order_provider.dart';
import 'package:flutter_grocery/features/splash/providers/splash_provider.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:flutter_grocery/common/widgets/custom_shadow_widget.dart';
import 'package:flutter_grocery/features/checkout/widgets/add_address_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class DeliveryAddressWidget extends StatelessWidget {
  final bool selfPickup;

  const DeliveryAddressWidget({
    super.key, required this.selfPickup,
  });

  @override
  Widget build(BuildContext context) {
    final ConfigModel configModel = Provider.of<SplashProvider>(context, listen: false).configModel!;

    return !selfPickup ? CustomShadowWidget(
      margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
      child: Consumer<LocationProvider>(
        builder: (context, locationProvider, _) => Consumer<OrderProvider>(builder: (context, orderProvider, _) {

          bool isAvailable = false;

          AddressModel? deliveryAddress = CheckOutHelper.getDeliveryAddress(
            addressList: locationProvider.addressList,
            selectedAddress: orderProvider.addressIndex == -1 ? null : locationProvider.addressList?[orderProvider.addressIndex],
            lastOrderAddress: null,
          );
          if(deliveryAddress != null &&
              (configModel.googleMapStatus ?? false) &&
              CheckOutHelper.getDeliveryChargeType() == DeliveryChargeType.distance.name
              && ((deliveryAddress.latitude != null && deliveryAddress.latitude!.isNotEmpty) && (deliveryAddress.longitude != null && deliveryAddress.longitude!.isNotEmpty))
          ){
            isAvailable = CheckOutHelper.isBranchAvailable(
              branches: configModel.branches ?? [],
              selectedBranch: configModel.branches![orderProvider.branchIndex],
              selectedAddress: deliveryAddress,
            );

            if(!isAvailable) {
              deliveryAddress = null;
            }
          }

          AddressModel? fallbackAddress;
          if (deliveryAddress == null) {
            fallbackAddress = getFallbackMapAddress(context, locationProvider);
          }
          final bool isUnsavedFallback = deliveryAddress == null && fallbackAddress != null;
          final AddressModel? displayAddress = deliveryAddress ?? fallbackAddress;

          return locationProvider.addressList == null ? const _DeliverySectionShimmer() :  Padding(
            padding:  const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeExtraSmall),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              Row(mainAxisAlignment: MainAxisAlignment.start, children: [

                Text('${getTranslated('delivery_to', context)} -', style: poppinsMedium.copyWith(fontSize: Dimensions.fontSizeLarge)),
                const Expanded(child: SizedBox()),

                TextButton(
                  onPressed: () {
                    if (isUnsavedFallback) {
                      RouteHelper.getAddAddressRoute('checkout', 'add', displayAddress!);
                    } else {
                      showDialog(context: context, builder: (_)=> const AddAddressDialogWidget());
                    }
                  },
                  child: Row(children: [
                    if (isUnsavedFallback)
                      Icon(Icons.edit_outlined, size: 16, color: Theme.of(context).primaryColor)
                    else
                      Text('+', style: poppinsBold.copyWith(color: Theme.of(context).primaryColor, fontSize: 18)),
                    const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                    Text(
                      isUnsavedFallback
                          ? (getTranslated('edit', context))
                          : getTranslated(displayAddress == null ? 'add' : 'change', context),
                      style: poppinsBold.copyWith(color: Theme.of(context).primaryColor),
                    ),
                  ]),
                ),

              ]),
              const SizedBox(height: Dimensions.paddingSizeDefault),

              displayAddress == null ? Padding(
                padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                child: Center(child: Text(getTranslated('no_address_available', context), style: poppinsRegular)),
              ) : InkWell(
                onTap: isUnsavedFallback
                    ? () => RouteHelper.getAddAddressRoute('checkout', 'add', displayAddress)
                    : null,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                Row(children: [
                  Icon(Icons.person, color: Theme.of(context).primaryColor.withValues(alpha: 0.5)),
                  const SizedBox(width: Dimensions.paddingSizeSmall),

                  Flexible(child: Text(
                    (displayAddress.contactPersonName?.trim().isNotEmpty ?? false)
                        ? displayAddress.contactPersonName!
                        : 'Add contact name',
                    style: (displayAddress.contactPersonName?.trim().isNotEmpty ?? false)
                        ? null
                        : poppinsRegular.copyWith(color: Theme.of(context).hintColor),
                  )),

                ]),
                const SizedBox(height: Dimensions.paddingSizeSmall),

                Row(children: [
                  Icon(Icons.call, color: Theme.of(context).primaryColor.withValues(alpha: 0.5)),
                  const SizedBox(width: Dimensions.paddingSizeSmall),

                  Text(
                    (displayAddress.contactPersonNumber?.trim().isNotEmpty ?? false)
                        ? displayAddress.contactPersonNumber!
                        : 'Add contact number',
                    style: (displayAddress.contactPersonNumber?.trim().isNotEmpty ?? false)
                        ? null
                        : poppinsRegular.copyWith(color: Theme.of(context).hintColor),
                  ),
                ]),

                const Divider(height: Dimensions.paddingSizeDefault),

                Text(displayAddress.address ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: Dimensions.paddingSizeSmall),

                Row(mainAxisAlignment: MainAxisAlignment.start,children: [

                  if(displayAddress.houseNumber != null) Text(
                    '${getTranslated('house', context)} - ${displayAddress.houseNumber}',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: Dimensions.paddingSizeSmall),

                  if(displayAddress.floorNumber != null) Text(
                    '${getTranslated('floor', context)} - ${displayAddress.floorNumber}',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                ]),
                const SizedBox(height: Dimensions.paddingSizeDefault),

              ]),
              ),

            ]),
          );
        }),
      ),
    ) : const SizedBox();
  }

  static AddressModel? getFallbackMapAddress(BuildContext context, LocationProvider locationProvider) {
    AddressModel? fallback;
    final String savedJson = locationProvider.getUserAddress();
    if (savedJson.isNotEmpty) {
      try {
        final parsed = AddressModel.fromJson(jsonDecode(savedJson));
        if ((parsed.address?.trim().isNotEmpty ?? false)) {
          fallback = parsed;
        }
      } catch (_) {}
    }

    if (fallback == null && (locationProvider.address?.trim().isNotEmpty ?? false)) {
      fallback = AddressModel(
        address: locationProvider.address!.trim(),
        latitude: locationProvider.position.latitude != 0 ? locationProvider.position.latitude.toString() : null,
        longitude: locationProvider.position.longitude != 0 ? locationProvider.position.longitude.toString() : null,
        addressType: 'Other',
      );
    }

    if (fallback != null) {
      final user = Provider.of<ProfileProvider>(context, listen: false).userInfoModel;
      if ((fallback.contactPersonName?.trim().isEmpty ?? true) && user != null) {
        fallback.contactPersonName = '${user.fName ?? ''} ${user.lName ?? ''}'.trim();
      }
      if ((fallback.contactPersonNumber?.trim().isEmpty ?? true) && user != null) {
        fallback.contactPersonNumber = user.phone;
      }
    }

    return fallback;
  }
}


class _DeliverySectionShimmer extends StatelessWidget {
  const _DeliverySectionShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer(child: Column(children: [
      Container(
        margin:  const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: Dimensions.paddingSizeDefault),
        child: Column(children: [
          const SizedBox(height: Dimensions.paddingSizeSmall),

          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Container(height: 14, width: 200, decoration: BoxDecoration(color: Theme.of(context).shadowColor, borderRadius: BorderRadius.circular(2))),
            Container(height: 14, width: 50, decoration: BoxDecoration(color: Theme.of(context).shadowColor, borderRadius: BorderRadius.circular(2))),
          ]),

          const Divider(height: Dimensions.paddingSizeDefault),

          Column(
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(height: Dimensions.paddingSizeLarge, width: Dimensions.paddingSizeLarge, decoration: BoxDecoration(color: Theme.of(context).shadowColor, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: Dimensions.paddingSizeLarge),

                Container(height: 14, width: 200, decoration: BoxDecoration(
                  color: Theme.of(context).shadowColor, borderRadius: BorderRadius.circular(2),
                )),
              ]),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(height: Dimensions.paddingSizeLarge, width: Dimensions.paddingSizeLarge, decoration: BoxDecoration(color: Theme.of(context).shadowColor, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: Dimensions.paddingSizeLarge),

                Container(height: 14, width: 250, decoration: BoxDecoration(
                  color: Theme.of(context).shadowColor, borderRadius: BorderRadius.circular(2),
                )),
              ]),
            ],
          ),

          const SizedBox(height: Dimensions.paddingSizeDefault),



        ]),
      ),


    ]));
  }
}
