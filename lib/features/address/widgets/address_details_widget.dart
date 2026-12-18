
import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/models/config_model.dart';
import 'package:flutter_grocery/features/address/domain/models/address_model.dart';
import 'package:flutter_grocery/features/address/widgets/map_with_lable_widget.dart';
import 'package:flutter_grocery/features/splash/providers/splash_provider.dart';
import 'package:flutter_grocery/helper/responsive_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/features/address/providers/location_provider.dart';
import 'package:flutter_grocery/utill/color_resources.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:flutter_grocery/common/widgets/custom_text_field_widget.dart';
import 'package:flutter_grocery/common/widgets/phone_number_field_widget.dart';
import 'package:flutter_grocery/features/address/widgets/add_address_widget.dart';
import 'package:provider/provider.dart';

class AddressDetailsWidget extends StatefulWidget {
  final TextEditingController contactPersonNameController;
  final TextEditingController contactPersonNumberController;
  final FocusNode addressNode;
  final FocusNode nameNode;
  final FocusNode numberNode;
  final bool isEnableUpdate;
  final bool fromCheckout;
  final AddressModel? address;
  final TextEditingController streetNumberController;
  final TextEditingController houseNumberController;
  final TextEditingController florNumberController;
  final TextEditingController? customLabelController;
  final TextEditingController? apartmentNameController;
  final TextEditingController? towerBlockController;
  final TextEditingController? areaLocalityController;
  final TextEditingController? landmarkController;
  final TextEditingController? gateNumberController;
  final TextEditingController? pinCodeController;
  final TextEditingController? deliveryInstructionsController;
  final FocusNode stateNode;
  final FocusNode houseNode;
  final FocusNode florNode;
  final String countryCode;
  final Function(String value) onValueChange;


  const AddressDetailsWidget({
    super.key,
    required this.contactPersonNameController,
    required this.contactPersonNumberController,
    required this.addressNode, required this.nameNode,
    required this.numberNode,
    required this.isEnableUpdate,
    required this.fromCheckout,
    required this.address,
    required this.streetNumberController,
    required this.houseNumberController,
    required this.stateNode,
    required this.houseNode,
    required this.florNumberController,
    required this.florNode,
    this.customLabelController,
    this.apartmentNameController,
    this.towerBlockController,
    this.areaLocalityController,
    this.landmarkController,
    this.gateNumberController,
    this.pinCodeController,
    this.deliveryInstructionsController,
    required this.countryCode,
    required this.onValueChange,
  });

  @override
  State<AddressDetailsWidget> createState() => _AddressDetailsWidgetState();
}

class _AddressDetailsWidgetState extends State<AddressDetailsWidget> {
  final TextEditingController locationTextController = TextEditingController();

  @override
  void dispose() {
    locationTextController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    final ConfigModel? configModel = Provider.of<SplashProvider>(context, listen: false).configModel;
    final LocationProvider locationProvider = Provider.of<LocationProvider>(context, listen: false);
    if (!(configModel?.googleMapStatus ?? true)) {
      locationTextController.text = locationProvider.address ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final LocationProvider locationProvider = Provider.of<LocationProvider>(context, listen: false);
    final ConfigModel? configModel = Provider.of<SplashProvider>(context, listen: false).configModel;
    final Size size = MediaQuery.of(context).size;
    debugPrint("----------(Address)---------${locationProvider.address}");

    return Container(
      decoration: ResponsiveHelper.isDesktop(context) ?  BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: ColorResources.cartShadowColor.withValues(alpha: 0.2),
            blurRadius: 10,
          )
        ],
      ) : const BoxDecoration(),

      padding: ResponsiveHelper.isDesktop(context) ?  const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeLarge,
        vertical: Dimensions.paddingSizeLarge,
      ) : EdgeInsets.zero,

      child: Padding(padding: (configModel?.googleMapStatus ?? false) ? const EdgeInsets.all(0) : EdgeInsets.symmetric(horizontal: size.width * 0.1),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          if(ResponsiveHelper.isDesktop(context))...[
            Expanded(
              child: Row(children: [

                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [

                  // for Contact Person Name
                  Row(children: [

                    Expanded(child: CustomTextFieldWidget(
                      hintText: getTranslated('enter_contact_person_name', context),
                      title: getTranslated('contact_person_name', context),
                      isShowBorder: true,
                      inputType: TextInputType.name,
                      controller: widget.contactPersonNameController,
                      focusNode: widget.nameNode,
                      nextFocus: widget.numberNode,
                      inputAction: TextInputAction.next,
                      capitalization: TextCapitalization.words,
                    )),
                    const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(getTranslated('contact_person_number', context),
                        style: poppinsMedium.copyWith(color: Theme.of(context).textTheme.bodyMedium?.color),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                      PhoneNumberFieldWidget(
                        onValueChange: widget.onValueChange,
                        countryCode: widget.countryCode,
                        phoneNumberTextController: widget.contactPersonNumberController,
                        phoneFocusNode: widget.numberNode,
                      ),

                    ]),
                    ),

                  ]),
                  const SizedBox(height: Dimensions.paddingSizeDefault),


                  _AddressLabelAsWidget(locationProvider: locationProvider),


                  Text(getTranslated('address_line_01', context),
                    style: poppinsMedium.copyWith(color: Theme.of(context).textTheme.bodyMedium?.color),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeSmall),

                  CustomTextFieldWidget(
                    onChanged: (String? value){
                      locationProvider.setAddress = value;
                    },
                    hintText: getTranslated('address_line_02', context),
                    isShowBorder: true,
                    inputType: TextInputType.streetAddress,
                    inputAction: TextInputAction.next,
                    focusNode: widget.addressNode,
                    nextFocus: widget.stateNode,
                    controller: (configModel?.googleMapStatus ?? false) ? (locationTextController..text = locationProvider.address ?? '') : locationTextController,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  Text('${getTranslated('street', context)} ${getTranslated('number', context)}',
                    style: poppinsMedium.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeSmall),

                  CustomTextFieldWidget(
                    hintText: getTranslated('ex_10_th', context),
                    isShowBorder: true,
                    inputType: TextInputType.streetAddress,
                    inputAction: TextInputAction.next,
                    focusNode: widget.stateNode,
                    nextFocus: widget.houseNode,
                    controller: widget.streetNumberController,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  Text('${getTranslated('house', context)} / ${getTranslated('floor', context)} ${getTranslated('number', context)}',
                    style: poppinsMedium.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeSmall),

                  Row(children: [

                    Expanded(child: CustomTextFieldWidget(
                      hintText: getTranslated('ex_2', context),
                      isShowBorder: true,
                      inputType: TextInputType.streetAddress,
                      inputAction: TextInputAction.next,
                      focusNode: widget.houseNode,
                      nextFocus: widget.florNode,
                      controller: widget.houseNumberController,
                    )),
                    const SizedBox(width: Dimensions.paddingSizeLarge),

                    Expanded(
                      child: CustomTextFieldWidget(
                        hintText: getTranslated('ex_2b', context),
                        isShowBorder: true,
                        inputType: TextInputType.streetAddress,
                        inputAction: TextInputAction.next,
                        focusNode: widget.florNode,
                        nextFocus: widget.nameNode,
                        controller: widget.florNumberController,
                      ),
                    ),

                  ]),
                  const SizedBox(height: Dimensions.paddingSizeLarge),


                ])),
                const SizedBox(width: Dimensions.paddingSizeLarge),

                if(configModel?.googleMapStatus ?? false)Expanded(
                  child: MapWithLabelWidget(
                    isEnableUpdate: widget.isEnableUpdate,
                    fromCheckout: widget.fromCheckout,
                    address: widget.address,
                  ),
                ),

              ]),
            ),
            Row(children: [

              Expanded(flex : 2, child: Container()),

              Expanded(
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
                  child: AddAddressWidget(
                    isEnableUpdate: widget.isEnableUpdate,
                    fromCheckout: widget.fromCheckout,
                    contactPersonNumberController: widget.contactPersonNumberController,
                    contactPersonNameController: widget.contactPersonNameController,
                    address: widget.address,
                    streetNumberController: widget.streetNumberController,
                    houseNumberController: widget.houseNumberController,
                    floorNumberController: widget.florNumberController,
                    countryCode: widget.countryCode,
                  ),
                ),
              ),

            ],),
          ],

          if(!ResponsiveHelper.isDesktop(context))...[
            _AddressLabelAsWidget(
              locationProvider: locationProvider,
              customLabelController: widget.customLabelController,
            ),

            Consumer<LocationProvider>(
              builder: (_, locProvider, __) {
                if ((locProvider.address?.isNotEmpty ?? false) && !widget.isEnableUpdate) {
                  final parsed = AddressModel.parseFormattedAddress(locProvider.address);
                  if (widget.streetNumberController.text.isEmpty && parsed.street.isNotEmpty) {
                    widget.streetNumberController.text = parsed.street;
                  }
                  if ((widget.areaLocalityController?.text.isEmpty ?? false) && parsed.area.isNotEmpty) {
                    widget.areaLocalityController!.text = parsed.area;
                  }
                  if ((widget.pinCodeController?.text.isEmpty ?? false) && parsed.pinCode.isNotEmpty) {
                    widget.pinCodeController!.text = parsed.pinCode;
                  }
                }
                return const SizedBox.shrink();
              },
            ),

            // Contact Person Name *
            _buildFieldLabel(context, 'Contact Person Name', isRequired: true),
            const SizedBox(height: 6),
            CustomTextFieldWidget(
              hintText: 'Enter contact person name',
              isShowBorder: true,
              isShowPrefixIcon: true,
              prefixIconUrl: Icons.person_outline,
              inputType: TextInputType.name,
              controller: widget.contactPersonNameController,
              focusNode: widget.nameNode,
              nextFocus: widget.numberNode,
              inputAction: TextInputAction.next,
              capitalization: TextCapitalization.words,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            // Contact Number *
            _buildFieldLabel(context, 'Contact Number', isRequired: true),
            const SizedBox(height: 6),
            PhoneNumberFieldWidget(
              onValueChange: widget.onValueChange,
              countryCode: widget.countryCode,
              phoneNumberTextController: widget.contactPersonNumberController,
              phoneFocusNode: widget.numberNode,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            // House / Flat / Door Number *
            _buildFieldLabel(context, 'House / Flat / Door Number', isRequired: true),
            const SizedBox(height: 6),
            CustomTextFieldWidget(
              hintText: 'e.g., 502, 24-18-11',
              isShowBorder: true,
              isShowPrefixIcon: true,
              prefixIconUrl: Icons.home_outlined,
              inputType: TextInputType.streetAddress,
              inputAction: TextInputAction.next,
              focusNode: widget.houseNode,
              nextFocus: widget.florNode,
              controller: widget.houseNumberController,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            // Apartment / Building / Community Name
            _buildFieldLabel(context, 'Apartment / Building / Community Name'),
            const SizedBox(height: 6),
            CustomTextFieldWidget(
              hintText: 'e.g., My Home Avatar, Green Avenue',
              isShowBorder: true,
              isShowPrefixIcon: true,
              prefixIconUrl: Icons.apartment_outlined,
              inputType: TextInputType.streetAddress,
              inputAction: TextInputAction.next,
              controller: widget.apartmentNameController,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            // Tower / Block & Floor Number
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(context, 'Tower / Block'),
                      const SizedBox(height: 6),
                      CustomTextFieldWidget(
                        hintText: 'e.g., B',
                        isShowBorder: true,
                        isShowPrefixIcon: true,
                        prefixIconUrl: Icons.domain_outlined,
                        inputType: TextInputType.text,
                        inputAction: TextInputAction.next,
                        controller: widget.towerBlockController,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Dimensions.paddingSizeDefault),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(context, 'Floor Number'),
                      const SizedBox(height: 6),
                      CustomTextFieldWidget(
                        hintText: 'e.g., 5',
                        isShowBorder: true,
                        isShowPrefixIcon: true,
                        prefixIconUrl: Icons.layers_outlined,
                        inputType: TextInputType.text,
                        inputAction: TextInputAction.next,
                        focusNode: widget.florNode,
                        nextFocus: widget.stateNode,
                        controller: widget.florNumberController,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            // Street / Road & Area / Locality *
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(context, 'Street / Road'),
                      const SizedBox(height: 6),
                      CustomTextFieldWidget(
                        hintText: 'e.g., Housing Board Colony Rd',
                        isShowBorder: true,
                        isShowPrefixIcon: true,
                        prefixIconUrl: Icons.add_road_outlined,
                        inputType: TextInputType.streetAddress,
                        inputAction: TextInputAction.next,
                        focusNode: widget.stateNode,
                        controller: widget.streetNumberController,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Dimensions.paddingSizeDefault),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(context, 'Area / Locality', isRequired: true),
                      const SizedBox(height: 6),
                      CustomTextFieldWidget(
                        hintText: 'e.g., Kukatpally',
                        isShowBorder: true,
                        isShowPrefixIcon: true,
                        prefixIconUrl: Icons.location_on_outlined,
                        inputType: TextInputType.streetAddress,
                        inputAction: TextInputAction.next,
                        controller: widget.areaLocalityController,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            // Landmark & Gate Number (Optional)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(context, 'Landmark'),
                      const SizedBox(height: 6),
                      CustomTextFieldWidget(
                        hintText: 'e.g., Near Metro Station',
                        isShowBorder: true,
                        isShowPrefixIcon: true,
                        prefixIconUrl: Icons.map_outlined,
                        inputType: TextInputType.text,
                        inputAction: TextInputAction.next,
                        controller: widget.landmarkController,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Dimensions.paddingSizeDefault),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(context, 'Gate Number', isOptional: true),
                      const SizedBox(height: 6),
                      CustomTextFieldWidget(
                        hintText: 'e.g., Gate 2',
                        isShowBorder: true,
                        isShowPrefixIcon: true,
                        prefixIconUrl: Icons.door_sliding_outlined,
                        inputType: TextInputType.text,
                        inputAction: TextInputAction.next,
                        controller: widget.gateNumberController,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            // PIN Code *
            _buildFieldLabel(context, 'PIN Code', isRequired: true),
            const SizedBox(height: 6),
            CustomTextFieldWidget(
              hintText: 'e.g., 500072',
              isShowBorder: true,
              isShowPrefixIcon: true,
              prefixIconUrl: Icons.location_on_outlined,
              inputType: TextInputType.number,
              inputAction: TextInputAction.next,
              controller: widget.pinCodeController,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            // Delivery Instructions (Optional)
            _buildFieldLabel(context, 'Delivery Instructions', isOptional: true),
            const SizedBox(height: 6),
            StatefulBuilder(
              builder: (ctx, setInstrState) => Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextField(
                    controller: widget.deliveryInstructionsController,
                    maxLength: 200,
                    maxLines: 3,
                    onChanged: (_) => setInstrState(() {}),
                    style: poppinsRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'e.g., Call me before entering, Hand over to security, etc.',
                      hintStyle: poppinsRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(ctx).hintColor,
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(bottom: 36),
                        child: Icon(Icons.article_outlined, color: Theme.of(ctx).hintColor, size: 20),
                      ),
                      filled: true,
                      fillColor: Theme.of(ctx).cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Theme.of(ctx).dividerColor.withValues(alpha: 0.4)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Theme.of(ctx).dividerColor.withValues(alpha: 0.4)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.deliveryInstructionsController?.text.length ?? 0}/200',
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                      color: Theme.of(ctx).hintColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
          ],
        ]),
      )
    );
  }

  Widget _buildFieldLabel(BuildContext context, String label, {bool isRequired = false, bool isOptional = false}) {
    return RichText(
      text: TextSpan(
        text: label,
        style: poppinsSemiBold.copyWith(
          fontSize: Dimensions.fontSizeDefault,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
        children: [
          if (isRequired)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          if (isOptional)
            TextSpan(
              text: ' (Optional)',
              style: poppinsRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: Theme.of(context).hintColor,
              ),
            ),
        ],
      ),
    );
  }
}

class _AddressLabelAsWidget extends StatelessWidget {
  final LocationProvider locationProvider;
  final TextEditingController? customLabelController;
  const _AddressLabelAsWidget({required this.locationProvider, this.customLabelController});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return Consumer<LocationProvider>(
      builder: (_, loc, __) {
        final types = loc.getAllAddressType;
        final bool isOtherSelected = types.isNotEmpty &&
            loc.selectAddressIndex >= 0 &&
            loc.selectAddressIndex < types.length &&
            types[loc.selectAddressIndex].toLowerCase() == 'other';

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              'Label As',
              style: poppinsSemiBold.copyWith(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontSize: Dimensions.fontSizeDefault,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: List.generate(types.length, (index) {
                final type = types[index];
                final isSelected = loc.selectAddressIndex == index;
                final IconData icon = type.toLowerCase() == 'home'
                    ? Icons.home_outlined
                    : (type.toLowerCase().contains('work') ? Icons.work_outline : Icons.more_horiz_rounded);
                final String label = type.toLowerCase().contains('work') ? 'Work' : getTranslated(type.toLowerCase(), context);

                return InkWell(
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onTap: () => loc.updateAddressIndex(index, true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected ? primary : Theme.of(context).dividerColor.withValues(alpha: 0.4),
                      ),
                      color: isSelected ? primary : Theme.of(context).cardColor,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 17, color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: poppinsMedium.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            if (isOtherSelected && customLabelController != null) ...[
              const SizedBox(height: Dimensions.paddingSizeSmall),
              CustomTextFieldWidget(
                hintText: "Enter label name (e.g., Friend's Place)",
                isShowBorder: true,
                isShowPrefixIcon: true,
                prefixIconUrl: Icons.label_outline,
                inputType: TextInputType.text,
                controller: customLabelController,
              ),
            ],
            const SizedBox(height: Dimensions.paddingSizeDefault),
          ],
        );
      },
    );
  }
}
