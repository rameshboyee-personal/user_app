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
import 'package:flutter_grocery/common/widgets/custom_button_widget.dart';
import 'package:flutter_grocery/common/widgets/custom_shadow_widget.dart';
import 'package:flutter_grocery/features/checkout/widgets/add_address_dialog.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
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

          return locationProvider.addressList == null ? const _DeliverySectionShimmer() : InkWell(
            onTap: () {
              if (isUnsavedFallback) {
                RouteHelper.getAddAddressRoute('checkout', 'add', displayAddress!);
              } else {
                showDeliveryAddressBottomSheet(context);
              }
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.location_on_rounded, size: 18, color: Theme.of(context).primaryColor),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Expanded(
                    child: Text(
                      isUnsavedFallback
                          ? 'Delivery at Current Location'
                          : 'Delivery at ${(displayAddress?.addressType?.trim().isNotEmpty ?? false) ? displayAddress!.addressType! : 'Address'}',
                      style: poppinsBold.copyWith(
                        fontSize: Dimensions.fontSizeDefault + 1,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      isUnsavedFallback
                          ? getTranslated('edit', context)
                          : getTranslated(displayAddress == null ? 'add' : 'change', context),
                      style: poppinsSemiBold.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ]),

                const SizedBox(height: Dimensions.paddingSizeSmall),

                if (displayAddress == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                    child: Center(child: Text(getTranslated('no_address_available', context), style: poppinsRegular)),
                  )
                else ...[
                  Text(
                    displayAddress.address ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall + 0.5,
                      color: Theme.of(context).hintColor,
                      height: 1.35,
                    ),
                  ),

                  if ((displayAddress.houseNumber?.trim().isNotEmpty ?? false) ||
                      (displayAddress.floorNumber?.trim().isNotEmpty ?? false)) ...[
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (displayAddress.houseNumber?.trim().isNotEmpty ?? false)
                          '${getTranslated('house', context)}: ${displayAddress.houseNumber}',
                        if (displayAddress.floorNumber?.trim().isNotEmpty ?? false)
                          '${getTranslated('floor', context)}: ${displayAddress.floorNumber}',
                      ].join('  •  '),
                      style: poppinsRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).hintColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.person_outline, size: 15, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            (displayAddress.contactPersonName?.trim().isNotEmpty ?? false) ||
                                    (displayAddress.contactPersonNumber?.trim().isNotEmpty ?? false)
                                ? [
                                    if (displayAddress.contactPersonName?.trim().isNotEmpty ?? false)
                                      displayAddress.contactPersonName!.trim(),
                                    if (displayAddress.contactPersonNumber?.trim().isNotEmpty ?? false)
                                      displayAddress.contactPersonNumber!.trim(),
                                  ].join('  •  ')
                                : 'Tap to add contact name & number',
                            style: poppinsMedium.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: (displayAddress.contactPersonName?.trim().isNotEmpty ?? false)
                                  ? Theme.of(context).textTheme.bodyLarge?.color
                                  : Theme.of(context).hintColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

              ]),
            ),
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

Future<void> showDeliveryAddressBottomSheet(
  BuildContext context, {
  VoidCallback? onProceedToCheckout,
  void Function(AddressModel address)? onAddAddressSelected,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).cardColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      final primary = Theme.of(sheetCtx).primaryColor;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Consumer<LocationProvider>(
            builder: (_, locationProvider, __) {
              final addresses = locationProvider.addressList ?? [];
              final orderProvider = Provider.of<OrderProvider>(sheetCtx, listen: false);
              final configModel = Provider.of<SplashProvider>(sheetCtx, listen: false).configModel;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded, color: primary, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          addresses.isEmpty ? 'Add Delivery Address' : 'Select Delivery Address',
                          style: poppinsBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: primary),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetCtx),
                        icon: Icon(Icons.close, color: Theme.of(sheetCtx).hintColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: Dimensions.paddingSizeSmall),

                  if (addresses.isEmpty) ...[
                    Text(
                      'Please add a delivery address to continue with your order.',
                      style: poppinsRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(sheetCtx).hintColor,
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeDefault),
                    InkWell(
                      onTap: () async {
                        Navigator.pop(sheetCtx);
                        AddressModel? fallback = DeliveryAddressWidget.getFallbackMapAddress(context, locationProvider);
                        if (fallback == null) {
                          try {
                            final pos = await Geolocator.getCurrentPosition();
                            final addrText = await locationProvider.getAddressFromGeocode(
                              LatLng(pos.latitude, pos.longitude),
                            );
                            fallback = AddressModel(
                              address: addrText,
                              latitude: pos.latitude.toString(),
                              longitude: pos.longitude.toString(),
                            );
                          } catch (_) {
                            fallback = AddressModel();
                          }
                        }
                        if (onAddAddressSelected != null) {
                          onAddAddressSelected(fallback);
                        } else {
                          RouteHelper.getAddAddressRoute('checkout', 'add', fallback);
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: primary.withValues(alpha: 0.25)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.my_location_rounded, color: primary, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Use Current Location & Add Details',
                                style: poppinsSemiBold.copyWith(color: primary, fontSize: Dimensions.fontSizeDefault),
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios_rounded, size: 15, color: primary),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetCtx).size.height * 0.45),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: addresses.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final addr = addresses[i];
                          final bool isSelected = orderProvider.addressIndex == i;
                          final bool serviceable = configModel == null ||
                              CheckOutHelper.isAddressServiceable(
                                configModel: configModel,
                                orderProvider: orderProvider,
                                address: addr,
                              );
                          return InkWell(
                            onTap: () {
                              orderProvider.setAddressIndex(i);
                              locationProvider.updateAddressIndex(i, true);
                              Navigator.pop(sheetCtx);
                              onProceedToCheckout?.call();
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected ? primary.withValues(alpha: 0.08) : Theme.of(sheetCtx).scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? primary : Theme.of(sheetCtx).dividerColor.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    addr.addressType == 'Home'
                                        ? Icons.home_outlined
                                        : addr.addressType == 'Workplace'
                                            ? Icons.work_outline
                                            : Icons.location_on_outlined,
                                    color: primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              addr.addressType ?? 'Address',
                                              style: poppinsSemiBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                                            ),
                                            if (!serviceable) ...[
                                              const SizedBox(width: 8),
                                              Text(
                                                'Not Deliverable',
                                                style: poppinsMedium.copyWith(
                                                  fontSize: Dimensions.fontSizeExtraSmall,
                                                  color: Theme.of(sheetCtx).colorScheme.error,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          addr.address ?? '',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: poppinsRegular.copyWith(
                                            fontSize: Dimensions.fontSizeSmall,
                                            color: Theme.of(sheetCtx).hintColor,
                                          ),
                                        ),
                                        if ((addr.contactPersonName?.isNotEmpty ?? false) ||
                                            (addr.contactPersonNumber?.isNotEmpty ?? false)) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            '${addr.contactPersonName ?? ''} • ${addr.contactPersonNumber ?? ''}',
                                            style: poppinsRegular.copyWith(
                                              fontSize: Dimensions.fontSizeExtraSmall,
                                              color: Theme.of(sheetCtx).hintColor,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (isSelected) Icon(Icons.check_circle, color: primary, size: 20),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: Dimensions.paddingSizeLarge),
                  CustomButtonWidget(
                    buttonText: '+ ${getTranslated('add_new_address', sheetCtx)}',
                    onPressed: () {
                      Navigator.pop(sheetCtx);
                      final fallback = DeliveryAddressWidget.getFallbackMapAddress(context, locationProvider) ?? AddressModel();
                      if (onAddAddressSelected != null) {
                        onAddAddressSelected(fallback);
                      } else {
                        RouteHelper.getAddAddressRoute('checkout', 'add', fallback);
                      }
                    },
                  ),
                ],
              );
            },
          ),
        ),
      );
    },
  );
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
