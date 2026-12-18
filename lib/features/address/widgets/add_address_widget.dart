
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/widgets/custom_loader_widget.dart';
import 'package:flutter_grocery/features/address/domain/models/address_model.dart';
import 'package:flutter_grocery/common/models/config_model.dart';
import 'package:flutter_grocery/helper/responsive_helper.dart';
import 'package:flutter_grocery/helper/route_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/features/address/providers/location_provider.dart';
import 'package:flutter_grocery/features/order/providers/order_provider.dart';
import 'package:flutter_grocery/features/splash/providers/splash_provider.dart';
import 'package:flutter_grocery/main.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/common/widgets/custom_button_widget.dart';
import 'package:flutter_grocery/helper/custom_snackbar_helper.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

class AddAddressWidget extends StatelessWidget {
  final bool isEnableUpdate;
  final bool fromCheckout;
  final TextEditingController contactPersonNameController;
  final TextEditingController contactPersonNumberController;
  final TextEditingController streetNumberController;
  final TextEditingController houseNumberController;
  final TextEditingController floorNumberController;
  final TextEditingController? customLabelController;
  final TextEditingController? apartmentNameController;
  final TextEditingController? towerBlockController;
  final TextEditingController? areaLocalityController;
  final TextEditingController? landmarkController;
  final TextEditingController? gateNumberController;
  final TextEditingController? pinCodeController;
  final TextEditingController? deliveryInstructionsController;
  final AddressModel? address;
  final String countryCode;

  const AddAddressWidget({
    super.key,
    required this.isEnableUpdate,
    required this.fromCheckout,
    required this.contactPersonNumberController,
    required this.contactPersonNameController,
    required this.address,
    required this.streetNumberController,
    required this.floorNumberController,
    required this.houseNumberController,
    this.customLabelController,
    this.apartmentNameController,
    this.towerBlockController,
    this.areaLocalityController,
    this.landmarkController,
    this.gateNumberController,
    this.pinCodeController,
    this.deliveryInstructionsController,
    required this.countryCode,
  });

  @override
  Widget build(BuildContext context) {
    final LocationProvider locationProvider = Provider.of<LocationProvider>(context, listen: false);

    return Column(children: [

      locationProvider.addressStatusMessage != null ? Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          locationProvider.addressStatusMessage!.isNotEmpty ? const CircleAvatar(backgroundColor: Colors.green, radius: 5) : const SizedBox.shrink(),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              locationProvider.addressStatusMessage ?? "",
              style:
              Theme.of(context).textTheme.displayMedium!.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.green, height: 1),
            ),
          )
        ],
      )  : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          locationProvider.errorMessage!.isNotEmpty
              ? const CircleAvatar(backgroundColor: Colors.red, radius: 5)
              : const SizedBox.shrink(),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              locationProvider.errorMessage ?? "",
              style: Theme.of(context).textTheme.displayMedium!.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: Colors.red,
                height: 1,
              ),
            ),
          )
        ],
      ),
      SizedBox(height: ResponsiveHelper.isDesktop(context) ?  0 : Dimensions.paddingSizeSmall),

      Container(
        height: 50.0,
        width: Dimensions.webScreenWidth,
        margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        child: !locationProvider.isLoading ? CustomButtonWidget(
          buttonText: isEnableUpdate ? getTranslated('update_address', context) : getTranslated('save_location', context),
          onPressed: locationProvider.loading ? null : () {
            final SplashProvider splashProvider = Provider.of<SplashProvider>(context, listen: false);
            List<Branches> branches = splashProvider.configModel!.branches!;
            bool isAvailable = branches.length == 1 && (branches[0].latitude == null || branches[0].latitude!.isEmpty);

            if(!isAvailable) {
              if(splashProvider.configModel?.googleMapStatus ?? false){
                for (Branches branch in branches) {
                  double distance = Geolocator.distanceBetween(
                    double.parse(branch.latitude!), double.parse(branch.longitude!),
                    locationProvider.position.latitude, locationProvider.position.longitude,
                  ) / 1000;
                  if (distance < branch.coverage!) {
                    isAvailable = true;
                    break;
                  }
                }
              }else{
                isAvailable = true;
              }

            }
            if(!isAvailable) {
              showCustomSnackBarHelper(getTranslated('service_is_not_available', context));
            }else {
              final String contactName = contactPersonNameController.text.trim();
              final String contactPhone = contactPersonNumberController.text.trim();
              final String houseNo = houseNumberController.text.trim();
              final String area = areaLocalityController?.text.trim() ?? '';
              final String pin = pinCodeController?.text.trim() ?? '';

              if (contactName.isEmpty) {
                showCustomSnackBarHelper('Please enter contact person name', isError: true);
                return;
              }
              if (contactPhone.isEmpty || contactPhone.replaceAll(RegExp(r'\D'), '').length < 10) {
                showCustomSnackBarHelper('Please enter a valid 10-digit contact number', isError: true);
                return;
              }
              if (houseNo.isEmpty) {
                showCustomSnackBarHelper('Please enter House / Flat / Door Number', isError: true);
                return;
              }
              if (area.isEmpty) {
                showCustomSnackBarHelper('Please enter Area / Locality', isError: true);
                return;
              }
              if (pin.isEmpty || !RegExp(r'^\d{6}$').hasMatch(pin)) {
                showCustomSnackBarHelper('Please enter a valid 6-digit PIN Code', isError: true);
                return;
              }

              final String baseType = locationProvider.getAllAddressType.isNotEmpty
                  ? locationProvider.getAllAddressType[locationProvider.selectAddressIndex.clamp(0, locationProvider.getAllAddressType.length - 1)]
                  : 'Home';
              final String customLabel = customLabelController?.text.trim() ?? '';
              final String resolvedAddressType =
                  (baseType.toLowerCase() == 'other' && customLabel.isNotEmpty) ? customLabel : baseType;

              final String formattedFullAddress = (locationProvider.address?.trim().isNotEmpty ?? false)
                  ? locationProvider.address!.trim()
                  : [
                      houseNo,
                      if (apartmentNameController?.text.trim().isNotEmpty ?? false)
                        apartmentNameController!.text.trim(),
                      if (streetNumberController.text.trim().isNotEmpty)
                        streetNumberController.text.trim(),
                      area,
                      pin,
                    ].join(', ');

              AddressModel addressModel = AddressModel(
                addressType: resolvedAddressType,
                contactPersonName: contactName,
                contactPersonNumber: '${CountryCode.fromCountryCode(countryCode).dialCode}$contactPhone',
                address: formattedFullAddress,
                latitude: (splashProvider.configModel?.googleMapStatus ?? false) ? locationProvider.position.latitude.toString() : null,
                longitude: (splashProvider.configModel?.googleMapStatus ?? false) ? locationProvider.position.longitude.toString() : null,
                floorNumber: floorNumberController.text.trim(),
                houseNumber: houseNo,
                streetNumber: streetNumberController.text.trim(),
                apartmentName: apartmentNameController?.text.trim(),
                towerBlock: towerBlockController?.text.trim(),
                areaLocality: area,
                landmark: landmarkController?.text.trim(),
                gateNumber: gateNumberController?.text.trim(),
                pinCode: pin,
                deliveryInstructions: deliveryInstructionsController?.text.trim(),
              );
              if (isEnableUpdate) {
                addressModel.id = address!.id;
                addressModel.userId = address!.userId;
                addressModel.method = 'put';
                locationProvider.updateAddress(context, addressModel: addressModel, addressId: addressModel.id).then((value) {
                  if (value.isSuccess) {
                    showCustomSnackBarHelper(value.message ?? '', isError: false);
                    if (fromCheckout && Navigator.canPop(Get.context!)) {
                      Navigator.pop(Get.context!);
                    } else {
                      RouteHelper.getAddressListScreen(action: RouteAction.pushReplacement);
                    }
                  } else {
                    showCustomSnackBarHelper(value.message ?? '');
                  }
                });
              } else {
                locationProvider.addAddress(addressModel, context).then((value) async {
                  if (value.isSuccess) {
                    if (fromCheckout) {
                      await Provider.of<LocationProvider>(Get.context!, listen: false).initAddressList();
                      final loc = Provider.of<LocationProvider>(Get.context!, listen: false);
                      Provider.of<OrderProvider>(Get.context!, listen: false).setAddressIndex(
                        (loc.addressList?.isNotEmpty ?? false) ? 0 : -1,
                      );
                      if (Get.context != null && Navigator.canPop(Get.context!)) {
                        Navigator.pop(Get.context!);
                      } else {
                        RouteHelper.getAddressListScreen(action: RouteAction.pushReplacement);
                      }
                    } else {
                      showCustomSnackBarHelper(value.message ?? '', isError: false);
                      RouteHelper.getAddressListScreen(action: RouteAction.pushReplacement);
                    }
                  } else {
                    showCustomSnackBarHelper(value.message ?? '');
                  }
                });
              }
            }
          },
        ) : Center(child: CustomLoaderWidget(color: Theme.of(context).primaryColor)),
      )
    ]);
  }
}