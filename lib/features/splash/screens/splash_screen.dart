import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/enums/data_source_enum.dart';
import 'package:flutter_grocery/common/enums/notification_type.dart';
import 'package:flutter_grocery/common/models/config_model.dart';
import 'package:flutter_grocery/common/models/notification_body.dart';
import 'package:flutter_grocery/common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import 'package:flutter_grocery/helper/custom_snackbar_helper.dart';
import 'package:flutter_grocery/helper/maintenance_helper.dart';
import 'package:flutter_grocery/helper/notification_helper.dart';
import 'package:flutter_grocery/helper/responsive_helper.dart';
import 'package:flutter_grocery/features/auth/providers/auth_provider.dart';
import 'package:flutter_grocery/common/providers/cart_provider.dart';
import 'package:flutter_grocery/features/splash/providers/splash_provider.dart';
import 'package:flutter_grocery/helper/route_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/main.dart';
import 'package:flutter_grocery/utill/app_constants.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/images.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  StreamSubscription<List<ConnectivityResult>>? subscription;
  NotificationBody? notificationBody;
  bool isNotLoaded = true;
  VideoPlayerController? _controller;
  bool _isVideoFinished = false;
  VoidCallback? _pendingNavigation;
  Timer? _fallbackTimer;

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    subscription?.cancel();
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    _initVideo();
    triggerFirebaseNotification();
    _checkConnectivity();

    Provider.of<SplashProvider>(context, listen: false).initSharedData();
    Provider.of<CartProvider>(context, listen: false).getCartData();
    _route();
  }

  void _initVideo() {
    _controller = VideoPlayerController.asset('assets/video/splash_video.mp4')
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
          _controller?.setLooping(false);
          _controller?.setVolume(0.0);
          _controller?.play();
        }
      }).catchError((error) {
        if (kDebugMode) {
          print('Splash video error: $error');
        }
      });

    _controller?.addListener(_videoListener);

    // Fallback timer matching the 3-second splash video
    _fallbackTimer = Timer(const Duration(milliseconds: 3000), () {
      _markVideoFinished();
    });
  }

  void _videoListener() {
    if (_controller != null && _controller!.value.isInitialized) {
      if (_controller!.value.position >= _controller!.value.duration &&
          _controller!.value.duration > Duration.zero) {
        _markVideoFinished();
      }
    }
  }

  void _markVideoFinished() {
    if (!_isVideoFinished && mounted) {
      _isVideoFinished = true;
      if (_pendingNavigation != null) {
        final nav = _pendingNavigation!;
        _pendingNavigation = null;
        nav();
      }
    }
  }

  void _navigateWhenReady(VoidCallback navigationAction) {
    if (_isVideoFinished) {
      navigationAction();
    } else {
      _pendingNavigation = navigationAction;
    }
  }

  Future<void> triggerFirebaseNotification() async {
    try {
      final RemoteMessage? remoteMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (remoteMessage != null) {
        notificationBody =
            NotificationHelper.convertNotification(remoteMessage.data);
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }

  void _route() {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
        context, listen: false);
    splashProvider.initConfig(context, source: DataSourceEnum.local).then((
        configModel) async {
      if (configModel != null) {
        _onConfigAction(configModel, splashProvider, Get.context!);
      } else {
        Future.delayed(const Duration(seconds: 2)).then((_) {
          if (mounted) {
            showCustomSnackBarHelper(
              AppConstants.baseUrl.contains('YOUR_BASE_URL_HERE')
                  ? 'Please set AppConstants.baseUrl in app_constants.dart to your Admin Panel URL'
                  : 'Unable to connect to server: ${AppConstants.baseUrl}',
              isError: true,
            );
            _navigateWhenReady(() {
              // if (splashProvider.showIntro()) {
              //   RouteHelper.getOnboardingScreen(action: RouteAction.pushNamedAndRemoveUntil);
              // } else {
                RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
              // }
            });
          }
        });
      }
    });
  }

  void _onConfigAction(ConfigModel? configModel, SplashProvider splashProvider,
      BuildContext context) {
    if (configModel != null) {
      splashProvider.getDeliveryInfo();
      splashProvider.initializeScreenList();

      double minimumVersion = 0.0;
      if (Platform.isAndroid) {
        if (splashProvider.configModel?.playStoreConfig?.minVersion != null) {
          minimumVersion =
              splashProvider.configModel?.playStoreConfig?.minVersion ??
                  AppConstants.appVersion;
        }
      } else if (Platform.isIOS) {
        if (splashProvider.configModel?.appStoreConfig?.minVersion != null) {
          minimumVersion =
              splashProvider.configModel?.appStoreConfig?.minVersion ??
                  AppConstants.appVersion;
        }
      }
      Future.delayed(const Duration(milliseconds: 5)).then((_) {
        if (AppConstants.appVersion < minimumVersion &&
            !ResponsiveHelper.isWeb()) {
          _navigateWhenReady(() {
            RouteHelper.getUpdateRoute(action: RouteAction.pushNamedAndRemoveUntil);
          });
        }
        else {
          if (MaintenanceHelper.isMaintenanceModeEnable(configModel) &&
              MaintenanceHelper.isCustomerMaintenanceEnable(configModel)) {
            if (mounted) {
              _navigateWhenReady(() {
                RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
              });
            }
          }
          else if (notificationBody != null) {
            _navigateWhenReady(() {
              notificationRoute();
            });
          } else if (Provider.of<AuthProvider>(Get.context!, listen: false).isLoggedIn()) {
            Provider.of<AuthProvider>(Get.context!, listen: false).updateToken();
            _navigateWhenReady(() {
              RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
            });
          } else {
            // if (Provider
            //     .of<SplashProvider>(Get.context!, listen: false)
            //     .showIntro()) {
            //   _navigateWhenReady(() {
            //     RouteHelper.getOnboardingScreen(action: RouteAction.pushNamedAndRemoveUntil);
            //   });
            // } else {
              _navigateWhenReady(() {
                RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
              });
            // }
          }
        }
      });
    }
  }

  void _checkConnectivity() {
    bool isFirst = true;
    subscription = Connectivity().onConnectivityChanged.listen((
        List<ConnectivityResult> result) {
      bool isConnected = result.contains(ConnectivityResult.wifi) ||
          result.contains(ConnectivityResult.mobile);

      if ((isFirst && !isConnected) || !isFirst && context.mounted) {
        showCustomSnackBarHelper(getTranslated(
            isConnected ? 'connected' : 'no_internet_connection', Get.context!),
            isError: !isConnected);

        if (isConnected && ModalRoute.of(Get.context!)?.settings.name == RouteHelper.splash) {
          _route();
        }
      }
      isFirst = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: const Color(0xFFF9E01A),
        body: Consumer<SplashProvider>(
          builder: (context, splashProvider, _) {
            if (splashProvider.configModel != null && isNotLoaded) {
              isNotLoaded = false;
              _onConfigAction(
                  splashProvider.configModel, splashProvider, context);
            }
            return SizedBox.expand(
              child: _controller != null && _controller!.value.isInitialized
                  ? FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _controller!.value.size.width,
                        height: _controller!.value.size.height,
                        child: VideoPlayer(_controller!),
                      ),
                    )
                  : const SizedBox.shrink(),
            );
          },
        ),
      ),
    );
  }

  void notificationRoute() {
    if (notificationBody?.type?.isNotEmpty ?? false) {
      NotificationType? notificationType = getNotificationTypeEnum(notificationBody?.type);

      switch (notificationType) {
        case NotificationType.order:
          RouteHelper.getOrderDetailsRoute(notificationBody?.orderId.toString(), action: RouteAction.pushNamedAndRemoveUntil);
          break;
        case NotificationType.message:
          RouteHelper.getChatRoute(
              orderId: notificationBody?.orderId.toString() ?? "",
            senderType: notificationBody?.senderType ?? "admin",
            userName: notificationBody?.userName ?? "",
            profileImage: notificationBody?.userImage ?? "",
            isAppBar: true, action: RouteAction.pushNamedAndRemoveUntil
          );
          break;
        case NotificationType.general:
          RouteHelper.getNotificationScreen(action: RouteAction.pushNamedAndRemoveUntil);
          break;
        case NotificationType.wallet:
          RouteHelper.getWalletRoute(status: '', action: RouteAction.pushNamedAndRemoveUntil);
          break;
        case null:
          debugPrint('==============Notification type does not exist============${notificationBody?.type}');
          RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
      }
    }
  }
}


class SplashLogoWidget extends StatelessWidget {
  const SplashLogoWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          Image.asset(
            Images.appLogo,
            width: 100,
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),
        ],
      ),
    );
  }
}
