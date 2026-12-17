import 'dart:collection';
import 'dart:ui';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_grocery/common/enums/footer_type_enum.dart';
import 'package:flutter_grocery/common/enums/order_type_enum.dart';
import 'package:flutter_grocery/common/models/config_model.dart';
import 'package:flutter_grocery/common/models/delivery_info_model.dart';
import 'package:flutter_grocery/common/providers/localization_provider.dart';
import 'package:flutter_grocery/common/widgets/custom_app_bar_widget.dart';
import 'package:flutter_grocery/common/widgets/custom_loader_widget.dart';
import 'package:flutter_grocery/common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import 'package:flutter_grocery/common/widgets/custom_shadow_widget.dart';
import 'package:flutter_grocery/common/widgets/custom_single_child_list_widget.dart';
import 'package:flutter_grocery/common/widgets/footer_web_widget.dart';
import 'package:flutter_grocery/common/widgets/not_login_widget.dart';
import 'package:flutter_grocery/common/widgets/web_app_bar_widget.dart';
import 'package:flutter_grocery/features/address/domain/models/address_model.dart';
import 'package:flutter_grocery/features/address/providers/location_provider.dart';
import 'package:flutter_grocery/features/auth/providers/auth_provider.dart';
import 'package:flutter_grocery/features/checkout/domain/models/check_out_model.dart';
import 'package:flutter_grocery/features/checkout/widgets/add_address_dialog.dart';
import 'package:flutter_grocery/features/checkout/widgets/delivery_address_widget.dart';
import 'package:flutter_grocery/features/checkout/widgets/details_widget.dart';
import 'package:flutter_grocery/features/checkout/widgets/place_order_button_widget.dart';
import 'package:flutter_grocery/features/order/enums/delivery_charge_type.dart';
import 'package:flutter_grocery/features/order/providers/image_note_provider.dart';
import 'package:flutter_grocery/features/order/providers/order_provider.dart';
import 'package:flutter_grocery/features/splash/providers/splash_provider.dart';
import 'package:flutter_grocery/helper/checkout_helper.dart';
import 'package:flutter_grocery/helper/date_converter_helper.dart';
import 'package:flutter_grocery/helper/price_converter_helper.dart';
import 'package:flutter_grocery/helper/responsive_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/utill/color_resources.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/images.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

class CheckoutScreen extends StatefulWidget {
  final double amount;
  final String? orderType;
  final double? discount;
  final double? couponDiscount;
  final String? couponCode;
  final String freeDeliveryType;
  final double? tax;
  final double? weight;
  const CheckoutScreen({super.key, required this.amount, required this.orderType, required this.discount, required this.couponDiscount,  required this.couponCode,required this.freeDeliveryType, required this.tax, required this.weight});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey();
  final ScrollController scrollController = ScrollController();
  final GlobalKey dropDownKey = GlobalKey();
  final TextEditingController searchController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  GoogleMapController? _mapController;
  List<Branches>? _branches = [];
  bool _loading = true;
  Set<Marker> _markers = HashSet<Marker>();
  Set<Polyline> _polylines = HashSet<Polyline>();
  late bool _isLoggedIn;
  List<PaymentMethod> _activePaymentList = [];
  late bool selfPickup;


  LatLng? _currentCustomerLatLng;

  LatLng _getMapTargetLatLng(OrderProvider orderProvider, LocationProvider locationProvider) {
    final addresses = locationProvider.addressList;
    if (addresses != null && addresses.isNotEmpty) {
      final int idx = (orderProvider.addressIndex >= 0 && orderProvider.addressIndex < addresses.length)
          ? orderProvider.addressIndex
          : 0;
      final addr = addresses[idx];
      final double? lat = double.tryParse(addr.latitude ?? '');
      final double? lng = double.tryParse(addr.longitude ?? '');
      if (lat != null && lng != null) {
        return LatLng(lat, lng);
      }
    }
    if (_currentCustomerLatLng != null) {
      return _currentCustomerLatLng!;
    }
    if (_branches != null && _branches!.isNotEmpty) {
      final branch = _branches![orderProvider.branchIndex.clamp(0, _branches!.length - 1)];
      final double? lat = double.tryParse(branch.latitude ?? '');
      final double? lng = double.tryParse(branch.longitude ?? '');
      if (lat != null && lng != null) {
        return LatLng(lat, lng);
      }
    }
    return const LatLng(17.3850, 78.4867);
  }

  @override
  void initState() {
    super.initState();

    initLoading();

  }




  @override
  Widget build(BuildContext context) {
    final AuthProvider authProvider = Provider.of<AuthProvider>(context, listen: false);
    final ConfigModel configModel = Provider.of<SplashProvider>(context, listen: false).configModel!;
    final SplashProvider splashProvider = Provider.of<SplashProvider>(context, listen: false);
    final OrderProvider orderProvider = Provider.of<OrderProvider>(context, listen: false);


    final bool isRoute = (_isLoggedIn || (configModel.isGuestCheckout! && authProvider.getGuestId() != null));


    double weightCharge = 0.0;
    if(widget.orderType == OrderType.delivery.name){
      weightCharge = CheckOutHelper.weightChargeCalculation(widget.weight, splashProvider.deliveryInfoModelList?[orderProvider.branchIndex]);
    }


    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        key: _scaffoldKey,
        resizeToAvoidBottomInset: true,
        appBar: (ResponsiveHelper.isDesktop(context)? const PreferredSize(preferredSize: Size.fromHeight(120), child: WebAppBarWidget())  : CustomAppBarWidget(title: getTranslated('checkout', context))) as PreferredSizeWidget?,
        body: isRoute ? Column(children: [

          Expanded(child: CustomScrollView(controller: scrollController, slivers: [

            SliverToBoxAdapter(child: Consumer<OrderProvider>(
              builder: (context, orderProvider, child) {

                double deliveryCharge = CheckOutHelper.getDeliveryCharge(
                  freeDeliveryType: widget.freeDeliveryType,
                  orderAmount: widget.amount, distance: orderProvider.distance, discount: widget.discount ?? 0, configModel: configModel,
                );

                orderProvider.setDeliveryCharge(deliveryCharge, notify: false);
                orderProvider.getCheckOutData?.copyWith(deliveryCharge: orderProvider.deliveryCharge, orderNote: _noteController.text);

                return Consumer<LocationProvider>(builder: (context, address, child) => Column(children: [

                  Center(child: SizedBox(width: Dimensions.webScreenWidth, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 6, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                      if (configModel.googleMapStatus ?? false) Container(
                        height: 360,
                        margin: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                          vertical: Dimensions.paddingSizeSmall,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Theme.of(context).cardColor,
                          border: Border.all(color: Theme.of(context).hintColor.withValues(alpha: 0.3)),
                        ),
                        child: Stack(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Consumer<LocationProvider>(
                              builder: (context, locationProvider, _) {
                                final LatLng target = _getMapTargetLatLng(orderProvider, locationProvider);
                                return GoogleMap(
                                  minMaxZoomPreference: const MinMaxZoomPreference(0, 18),
                                  mapType: MapType.normal,
                                  initialCameraPosition: CameraPosition(target: target, zoom: 14),
                                  zoomControlsEnabled: true,
                                  zoomGesturesEnabled: true,
                                  scrollGesturesEnabled: true,
                                  rotateGesturesEnabled: true,
                                  tiltGesturesEnabled: true,
                                  gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                                    Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
                                  },
                                  myLocationEnabled: true,
                                  myLocationButtonEnabled: false,
                                  markers: _markers,
                                  polylines: _polylines,
                                  onTap: (LatLng tappedPoint) async {
                                    final addresses = locationProvider.addressList;
                                    if (addresses != null && addresses.isNotEmpty) {
                                      final int idx = (orderProvider.addressIndex >= 0 && orderProvider.addressIndex < addresses.length)
                                          ? orderProvider.addressIndex
                                          : 0;
                                      addresses[idx].latitude = tappedPoint.latitude.toString();
                                      addresses[idx].longitude = tappedPoint.longitude.toString();
                                    }
                                    _setMarkers(orderProvider.branchIndex, customTitle: 'Selected Location', focusTarget: tappedPoint);
                                    _mapController?.animateCamera(CameraUpdate.newLatLng(tappedPoint));
                                    final String address = await locationProvider.getAddressFromGeocode(tappedPoint);
                                    if (address.isNotEmpty && mounted) {
                                      if (addresses != null && addresses.isNotEmpty) {
                                        final int idx = (orderProvider.addressIndex >= 0 && orderProvider.addressIndex < addresses.length)
                                            ? orderProvider.addressIndex
                                            : 0;
                                        addresses[idx].address = address;
                                        orderProvider.setAddressIndex(idx);
                                      }
                                    }
                                  },
                                  onMapCreated: (GoogleMapController controller) async {
                                    await Geolocator.requestPermission();
                                    _mapController = controller;
                                    _loading = false;
                                    _setMarkers(orderProvider.branchIndex);
                                    _locateCurrentCustomer(moveCamera: false);
                                  },
                                );
                              },
                            ),
                          ),
                          // Top-right: Locate Me (current GPS) button
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Material(
                              color: Theme.of(context).cardColor,
                              elevation: 3,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => _locateCurrentCustomer(moveCamera: true),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Icon(
                                    Icons.my_location_rounded,
                                    size: 20,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Bottom-left: Change Location pill button
                          Positioned(
                            bottom: 12,
                            left: 12,
                            child: Material(
                              color: Theme.of(context).primaryColor,
                              elevation: 3,
                              borderRadius: BorderRadius.circular(20),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () async {
                                  await showDialog(
                                    context: context,
                                    builder: (_) => const AddAddressDialogWidget(),
                                  );
                                  if (mounted) {
                                    _currentCustomerLatLng = null;
                                    _setMarkers(orderProvider.branchIndex);
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.edit_location_alt_rounded, size: 16, color: Colors.white),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Change Location',
                                        style: poppinsMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Top-right: Locate Me (current GPS) button
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Material(
                              color: Theme.of(context).cardColor,
                              elevation: 3,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => _locateCurrentCustomer(moveCamera: true),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Icon(
                                    Icons.my_location_rounded,
                                    size: 20,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Bottom-left: Change Location pill button
                          Positioned(
                            bottom: 12,
                            left: 12,
                            child: Material(
                              color: Theme.of(context).primaryColor,
                              elevation: 3,
                              borderRadius: BorderRadius.circular(20),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () async {
                                  await showDialog(
                                    context: context,
                                    builder: (_) => const AddAddressDialogWidget(),
                                  );
                                  if (mounted) {
                                    _currentCustomerLatLng = null;
                                    _setMarkers(orderProvider.branchIndex);
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.edit_location_alt_rounded, size: 16, color: Colors.white),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Change Location',
                                        style: poppinsMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _loading ? Center(child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                          )) : const SizedBox(),
                        ]),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),

                      //if(orderProvider.orderType != OrderType.takeAway && splashProvider.deliveryInfoModel != null && (splashProvider.deliveryInfoModel!.deliveryChargeByArea?.isNotEmpty ?? false) && splashProvider.deliveryInfoModel?.deliveryChargeSetup?.deliveryChargeType == 'area')...[

                      if(CheckOutHelper.getDeliveryChargeType() == DeliveryChargeType.area.name && !(widget.orderType == OrderType.self_pickup.name))...[
                        Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                          child: Text(
                            getTranslated('zip_area', context),
                            style: poppinsSemiBold.copyWith(
                              fontSize: ResponsiveHelper.isDesktop(context) ? Dimensions.fontSizeLarge : Dimensions.fontSizeDefault,
                            ),
                          ),
                        ),
                        const SizedBox(height: Dimensions.paddingSizeSmall),

                        Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                          child: Consumer<SplashProvider>(builder: (context, splashProvider, child) {
                            return Row(children: [

                              Expanded(child: DropdownButtonHideUnderline(child: DropdownButton2<String>(
                                key: dropDownKey,
                                iconStyleData: IconStyleData(icon: Icon(Icons.keyboard_arrow_down_rounded, color: Theme.of(context).hintColor)),
                                isExpanded: true,
                                hint: Text(
                                  getTranslated('search_or_select_zip_code_area', context),
                                  style: poppinsRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).hintColor),
                                ),
                                selectedItemBuilder: (BuildContext context) {
                                  return (splashProvider.deliveryInfoModelList?[orderProvider.branchIndex].deliveryChargeByArea ?? []).map<Widget>((DeliveryChargeByArea item) {
                                    return Row(children: [

                                      Text(item.areaName ?? "",
                                        style: poppinsSemiBold.copyWith(
                                          fontSize: Dimensions.fontSizeDefault,
                                          color: Theme.of(context).textTheme.bodyMedium?.color,
                                        ),
                                      ),

                                      Text(" (${PriceConverterHelper.convertPrice(context, item.deliveryCharge ?? 0)})",
                                        style: poppinsRegular.copyWith(
                                          fontSize: Dimensions.fontSizeDefault,
                                          color: Theme.of(context).hintColor,
                                        ),
                                      ),

                                    ]);
                                  }).toList();
                                },

                                items: (splashProvider.deliveryInfoModelList?[orderProvider.branchIndex].deliveryChargeByArea ?? [])
                                    .map((DeliveryChargeByArea item) => DropdownMenuItem<String>(

                                  value: item.id.toString(),
                                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

                                    Text(item.areaName ?? "", style: poppinsRegular.copyWith(
                                      fontSize: Dimensions.fontSizeDefault,
                                      color: Theme.of(context).textTheme.bodyMedium?.color,
                                    )),

                                    Text(" (${PriceConverterHelper.convertPrice(context, item.deliveryCharge ?? 0)})",
                                      style: poppinsRegular.copyWith(
                                        fontSize: Dimensions.fontSizeDefault,
                                        color: Theme.of(context).hintColor,
                                      ),
                                    ),

                                  ]),
                                )).toList(),

                                value: orderProvider.selectedAreaID == null ? null
                                    : splashProvider.deliveryInfoModelList?[orderProvider.branchIndex].deliveryChargeByArea!.firstWhere((area) => area.id == orderProvider.selectedAreaID).id.toString(),

                                onChanged: (String? value) {
                                  orderProvider.setAreaID(areaID: int.parse(value!));
                                  double deliveryCharge;
                                  deliveryCharge = CheckOutHelper.getDeliveryCharge(
                                    freeDeliveryType: widget.freeDeliveryType,
                                    orderAmount: widget.amount,
                                    distance: orderProvider.distance,
                                    discount: widget.discount ?? 0,
                                    configModel: configModel,
                                  );

                                  orderProvider.setDeliveryCharge(deliveryCharge);
                                },

                                dropdownSearchData: DropdownSearchData(
                                  searchController: searchController,
                                  searchInnerWidgetHeight: 50,
                                  searchInnerWidget: Container(
                                    height: 50,
                                    padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall, left: Dimensions.paddingSizeSmall, right: Dimensions.paddingSizeSmall),
                                    child: TextFormField(
                                      controller: searchController,
                                      expands: true,
                                      maxLines: null,
                                      decoration: InputDecoration(
                                        isDense: true,
                                        contentPadding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                                        hintText: getTranslated('search_zip_area_name', context),
                                        hintStyle: const TextStyle(fontSize: Dimensions.fontSizeSmall),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
                                        ),
                                      ),
                                    ),
                                  ),

                                  searchMatchFn: (item, searchValue) {
                                    DeliveryChargeByArea areaItem = (splashProvider.deliveryInfoModelList?[orderProvider.branchIndex].deliveryChargeByArea ?? [])
                                        .firstWhere((element) => element.id.toString() == item.value);
                                    return areaItem.areaName?.toLowerCase().contains(searchValue.toLowerCase()) ?? false;
                                  },
                                ),
                                buttonStyleData: ButtonStyleData(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Theme.of(context).hintColor.withValues(alpha: 0.5)),
                                    borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
                                  ),
                                  padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
                                ),

                              ))),


                            ]);
                          }),
                        ),
                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                      ],

                      DeliveryAddressWidget(selfPickup: selfPickup),
                      // Time Slot
                      CustomShadowWidget(
                        margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall, vertical: Dimensions.paddingSizeDefault),
                        child: Align(
                          alignment: Provider.of<LocalizationProvider>(context, listen: false).isLtr
                              ? Alignment.topLeft : Alignment.topRight,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeSmall),
                              child: Text(
                                getTranslated('delivery_date', context),
                                style: poppinsMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
                              ),
                            ),

                            CustomSingleChildListWidget(
                                scrollDirection: Axis.horizontal,
                                itemCount: orderProvider.getDeliveryDateList().length,
                                itemBuilder: (index) {
                                  final DateTime deliveryDate = orderProvider.getDeliveryDateList()[index];
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 2),
                                    child: InkWell(
                                      onTap: ()=> orderProvider.updateDateSlot(index),
                                      child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [

                                        Radio<int>(
                                          value: index,
                                          groupValue: orderProvider.selectDateSlot,
                                          onChanged: (value) {
                                            if (value != null) {
                                              orderProvider.updateDateSlot(value);
                                            }
                                          },
                                        ),
                                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                                        Text(
                                          DateConverterHelper.deliveryDayDate(deliveryDate),
                                          style: poppinsRegular.copyWith(
                                            color: index == orderProvider.selectDateSlot
                                                ? Theme.of(context).primaryColor
                                                : Theme.of(context).textTheme.bodyLarge?.color,
                                          ),
                                        ),
                                        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                                      ],
                                      ),
                                    ),
                                  );
                                }
                            ),
                            const SizedBox(height: Dimensions.paddingSizeDefault),

                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: Dimensions.paddingSizeDefault,
                                  vertical: Dimensions.paddingSizeSmall,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
                                  border: Border.all(
                                    color: Theme.of(context).primaryColor.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: ColorResources.headerYellow,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.access_time_rounded,
                                        color: ColorResources.mainTextNavyBlack,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: Dimensions.paddingSizeSmall),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Delivery Timing: 8:30 AM – 11:30 AM',
                                            style: poppinsSemiBold.copyWith(
                                              fontSize: Dimensions.fontSizeDefault,
                                              color: Theme.of(context).primaryColor,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Note: Orders are delivered between 8:30 AM and 11:30 AM on your selected day.\nCut-off: Tue 8:00 AM (for Wed) • Sat 8:00 AM (for Sun).',
                                            style: poppinsRegular.copyWith(
                                              fontSize: Dimensions.fontSizeSmall,
                                              color: Theme.of(context).textTheme.bodyMedium?.color,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: Dimensions.paddingSizeSmall),
                          ]),
                        ),
                      ),

                      if(!ResponsiveHelper.isDesktop(context)) DetailsWidget(
                        paymentList: _activePaymentList,
                        noteController: _noteController,
                        weightCharge: weightCharge,
                      ),

                    ])),

                    if(ResponsiveHelper.isDesktop(context)) Expanded(
                      flex: 4, child: Column(children: [
                      DetailsWidget(paymentList: _activePaymentList, noteController: _noteController, weightCharge: weightCharge),

                      SizedBox(height: Dimensions.paddingSizeSmall),

                      Padding( padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                        child: PlaceOrderButtonWidget(discount: widget.discount ?? 0.0, couponDiscount: widget.couponDiscount, tax: widget.tax, scrollController: scrollController, dropdownKey: dropDownKey, weight: weightCharge),
                      ),
                    ]),
                    ),
                  ],
                  ))),

                ],
                ));
              },
            )),


            const FooterWebWidget(footerType: FooterType.sliver),
          ])),

          if(!ResponsiveHelper.isDesktop(context)) Center(child: PlaceOrderButtonWidget(discount: widget.discount ?? 0.0, couponDiscount: widget.couponDiscount, tax: widget.tax, scrollController: scrollController, dropdownKey: dropDownKey, weight: weightCharge)),
        ]) : const NotLoggedInWidget(),
      ),
    );
  }

  Future<void> initLoading() async {
    final OrderProvider orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final SplashProvider splashProvider = Provider.of<SplashProvider>(context, listen: false);
    final LocationProvider locationProvider = Provider.of<LocationProvider>(context, listen: false);
    final AuthProvider authProvider = Provider.of<AuthProvider>(context, listen: false);
    final OrderImageNoteProvider orderImageNoteProvider = Provider.of<OrderImageNoteProvider>(context, listen: false);

    orderProvider.clearPrevData();
    orderImageNoteProvider.onPickImage(context, true, isUpdate: false);
    splashProvider.getOfflinePaymentMethod(true);

    _isLoggedIn = authProvider.isLoggedIn();

    selfPickup = CheckOutHelper.isSelfPickup(orderType: widget.orderType ?? '');
    orderProvider.setOrderType(widget.orderType, notify: false);
    orderProvider.setAreaID(isUpdate: false, isReload: true);
    orderProvider.setDeliveryCharge(null, notify: false);

    double weightCharge = 0.0;
    if(widget.orderType == OrderType.delivery.name){
      weightCharge = CheckOutHelper.weightChargeCalculation(widget.weight, splashProvider.deliveryInfoModelList?[orderProvider.branchIndex]);
    }

    orderProvider.setCheckOutData = CheckOutModel(
      orderType: widget.orderType,
      deliveryCharge: 0,
      weightCharge: weightCharge,
      freeDeliveryType: widget.freeDeliveryType,
      amount: widget.amount,
      placeOrderDiscount: widget.discount,
      couponCode: widget.couponCode, orderNote: null,
    );


    if(_isLoggedIn || CheckOutHelper.isGuestCheckout()) {
      orderProvider.setAddressIndex(-1, notify: false);
      orderProvider.initializeTimeSlot();
      _branches = splashProvider.configModel!.branches;

      await locationProvider.initAddressList();
      AddressModel? lastOrderedAddress;

      if(_isLoggedIn && widget.orderType == 'delivery') {
        lastOrderedAddress = await  locationProvider.getLastOrderedAddress();
      }

      if (_branches != null && _branches!.isNotEmpty) {
        int matchedBranchIndex = -1;
        final AddressModel? candidateAddress = lastOrderedAddress ??
            ((locationProvider.addressList?.isNotEmpty ?? false) ? locationProvider.addressList!.first : null);
        if (candidateAddress != null) {
          for (int i = 0; i < _branches!.length; i++) {
            if (CheckOutHelper.isBranchAvailable(
              branches: _branches!,
              selectedBranch: _branches![i],
              selectedAddress: candidateAddress,
            )) {
              matchedBranchIndex = i;
              break;
            }
          }
        }
        if (matchedBranchIndex == -1 && _branches!.length > 1) {
          final int hydIdx = _branches!.indexWhere((b) => (b.name ?? '').toLowerCase().contains('hyderabad'));
          if (hydIdx != -1) {
            matchedBranchIndex = hydIdx;
          }
        }
        if (matchedBranchIndex != -1 && matchedBranchIndex != orderProvider.branchIndex) {
          orderProvider.setBranchIndex(matchedBranchIndex);
        }
      }

      CheckOutHelper.selectDeliveryAddressAuto(orderType: widget.orderType, isLoggedIn: (_isLoggedIn || CheckOutHelper.isGuestCheckout()), lastAddress: lastOrderedAddress);
      if (mounted) {
        _setMarkers(orderProvider.branchIndex);
      }
    }
    _activePaymentList = CheckOutHelper.getActivePaymentList(configModel: splashProvider.configModel!);
    final List<PaymentMethod> onlinePayments = splashProvider.configModel?.activePaymentMethodList ?? [];
    if (onlinePayments.isNotEmpty && orderProvider.selectedPaymentMethod == null) {
      final PaymentMethod preferredMethod = onlinePayments.firstWhere(
        (m) => (m.getWay ?? '').toLowerCase().contains('razor'),
        orElse: () => onlinePayments.first,
      );
      orderProvider.savePaymentMethod(index: null, method: preferredMethod, isUpdate: true);
    }

  }


  Future<void> _locateCurrentCustomer({bool moveCamera = true}) async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return;
      }
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;
      final LatLng customerPos = LatLng(position.latitude, position.longitude);
      setState(() {
        _currentCustomerLatLng = customerPos;
      });
      final LocationProvider locationProvider = Provider.of<LocationProvider>(context, listen: false);
      if (locationProvider.addressList == null || locationProvider.addressList!.isEmpty) {
        locationProvider.updatePosition(
          CameraPosition(target: customerPos),
          true,
          null,
        );
      }
      await _setMarkers(
        Provider.of<OrderProvider>(context, listen: false).branchIndex,
        focusTarget: moveCamera ? customerPos : null,
      );
    } catch (e) {
      debugPrint('Locate customer error: $e');
    }
  }

  Future<Uint8List> _createRapidoCustomerPin() async {
    const double size = 64;
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));
    const Offset center = Offset(size / 2, size / 2);

    // Outer Rapido-style soft pulse halo
    canvas.drawCircle(
      center,
      28,
      Paint()..color = const Color(0xFF1A73E8).withValues(alpha: 0.22),
    );
    // Crisp white ring
    canvas.drawCircle(
      center,
      16,
      Paint()..color = Colors.white,
    );
    // Vibrant blue center dot
    canvas.drawCircle(
      center,
      11,
      Paint()..color = const Color(0xFF1A73E8),
    );

    final uiImage = await recorder.endRecording().toImage(size.toInt(), size.toInt());
    final ByteData? byteData = await uiImage.toByteData(format: ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<void> _setMarkers(int selectedIndex, {String? customTitle, LatLng? focusTarget}) async {
    final OrderProvider orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final LocationProvider locationProvider = Provider.of<LocationProvider>(context, listen: false);
    final LatLng deliveryTarget = _getMapTargetLatLng(orderProvider, locationProvider);

    final Uint8List deliveryPinBytes = await _convertAssetToUnit8List(Images.restaurantMarker, width: 50);
    final Uint8List customerPinBytes = await _createRapidoCustomerPin();

    final addresses = locationProvider.addressList;
    String markerTitle = customTitle ?? 'Delivery Address';
    String? markerSnippet;
    if (customTitle == null && addresses != null && addresses.isNotEmpty) {
      final int idx = (orderProvider.addressIndex >= 0 && orderProvider.addressIndex < addresses.length)
          ? orderProvider.addressIndex
          : 0;
      markerTitle = addresses[idx].addressType ?? 'Delivery Address';
      markerSnippet = addresses[idx].address;
    }

    _markers = HashSet<Marker>();
    _markers.add(Marker(
      markerId: const MarkerId('selected_address'),
      position: deliveryTarget,
      infoWindow: InfoWindow(title: markerTitle, snippet: markerSnippet),
      icon: BitmapDescriptor.bytes(deliveryPinBytes),
    ));

    _polylines = HashSet<Polyline>();
    if (_currentCustomerLatLng != null) {
      _markers.add(Marker(
        markerId: const MarkerId('customer_current_location'),
        position: _currentCustomerLatLng!,
        anchor: const Offset(0.5, 0.5),
        infoWindow: const InfoWindow(title: 'You are here', snippet: 'Your current location'),
        icon: BitmapDescriptor.bytes(customerPinBytes),
      ));

      // Draw a dotted line between customer's current location and selected delivery address
      // Using segmented polylines ensures dotted appearance across Android, iOS, and Web.
      const int dotCount = 16;
      for (int i = 0; i < dotCount; i++) {
        final double t1 = i / dotCount;
        final double t2 = (i + 0.45) / dotCount;
        final LatLng p1 = LatLng(
          _currentCustomerLatLng!.latitude + (deliveryTarget.latitude - _currentCustomerLatLng!.latitude) * t1,
          _currentCustomerLatLng!.longitude + (deliveryTarget.longitude - _currentCustomerLatLng!.longitude) * t1,
        );
        final LatLng p2 = LatLng(
          _currentCustomerLatLng!.latitude + (deliveryTarget.latitude - _currentCustomerLatLng!.latitude) * t2,
          _currentCustomerLatLng!.longitude + (deliveryTarget.longitude - _currentCustomerLatLng!.longitude) * t2,
        );
        _polylines.add(Polyline(
          polylineId: PolylineId('dot_$i'),
          points: [p1, p2],
          color: const Color(0xFF006B6B),
          width: 4,
          patterns: [PatternItem.dot, PatternItem.gap(8)],
        ));
      }
    }

    final LatLng cameraTarget = focusTarget ?? deliveryTarget;
    if (_mapController != null) {
      _mapController?.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: cameraTarget, zoom: ResponsiveHelper.isMobile() ? 14 : 16),
      ));
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<Uint8List> _convertAssetToUnit8List(String imagePath, {int width = 50}) async {
    ByteData data = await rootBundle.load(imagePath);
    Codec codec = await instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
    FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ImageByteFormat.png))!.buffer.asUint8List();
  }


}


