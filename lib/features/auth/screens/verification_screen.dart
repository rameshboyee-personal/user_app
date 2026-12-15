import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/widgets/app_version_widget.dart';
import 'package:flutter_grocery/common/enums/footer_type_enum.dart';
import 'package:flutter_grocery/common/models/config_model.dart';
import 'package:flutter_grocery/common/enums/app_mode_enum.dart';
import 'package:flutter_grocery/common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import 'package:flutter_grocery/features/auth/domain/models/user_log_data.dart';
import 'package:flutter_grocery/features/auth/enum/from_page_enum.dart';
import 'package:flutter_grocery/features/auth/enum/verification_type_enum.dart';
import 'package:flutter_grocery/features/auth/providers/verification_provider.dart';
import 'package:flutter_grocery/helper/auth_helper.dart';
import 'package:flutter_grocery/helper/custom_snackbar_helper.dart';
import 'package:flutter_grocery/helper/email_checker_helper.dart';
import 'package:flutter_grocery/helper/phone_number_checker_helper.dart';
import 'package:flutter_grocery/helper/responsive_helper.dart';
import 'package:flutter_grocery/helper/route_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/features/auth/providers/auth_provider.dart';
import 'package:flutter_grocery/features/splash/providers/splash_provider.dart';
import 'package:flutter_grocery/main.dart';
import 'package:flutter_grocery/utill/app_constants.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/images.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:flutter_grocery/common/widgets/custom_app_bar_widget.dart';
import 'package:flutter_grocery/common/widgets/custom_button_widget.dart';
import 'package:flutter_grocery/common/widgets/custom_directionality_widget.dart';
import 'package:flutter_grocery/common/widgets/custom_loader_widget.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';

class VerificationScreen extends StatefulWidget {
  final String userInput;
  final String fromPage;
  final String? session;
  const VerificationScreen({super.key,this.session, required this.userInput, required this.fromPage});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final TextEditingController inputPinTextController = TextEditingController();

  @override
  void initState() {
    final VerificationProvider verificationProvider = Provider.of<VerificationProvider>(context, listen: false);
    verificationProvider.startVerifyTimer();
    verificationProvider.updateVerificationCode('', 6, isUpdate: false);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    double width = MediaQuery.of(context).size.width;
    final Size size = MediaQuery.of(context).size;
    final isPhone = EmailCheckerHelper.isNotValid(widget.userInput);
    final ConfigModel? config = Provider.of<SplashProvider>(context, listen: false).configModel;
    final bool isFirebaseOTP = AuthHelper.isFirebaseVerificationEnable(config);
    String userInput = widget.userInput;
    if(!userInput.contains('+') && isPhone) {
      userInput = '+${widget.userInput.replaceAll(' ', '')}';
    }
    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        extendBodyBehindAppBar: !ResponsiveHelper.isDesktop(context),
        backgroundColor: Theme.of(context).cardColor,
        appBar: (ResponsiveHelper.isDesktop(context)
            ? const PreferredSize(preferredSize: Size.fromHeight(120), child: WebAppBarWidget())
            : AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leadingWidth: 40,
                leading: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10, top: 8),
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
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor.withValues(alpha: 0.9),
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
                        child: const Icon(Icons.arrow_back_ios_new_rounded, size: 13, color: Color(0xFF004B4B)),
                      ),
                    ),
                  ),
                ),
              )) as PreferredSizeWidget?,
        body: Stack(
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  Expanded(child: Container(color: const Color(0xFFFCD702))),
                  Expanded(child: Container(color: const Color(0xFF06566B))),
                ],
              ),
            ),
            Positioned.fill(
              child: SafeArea(
                bottom: false,
                child: Image.asset(
                  Images.otpBg,
                  width: double.infinity,
                  fit: ResponsiveHelper.isDesktop(context) ? BoxFit.cover : BoxFit.fitWidth,
                  alignment: Alignment.topCenter,
                ),
              ),
            ),
            SafeArea(child: CustomScrollView(slivers: [

          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: ResponsiveHelper.isDesktop(context)
                  ? const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge)
                  : const EdgeInsets.fromLTRB(28, 16, 28, 32),
              child: Align(
                alignment: ResponsiveHelper.isDesktop(context) ? Alignment.center : Alignment.bottomCenter,
                child: SizedBox(
                  child: Consumer<VerificationProvider>(builder: (context, verificationProvider, child) => Container(
                    width: !ResponsiveHelper.isMobile() ? 450 : (width > 420 ? 380 : width),
                    margin: !ResponsiveHelper.isMobile() ? const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge) : null,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeLarge : 18,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: Theme.of(context).brightness == Brightness.dark
                                  ? [
                                      Theme.of(context).cardColor.withValues(alpha: 0.85),
                                      Theme.of(context).cardColor.withValues(alpha: 0.72),
                                    ]
                                  : [
                                      Colors.white.withValues(alpha: 0.76),
                                      Colors.white.withValues(alpha: 0.56),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.65),
                              width: 1.5,
                            ),
                          ),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [

                      Image.asset(
                        isPhone ? Images.phoneVerificationBackgroundIcon : Images.emailVerificationBackgroundIcon,
                        width: 64, height: 64,
                      ),
                      const SizedBox(height: 12),

                      Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Center(child: Text(
                          '${getTranslated('we_have_sent_verification_code', context)} ${widget.userInput.substring(0, 6)}****${widget.userInput.substring(widget.userInput.length - 3)}',
                          textAlign: TextAlign.center,
                          style: poppinsRegular.copyWith(color: Theme.of(context).textTheme.bodyMedium?.color),
                        )),
                      ),

                if((AppMode.demo == AppConstants.appMode && !isFirebaseOTP) || verificationProvider.isStaticOtp)
                  Padding(padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: Text(getTranslated('for_demo_purpose_use', context), style: poppinsMedium.copyWith(
                      color: Theme.of(context).disabledColor,
                    )),
                  ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: Dimensions.paddingSizeDefault),
                  child: PinCodeTextField(
                    controller: inputPinTextController,
                    length: 6,
                      appContext: context,
                      obscureText: false,
                      enabled: true,
                      keyboardType: TextInputType.number,
                      animationType: AnimationType.fade,
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        fieldHeight: 46,
                        fieldWidth: 38,
                        borderWidth: 1,
                        borderRadius: BorderRadius.circular(10),
                        selectedColor: Theme.of(context).primaryColor.withValues(alpha: .2),
                        selectedFillColor: Colors.white,
                        inactiveFillColor: Theme.of(context).cardColor,
                        inactiveColor: Theme.of(context).primaryColor.withValues(alpha: .2),
                        activeColor: Theme.of(context).primaryColor.withValues(alpha: .4),
                        activeFillColor: Theme.of(context).cardColor,
                      ),
                      animationDuration: const Duration(milliseconds: 300),
                      backgroundColor: Colors.transparent,
                      enableActiveFill: true,
                      onChanged: (query)=> verificationProvider.updateVerificationCode(query, 6),
                      beforeTextPaste: (text) {
                        return true;
                      },
                    ),
                  ),



                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      int? days, hours, minutes, seconds;

                      Duration duration = Duration(seconds: verificationProvider.currentTime ?? 0);
                      days = duration.inDays;
                      hours = duration.inHours - days * 24;
                      minutes = duration.inMinutes - (24 * days * 60) - (hours * 60);
                      seconds = duration.inSeconds - (24 * days * 60 * 60) - (hours * 60 * 60) - (minutes * 60);

                      return Column(children: [
                        Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, runSpacing: 2, children: [
                          Text(getTranslated('did_not_receive_the_code', context), style: poppinsMedium.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: .75),
                          )),

                          verificationProvider.resendLoadingStatus ? CustomLoaderWidget(
                            color: Theme.of(context).primaryColor,
                          ) : TextButton(
                            onPressed: verificationProvider.currentTime! > 0 ? null :  () async {

                              if(widget.fromPage != FromPage.forget.name){
                                await verificationProvider.sendVerificationCode(context, config,
                                  userInput, type: isPhone ? VerificationType.phone.name : VerificationType.email.name, fromPage: widget.fromPage
                                );
                              }else{
                                bool isNumber = EmailCheckerHelper.isNotValid(userInput);
                                if(isNumber && isFirebaseOTP){
                                  verificationProvider.firebaseVerifyPhoneNumber(context, userInput, widget.fromPage, isForgetPassword: true);
                                }else{
                                  await authProvider.forgetPassword(userInput, isNumber? VerificationType.phone.name : VerificationType.email.name,
                                  ).then((value) {

                                    verificationProvider.startVerifyTimer();
                                    if (value.isSuccess) {
                                      showCustomSnackBarHelper(getTranslated('resend_code_successful', Get.context!), isError: false);
                                    } else {
                                      showCustomSnackBarHelper(value.message!);
                                    }

                                  });
                                }
                              }

                                // if (widget.fromSignUp) {
                                //   await verificationProvider.sendVerificationCode(config, SignUpModel(phone: widget.emailAddress, email: widget.emailAddress));
                                //   verificationProvider.startVerifyTimer();
                                //
                                // } else {
                                //   if(isFirebaseOTP) {
                                //     verificationProvider.firebaseVerifyPhoneNumber('${widget.emailAddress?.trim()}', isForgetPassword: true);
                                //
                                //   }else{
                                //     await authProvider.forgetPassword(widget.emailAddress).then((value) {
                                //       verificationProvider.startVerifyTimer();
                                //
                                //       if (value.isSuccess) {
                                //         showCustomSnackBarHelper('resend_code_successful', isError: false);
                                //       } else {
                                //         showCustomSnackBarHelper(value.message!);
                                //       }
                                //     });
                                //   }
                                // }

                              },
                              child: CustomDirectionalityWidget(
                                child: Text((verificationProvider.currentTime != null && verificationProvider.currentTime! > 0)
                                    ? '${getTranslated('resend', context)} (${minutes > 0 ? '${minutes}m :' : ''}${seconds}s)'
                                    : getTranslated('resend_it', context), textAlign: TextAlign.end,
                                    style: poppinsMedium.copyWith(
                                      color: verificationProvider.currentTime != null && verificationProvider.currentTime! > 0 ?
                                      Theme.of(context).disabledColor : Theme.of(context).primaryColor.withValues(alpha: .6),
                                    ),),
                              ),
                            ),
                          ],
                        ) ,
                        const SizedBox(height: 16),

                        (verificationProvider.isEnableVerificationCode && !verificationProvider.resendLoadingStatus) ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
                          child: SizedBox(width: 200, child: CustomButtonWidget(
                            isLoading: verificationProvider.isLoading || (isFirebaseOTP && authProvider.isLoading),
                            buttonText: getTranslated('verify', context),
                            onPressed: () {
                              if (widget.fromPage == FromPage.otp.name) {
                                if(isPhone){
                                  verificationProvider.verifyPhoneForOtp(userInput).then((value){
                                    final (responseModel, _) = value;
                                    if(responseModel != null && responseModel.isSuccess) {
                                      if (authProvider.isActiveRememberMe) {
                                        String userCountryCode = PhoneNumberCheckerHelper.getCountryCode(userInput)!;
                                        authProvider.saveUserNumberAndPassword(UserLogData(
                                          countryCode:  userCountryCode,
                                          phoneNumber: PhoneNumberCheckerHelper.getPhoneNumber(userInput, userCountryCode),
                                          email: null,
                                          password: null,
                                          loginType: FromPage.otp.name,
                                        ));
                                      } else {
                                        authProvider.clearUserLogData();
                                      }
                                      RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
                                    }
                                  });
                                }
                              }else if (widget.fromPage == FromPage.login.name) {
                                if(AuthHelper.isCustomerVerificationEnable(config)){
                                  if(isPhone && isFirebaseOTP){
                                    authProvider.firebaseOtpLogin(
                                      context, phoneNumber: userInput,
                                      session: '${widget.session}',
                                      otp: verificationProvider.verificationCode,
                                    );
                                  }else if(isPhone && AuthHelper.isPhoneVerificationEnable(config)){
                                    verificationProvider.verifyPhone(userInput.trim()).then((value) {
                                      if (value.isSuccess) {
                                        if (authProvider.isActiveRememberMe) {
                                          String userCountryCode = PhoneNumberCheckerHelper.getCountryCode(userInput)!;
                                          authProvider.saveUserNumberAndPassword(UserLogData(
                                            countryCode:  userCountryCode,
                                            phoneNumber: PhoneNumberCheckerHelper.getPhoneNumber(userInput, userCountryCode),
                                            email: null,
                                            password: null,
                                            loginType: FromPage.login.name,
                                          ));
                                        } else {
                                          authProvider.clearUserLogData();
                                        }
                                        RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
                                      }
                                    });
                                  }else if(!isPhone && AuthHelper.isEmailVerificationEnable(config)){
                                    verificationProvider.verifyEmail(userInput).then((value) {
                                      if (value.isSuccess) {
                                        if (authProvider.isActiveRememberMe) {
                                          authProvider.saveUserNumberAndPassword(UserLogData(
                                            countryCode:  null,
                                            phoneNumber: null,
                                            email: userInput,
                                            password: null,
                                            loginType: FromPage.login.name,
                                          ));
                                        }
                                        RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
                                      }
                                    });
                                  }
                                }
                              }else if(widget.fromPage == FromPage.profile.name){

                                String type = isPhone ? 'phone': 'email';
                                verificationProvider.verifyProfileInfo(userInput, type, widget.session).then((value){
                                  if(value.isSuccess) {
                                    RouteHelper.getProfileEditRoute(action: RouteAction.pushNamedAndRemoveUntil);
                                  }
                                });

                              }else {
                                if(isFirebaseOTP && isPhone) {
                                  authProvider.firebaseOtpLogin(
                                    context,
                                    phoneNumber: userInput,
                                    session: '${widget.session}',
                                    otp: verificationProvider.verificationCode,
                                    isForgetPassword: true,
                                  );
                                }else{
                                  verificationProvider.verifyToken(widget.userInput).then((value) {
                                    if(value.isSuccess) {
                                      RouteHelper.getNewPassRoute(widget.userInput, verificationProvider.verificationCode, action: RouteAction.pushReplacement);
                                    }else {
                                      showCustomSnackBarHelper(value.message!);
                                    }
                                  });
                                }

                              }
                            },
                          )),
                        ) : const SizedBox.shrink(),
                        const SizedBox(height: 12),

                      ]);
                    }
                  ),
                  const SizedBox(height: 8),
                  const Center(child: AppVersionWidget(color: Colors.black54)),
                ],
              ),
                        ),
                      ),
                    ),
            )),
          )))),

          const FooterWebWidget(footerType: FooterType.sliver),
        ])),
          ],
        ),
      ),
    );
  }
}
