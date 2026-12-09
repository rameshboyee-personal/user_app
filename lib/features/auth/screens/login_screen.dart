import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/enums/footer_type_enum.dart';
import 'package:flutter_grocery/common/models/config_model.dart';
import 'package:flutter_grocery/common/widgets/custom_pop_scope_widget.dart';
import 'package:flutter_grocery/features/auth/domain/models/user_log_data.dart';
import 'package:flutter_grocery/features/auth/enum/from_page_enum.dart';
import 'package:flutter_grocery/features/auth/enum/verification_type_enum.dart';
import 'package:flutter_grocery/features/auth/providers/verification_provider.dart';
import 'package:flutter_grocery/helper/phone_number_checker_helper.dart';
import 'package:flutter_grocery/helper/responsive_helper.dart';
import 'package:flutter_grocery/helper/route_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/features/auth/providers/auth_provider.dart';
import 'package:flutter_grocery/features/splash/providers/splash_provider.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/images.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:flutter_grocery/common/widgets/custom_button_widget.dart';
import 'package:flutter_grocery/helper/custom_snackbar_helper.dart';
import 'package:flutter_grocery/common/widgets/custom_text_field_widget.dart';
import 'package:flutter_grocery/common/widgets/footer_web_widget.dart';
import 'package:flutter_grocery/common/widgets/web_app_bar_widget.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final FocusNode _phoneFocus = FocusNode();
  TextEditingController? _phoneController;
  GlobalKey<FormState>? _formKeyLogin;
  String? countryCode;

  @override
  void initState() {
    super.initState();
    _initLoading();
  }

  @override
  void dispose() {
    _phoneController?.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    double width = MediaQuery.of(context).size.width;

    return Selector<SplashProvider, ConfigModel?>(
      selector: (ctx, splashProvider) => splashProvider.configModel,
      builder: (ctx, configModel, _) {
        return CustomPopScopeWidget(
          child: Scaffold(
            appBar: ResponsiveHelper.isDesktop(context)
                ? const PreferredSize(preferredSize: Size.fromHeight(120), child: WebAppBarWidget())
                : AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    leading: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: InkWell(
                        onTap: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            RouteHelper.getMainRoute();
                          }
                        },
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFE2E9EA).withValues(alpha: 0.8),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: Color(0xFF004B4B)),
                        ),
                      ),
                    ),
                    centerTitle: true,
                  ),
            body: SafeArea(
              child: CustomScrollView(slivers: [

                if(ResponsiveHelper.isDesktop(context)) const SliverToBoxAdapter(child: SizedBox(height: Dimensions.paddingSizeLarge)),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(ResponsiveHelper.isDesktop(context) ? 0 : Dimensions.paddingSizeLarge),
                    child: Center(
                      child: Container(
                        width: width > 540 ? 500 : width,
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveHelper.isDesktop(context) ? 40 : 20,
                          vertical: 26,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: const Color(0xFFE2E9EA).withValues(alpha: 0.8),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Consumer<AuthProvider>(
                          builder: (context, authProvider, child) => Form(
                            key: _formKeyLogin,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if(!ResponsiveHelper.isDesktop(context))
                                  const SizedBox(height: Dimensions.paddingSizeLarge),

                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Image.asset(
                                          Images.appLogo,
                                          height: 40,
                                          fit: BoxFit.scaleDown,
                                        ),
                                        const SizedBox(width: Dimensions.paddingSizeSmall),
                                        Text(
                                          getTranslated(configModel?.ecommerceName ?? 'Seawala', context),
                                          style: poppinsBold.copyWith(color: Theme.of(context).primaryColor, fontSize: 30),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                                Center(
                                  child: Text(
                                    getTranslated('welcome_back_!', context),
                                    style: poppinsSemiBold.copyWith(fontSize: 22),
                                  ),
                                ),
                                const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                                Center(
                                  child: Text(
                                    getTranslated('enter_your_phone_number_to_get_otp', context),
                                    textAlign: TextAlign.center,
                                    style: poppinsRegular.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: Theme.of(context).hintColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                                CustomTextFieldWidget(
                                  countryDialCode: countryCode,
                                  onCountryChanged: (CountryCode value) => countryCode = value.dialCode,
                                  hintText: getTranslated('number_hint', context),
                                  title: getTranslated('mobile_number', context),
                                  isShowBorder: true,
                                  focusNode: _phoneFocus,
                                  controller: _phoneController,
                                  inputType: TextInputType.phone,
                                  inputAction: TextInputAction.done,
                                  fillColor: Theme.of(context).brightness == Brightness.dark ? null : const Color(0xFFF9FBFA),
                                ),
                                const SizedBox(height: Dimensions.paddingSizeLarge),

                                InkWell(
                                  onTap: () => authProvider.onChangeRememberMeStatus(),
                                  child: Padding(
                                    padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                    child: Row(children: [
                                      Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: authProvider.isActiveRememberMe ? Theme.of(context).primaryColor : Theme.of(context).cardColor,
                                          border: Border.all(color: authProvider.isActiveRememberMe ? Colors.transparent : Theme.of(context).primaryColor),
                                          borderRadius: BorderRadius.circular(3),
                                        ),
                                        child: authProvider.isActiveRememberMe
                                            ? const Icon(Icons.done, color: Colors.white, size: 17)
                                            : const SizedBox.shrink(),
                                      ),
                                      const SizedBox(width: Dimensions.paddingSizeSmall),
                                      Text(
                                        getTranslated('remember_me', context),
                                        style: Theme.of(context).textTheme.displayMedium!.copyWith(
                                          fontSize: Dimensions.fontSizeExtraSmall,
                                          color: Theme.of(context).textTheme.bodyMedium?.color,
                                        ),
                                      ),
                                    ]),
                                  ),
                                ),
                                const SizedBox(height: Dimensions.paddingSizeLarge),

                                Consumer<VerificationProvider>(
                                  builder: (context, verificationProvider, child) {
                                    return CustomButtonWidget(
                                      isLoading: verificationProvider.isLoading,
                                      buttonText: getTranslated('get_otp', context),
                                      borderRadius: 25,
                                      height: 48,
                                      backgroundColor: const Color(0xFF004B4B),
                                      textStyle: poppinsBold.copyWith(fontSize: 15, color: Colors.white),
                                      onPressed: () async => _sendOtp(configModel, verificationProvider),
                                    );
                                  },
                                ),
                                const SizedBox(height: Dimensions.paddingSizeLarge),

                                if(configModel?.isGuestCheckout ?? false)...[
                                  Center(
                                    child: TextButton(
                                      onPressed: () => RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil),
                                      child: RichText(
                                        text: TextSpan(children: [
                                          TextSpan(
                                            text: '${getTranslated('continue_as_a', context)} ',
                                            style: poppinsRegular.copyWith(
                                              fontSize: Dimensions.fontSizeSmall,
                                              color: Theme.of(context).hintColor.withValues(alpha: 0.6),
                                            ),
                                          ),
                                          TextSpan(
                                            text: getTranslated('guest', context),
                                            style: poppinsRegular.copyWith(color: Theme.of(context).primaryColor),
                                          ),
                                        ]),
                                      ),
                                    ),
                                  ),
                                ],

                                const SizedBox(height: Dimensions.paddingSizeDefault),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const FooterWebWidget(footerType: FooterType.sliver),
              ]),
            ),
          ),
        );
      },
    );
  }

  void _initLoading() {
    final AuthProvider authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.onChangeLoadingStatus();

    _formKeyLogin = GlobalKey<FormState>();
    _phoneController = TextEditingController();

    authProvider.onChangeRememberMeStatus(value: false, isUpdate: false);

    UserLogData? userData = authProvider.getUserData();
    if(userData != null && userData.phoneNumber != null) {
      countryCode ??= userData.countryCode ?? '+91';
      _phoneController!.text = PhoneNumberCheckerHelper.getPhoneNumber(userData.phoneNumber ?? '', countryCode!) ?? '';
    } else {
      countryCode ??= '+91';
    }
  }

  Future<void> _sendOtp(ConfigModel? configModel, VerificationProvider verificationProvider) async {
    String rawPhone = _phoneController?.text.trim() ?? '';
    if (rawPhone.isEmpty) {
      showCustomSnackBarHelper(getTranslated('enter_phone_number', context));
      return;
    }

    String phoneWithCountryCode = (countryCode ?? '+91') + rawPhone;
    if (!PhoneNumberCheckerHelper.isPhoneValidWithCountryCode(phoneWithCountryCode)) {
      showCustomSnackBarHelper(getTranslated('invalid_phone_number', context));
      return;
    }

    await verificationProvider.sendVerificationCode(
      context,
      configModel,
      phoneWithCountryCode,
      type: VerificationType.phone.name,
      fromPage: FromPage.otp.name,
    );
  }
}
