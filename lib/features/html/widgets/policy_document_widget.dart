import 'package:flutter/material.dart';
import 'package:flutter_grocery/features/html/data/seawala_docs_data.dart';
import 'package:flutter_grocery/utill/color_resources.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/styles.dart';

class PolicyDocumentWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? badgeText;
  final String? illustration;
  final List<DocSection> sections;

  const PolicyDocumentWidget({
    super.key,
    required this.title,
    required this.subtitle,
    this.badgeText,
    this.illustration,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;
    final textPrimary = theme.textTheme.bodyLarge?.color;
    final textSecondary = theme.textTheme.bodyMedium?.color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (illustration != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.asset(
                illustration!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
        ],

        // Header Card
        Container(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                ColorResources.primaryDeepTeal,
                ColorResources.primaryDarkOcean,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.18),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (badgeText != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: ColorResources.headerYellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badgeText!,
                    style: poppinsSemiBold.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                      color: ColorResources.mainTextNavyBlack,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Text(
                title,
                style: poppinsBold.copyWith(
                  fontSize: 20,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: poppinsRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Colors.white.withValues(alpha: 0.85),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        // Document Sections
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: sections.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final section = sections[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.shadowColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: ColorResources.headerYellow,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          section.title,
                          style: poppinsSemiBold.copyWith(
                            fontSize: Dimensions.fontSizeLarge,
                            color: primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...section.blocks.map((block) {
                    if (block.isSubheading) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 4),
                        child: Text(
                          block.text,
                          style: poppinsSemiBold.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: textPrimary,
                          ),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        block.text,
                        style: poppinsRegular.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: textSecondary,
                          height: 1.55,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        // Footer Tagline
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primary.withValues(alpha: 0.18)),
          ),
          child: Text(
            SeawalaDocsData.tagline,
            textAlign: TextAlign.center,
            style: poppinsMedium.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: primary,
            ),
          ),
        ),
      ],
    );
  }
}
