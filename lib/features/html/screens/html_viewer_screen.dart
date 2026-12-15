import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/enums/footer_type_enum.dart';
import 'package:flutter_grocery/common/enums/html_type_enum.dart';
import 'package:flutter_grocery/common/widgets/custom_image_widget.dart';
import 'package:flutter_grocery/common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import 'package:flutter_grocery/helper/responsive_helper.dart';
import 'package:flutter_grocery/localization/app_localization.dart';
import 'package:flutter_grocery/features/splash/providers/splash_provider.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/images.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:flutter_grocery/common/widgets/app_bar_base_widget.dart';
import 'package:flutter_grocery/common/widgets/footer_web_widget.dart';
import 'package:flutter_grocery/common/widgets/web_app_bar_widget.dart';
import 'package:flutter_grocery/features/html/data/seawala_docs_data.dart';
import 'package:flutter_grocery/features/html/widgets/faq_expandable_widget.dart';
import 'package:flutter_grocery/features/html/widgets/policy_document_widget.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';

class HtmlViewerScreen extends StatelessWidget {
  final HtmlType htmlType;
  const HtmlViewerScreen({super.key, required this.htmlType});
  
  @override
  Widget build(BuildContext context) {
    final configModel = Provider.of<SplashProvider>(context, listen: false).configModel;
    String data = 'no_result_found';
    String appBarText = '';
    String imageUrl = '';

    switch (htmlType) {
      case HtmlType.termsAndCondition :
        data = configModel!.termsAndConditions?.description ?? '';
        imageUrl = configModel.termsAndConditions?.backgroundImageUrl ?? '';
        appBarText = 'terms_and_condition';
        break;
      case HtmlType.aboutUs :
        data = configModel!.aboutUs?.description ?? '';
        imageUrl = configModel.aboutUs?.backgroundImageUrl ?? '';
        appBarText = 'about_us';
        break;
      case HtmlType.privacyPolicy :
        data = configModel!.privacyPolicy?.description ?? '';
        imageUrl = configModel.privacyPolicy?.backgroundImageUrl ?? '';
        appBarText = 'privacy_policy';
        break;
      case HtmlType.faq:
        data = configModel!.faq?.description ?? '';
        imageUrl = configModel.faq?.backgroundImageUrl ?? '';
        appBarText = 'faq';
        break;
      case HtmlType.cancellationPolicy:
        data = configModel!.cancellationPolicy?.description ?? '';
        imageUrl = configModel.cancellationPolicy?.backgroundImageUrl ?? '';
        appBarText = 'cancellation_policy';
        break;
      case HtmlType.refundPolicy:
        data = configModel!.refundPolicy?.description ?? '';
        imageUrl = configModel.refundPolicy?.backgroundImageUrl ?? '';
        appBarText = 'refund_policy';
        break;
      case HtmlType.returnPolicy:
        data = configModel!.returnPolicy?.description ?? '';
        imageUrl = configModel.returnPolicy?.backgroundImageUrl ?? '';
        appBarText = 'return_policy';
        break;
    }


    final bool isCustomDocument = htmlType == HtmlType.faq ||
        htmlType == HtmlType.aboutUs ||
        htmlType == HtmlType.privacyPolicy ||
        htmlType == HtmlType.termsAndCondition;

    if(data.isNotEmpty) {
      data = data.replaceAll('href=', 'target="_blank" href=');
    }

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        appBar: (ResponsiveHelper.isDesktop(context)
            ? const PreferredSize(preferredSize: Size.fromHeight(120), child: WebAppBarWidget())
            : ResponsiveHelper.isMobilePhone() ? null : AppBarBaseWidget(
          title: appBarText.tr,
        )) as PreferredSizeWidget?,
        body: SingleChildScrollView(
          key: ValueKey<HtmlType>(htmlType),
          child: Column(children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: ResponsiveHelper.isDesktop(context)
                ? MediaQuery.of(context).size.height - 400 : MediaQuery.of(context).size.height),
            child: Container(
              width: 1170,
              color: Theme.of(context).canvasColor,
              child:  SingleChildScrollView(
                key: ValueKey<String>('inner_$htmlType'),
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                physics: const BouncingScrollPhysics(),
                child: Column(children: [
                  ResponsiveHelper.isDesktop(context)
                      ? Text(appBarText.tr, style: poppinsBold.copyWith(fontSize: 28,color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.6)))
                      : const SizedBox.shrink(),
                  if (!isCustomDocument) ...[
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    SizedBox(
                      height: ResponsiveHelper.isMobilePhone() ? 50 : 100, width: Dimensions.webScreenWidth,
                      child: ClipRRect(borderRadius: BorderRadius.circular(
                          Dimensions.paddingSizeSmall), child: CustomImageWidget(image: imageUrl),
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                  ],

                  Padding(
                    padding: ResponsiveHelper.isDesktop(context)
                        ? const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault,vertical: Dimensions.paddingSizeSmall)
                        : const EdgeInsets.all(4.0),
                    child: _buildDocumentBody(data),
                  ),
                ]),
              ),
            ),
          ),

          const FooterWebWidget(footerType: FooterType.nonSliver),

          ]),
        ),
      ),
    );
  }

  Widget _buildDocumentBody(String data) {
    switch (htmlType) {
      case HtmlType.faq:
        return const FaqExpandableWidget();
      case HtmlType.aboutUs:
        return const PolicyDocumentWidget(
          title: 'About SeaWala',
          subtitle: 'Bringing Nature’s Goodness to Your Table',
          badgeText: 'Our Story',
          illustration: Images.aboutIllustration,
          sections: SeawalaDocsData.aboutSections,
        );
      case HtmlType.privacyPolicy:
        return const PolicyDocumentWidget(
          title: 'Privacy Policy',
          subtitle: 'How SeaWala collects, uses, shares, stores, and protects your personal information.',
          badgeText: SeawalaDocsData.effectiveDate,
          illustration: Images.privacyIllustration,
          sections: SeawalaDocsData.privacySections,
        );
      case HtmlType.termsAndCondition:
        return const PolicyDocumentWidget(
          title: 'Terms & Conditions',
          subtitle: 'Terms governing your use of the SeaWala mobile application, website, and services.',
          badgeText: SeawalaDocsData.effectiveDate,
          illustration: Images.termsIllustration,
          sections: SeawalaDocsData.termsSections,
        );
      default:
        return Builder(
          builder: (context) => HtmlWidget(
            data,
            key: Key(htmlType.toString()),
            textStyle: poppinsRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color),
            onTapUrl: (String url) {
              return launchUrlString(url);
            },
          ),
        );
    }
  }
}
