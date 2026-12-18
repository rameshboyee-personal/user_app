import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/widgets/custom_button_widget.dart';
import 'package:flutter_grocery/features/address/domain/models/address_model.dart';
import 'package:flutter_grocery/features/address/providers/location_provider.dart';
import 'package:flutter_grocery/features/auth/providers/auth_provider.dart';
import 'package:flutter_grocery/features/order/providers/order_provider.dart';
import 'package:flutter_grocery/helper/custom_snackbar_helper.dart';
import 'package:flutter_grocery/helper/route_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/utill/app_constants.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

class HeaderLocationBarWidget extends StatelessWidget {
  const HeaderLocationBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Consumer<LocationProvider>(
      builder: (context, locationProvider, _) {
        final resolved = _resolveDisplayAddress(locationProvider);

        return InkWell(
          onTap: () => _showLocationPickerSheet(context),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                Icon(Icons.location_on_rounded, size: 18, color: primary),
                const SizedBox(width: 5),
                Text(
                  resolved.label,
                  style: poppinsBold.copyWith(fontSize: 12.5, color: primary),
                ),
                Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: primary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    resolved.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsRegular.copyWith(
                      fontSize: 11.5,
                      color: primary.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  ({String label, String address}) _resolveDisplayAddress(LocationProvider locationProvider) {
    final list = locationProvider.addressList;
    if (list != null && list.isNotEmpty && locationProvider.selectAddressIndex >= 0) {
      final int idx = locationProvider.selectAddressIndex.clamp(0, list.length - 1);
      final selected = list[idx];
      final label = (selected.addressType?.trim().isNotEmpty ?? false)
          ? selected.addressType!.trim()
          : 'Primary';
      return (label: label, address: selected.address ?? '');
    }

    final savedJson = locationProvider.getUserAddress();
    if (savedJson.isNotEmpty) {
      try {
        final parsed = AddressModel.fromJson(jsonDecode(savedJson));
        if (parsed.address?.trim().isNotEmpty ?? false) {
          return (label: 'Current Location', address: parsed.address!.trim());
        }
      } catch (_) {}
    }

    if (locationProvider.address?.trim().isNotEmpty ?? false) {
      return (label: 'Current Location', address: locationProvider.address!.trim());
    }

    return (label: 'Current Location', address: 'Tap to select delivery location');
  }

  void _showLocationPickerSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => const _LocationPickerSheet(),
    );
  }
}

class _LocationPickerSheet extends StatefulWidget {
  const _LocationPickerSheet();

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  bool _locating = false;

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        showCustomSnackBarHelper('Location permission is required', isError: true);
        if (mounted) setState(() => _locating = false);
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;

      final locationProvider = Provider.of<LocationProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final addrText = await locationProvider.getAddressFromGeocode(LatLng(pos.latitude, pos.longitude));
      if (!mounted) return;

      final currentAddr = AddressModel(
        address: addrText,
        latitude: pos.latitude.toString(),
        longitude: pos.longitude.toString(),
        addressType: 'Other',
      );
      await locationProvider.sharedPreferences?.setString(
        AppConstants.userAddress,
        jsonEncode(currentAddr.toJson()),
      );
      locationProvider.updateAddressIndex(-1, false);
      locationProvider.updatePosition(CameraPosition(target: LatLng(pos.latitude, pos.longitude)), true, addrText);
      orderProvider.setAddressIndex(-1);

      if (mounted) Navigator.pop(context);
    } catch (e) {
      showCustomSnackBarHelper('Unable to fetch current location', isError: true);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final bool isLoggedIn = Provider.of<AuthProvider>(context, listen: false).isLoggedIn();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: Consumer<LocationProvider>(
          builder: (context, locationProvider, _) {
            final addresses = locationProvider.addressList ?? [];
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
                        'Select Delivery Location',
                        style: poppinsBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: primary),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: Theme.of(context).hintColor),
                    ),
                  ],
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall),

                // Use Current Location tile
                InkWell(
                  onTap: _locating ? null : _useCurrentLocation,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: primary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.my_location_rounded, color: primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Use Current Location',
                            style: poppinsSemiBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: primary),
                          ),
                        ),
                        if (_locating)
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: primary),
                          ),
                      ],
                    ),
                  ),
                ),

                if (addresses.isNotEmpty) ...[
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  Text(
                    'Saved Addresses',
                    style: poppinsMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.35),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: addresses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        final addr = addresses[i];
                        final isSelected = locationProvider.selectAddressIndex == i;
                        return InkWell(
                          onTap: () {
                            locationProvider.updateAddressIndex(i, true);
                            Provider.of<OrderProvider>(context, listen: false).setAddressIndex(i);
                            Navigator.pop(ctx);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected ? primary.withValues(alpha: 0.08) : Theme.of(ctx).scaffoldBackgroundColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? primary : Theme.of(ctx).dividerColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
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
                                      Text(
                                        addr.addressType ?? 'Address',
                                        style: poppinsSemiBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                                      ),
                                      Text(
                                        addr.address ?? '',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: poppinsRegular.copyWith(
                                          fontSize: Dimensions.fontSizeSmall,
                                          color: Theme.of(ctx).hintColor,
                                        ),
                                      ),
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
                if (isLoggedIn)
                  CustomButtonWidget(
                    buttonText: '+ ${getTranslated('add_new_address', context)}',
                    onPressed: () {
                      Navigator.pop(context);
                      RouteHelper.getAddAddressRoute('home', 'add', AddressModel());
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
