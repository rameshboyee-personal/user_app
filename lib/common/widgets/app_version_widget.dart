import 'package:flutter/material.dart';
import 'package:flutter_grocery/utill/dimensions.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppVersionWidget extends StatelessWidget {
  final Color? color;
  const AppVersionWidget({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final String version = snapshot.data!.version;
        return Text(
          'Version $version',
          style: poppinsRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: color ?? Theme.of(context).hintColor,
          ),
        );
      },
    );
  }
}
