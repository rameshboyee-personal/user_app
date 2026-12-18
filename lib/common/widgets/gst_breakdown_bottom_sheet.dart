import 'package:flutter/material.dart';
import 'package:flutter_grocery/common/models/config_model.dart';
import 'package:flutter_grocery/features/splash/providers/splash_provider.dart';
import 'package:flutter_grocery/helper/price_converter_helper.dart';
import 'package:flutter_grocery/localization/language_constraints.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:provider/provider.dart';

class GstInfoRowWidget extends StatelessWidget {
  final double taxableAmount;
  final double gstAmount;
  final bool isTaxIncluded;
  final TextStyle? titleStyle;
  final TextStyle? amountStyle;

  const GstInfoRowWidget({
    super.key,
    required this.taxableAmount,
    required this.gstAmount,
    required this.isTaxIncluded,
    this.titleStyle,
    this.amountStyle,
  });

  @override
  Widget build(BuildContext context) {
    final ConfigModel? configModel = Provider.of<SplashProvider>(context, listen: false).configModel;
    final String baseLabel = configModel?.displayTaxLabelWithRate ?? getTranslated('tax', context);
    final String label = isTaxIncluded ? '$baseLabel (${getTranslated('include', context)})' : baseLabel;

    return InkWell(
      onTap: () => showGstBreakdownBottomSheet(
        context,
        taxableAmount: taxableAmount,
        gstAmount: gstAmount,
        isTaxIncluded: isTaxIncluded,
      ),
      borderRadius: BorderRadius.circular(Dimensions.radiusSizeSmall),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: titleStyle ??
                        poppinsRegular.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 5),
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: Theme.of(context).hintColor,
                ),
              ],
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          Text(
            '${isTaxIncluded ? '' : '+ '}${PriceConverterHelper.convertPrice(context, gstAmount)}',
            textDirection: TextDirection.ltr,
            style: amountStyle ??
                poppinsRegular.copyWith(
                  fontSize: Dimensions.fontSizeLarge,
                ),
          ),
        ],
      ),
    );
  }
}

Future<void> showGstBreakdownBottomSheet(
  BuildContext context, {
  required double taxableAmount,
  required double gstAmount,
  required bool isTaxIncluded,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _GstBreakdownSheetContent(
      taxableAmount: taxableAmount,
      gstAmount: gstAmount,
      isTaxIncluded: isTaxIncluded,
    ),
  );
}

class _GstBreakdownSheetContent extends StatelessWidget {
  final double taxableAmount;
  final double gstAmount;
  final bool isTaxIncluded;

  const _GstBreakdownSheetContent({
    required this.taxableAmount,
    required this.gstAmount,
    required this.isTaxIncluded,
  });

  String _formatRate(double rate) {
    return rate == rate.truncateToDouble() ? rate.toInt().toString() : rate.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final ConfigModel? configModel = Provider.of<SplashProvider>(context, listen: false).configModel;
    final String taxLabel = configModel?.displayTaxLabel ?? 'GST';
    final bool hasGlobalPercent = (configModel?.globalTaxStatus ?? false) &&
        (configModel?.globalTaxAmount ?? 0) > 0 &&
        configModel?.globalTaxType == 'percent';

    final double effectiveRate = hasGlobalPercent
        ? configModel!.globalTaxAmount!
        : (taxableAmount > 0 ? ((gstAmount / taxableAmount) * 100) : 0.0);

    final String rateText = _formatRate(effectiveRate);
    final String halfRateText = _formatRate(effectiveRate / 2);

    // Split into CGST and SGST keeping the sum exact to 2 decimal places.
    final double cgstAmount = (gstAmount * 50).roundToDouble() / 100;
    final double sgstAmount = gstAmount - cgstAmount;

    final Color brandColor = Theme.of(context).primaryColor;
    final Color dividerColor = Theme.of(context).hintColor.withValues(alpha: 0.16);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).hintColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: brandColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.percent_rounded, size: 18, color: brandColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '$taxLabel Breakdown',
                      style: poppinsBold.copyWith(
                        fontSize: Dimensions.fontSizeLarge,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: Theme.of(context).hintColor),
                    splashRadius: 20,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              _BreakdownRow(
                label: 'Taxable Amount',
                value: PriceConverterHelper.convertPrice(context, taxableAmount),
              ),
              Divider(height: 18, thickness: 0.7, color: dividerColor),

              _BreakdownRow(
                label: '$taxLabel Rate',
                value: '$rateText%',
              ),
              Divider(height: 18, thickness: 0.7, color: dividerColor),

              _BreakdownRow(
                label: 'CGST ($halfRateText%)',
                value: PriceConverterHelper.convertPrice(context, cgstAmount),
              ),
              Divider(height: 18, thickness: 0.7, color: dividerColor),

              _BreakdownRow(
                label: 'SGST ($halfRateText%)',
                value: PriceConverterHelper.convertPrice(context, sgstAmount),
              ),
              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total $taxLabel',
                      style: poppinsBold.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: brandColor,
                      ),
                    ),
                    Text(
                      PriceConverterHelper.convertPrice(context, gstAmount),
                      textDirection: TextDirection.ltr,
                      style: poppinsBold.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: brandColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$taxLabel is calculated at $rateText% on the applicable taxable amount and is ${isTaxIncluded ? 'included in' : 'added to'} your order total.',
                      style: poppinsRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.75),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  final String label;
  final String value;

  const _BreakdownRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: poppinsRegular.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
          ),
        ),
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: poppinsMedium.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      ],
    );
  }
}
