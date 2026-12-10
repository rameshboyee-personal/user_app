import 'package:flutter/material.dart';
import 'package:flutter_grocery/helper/route_helper.dart';
import 'package:flutter_grocery/common/providers/cart_provider.dart';
import 'package:flutter_grocery/utill/color_resources.dart';
import 'package:flutter_grocery/utill/images.dart';
import 'package:flutter_grocery/utill/styles.dart';
import 'package:provider/provider.dart';

class AppBarBaseWidget extends StatelessWidget implements PreferredSizeWidget{
  final String? title;
  const AppBarBaseWidget({super.key, this.title = ''});

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final Color fgColor = Theme.of(context).appBarTheme.foregroundColor ?? (isDarkTheme ? const Color(0xFFFFFDF7) : Theme.of(context).primaryColor);

    return AppBar(
      leading: Navigator.canPop(context) ?  IconButton(
        onPressed: () => Navigator.maybePop(context),
        icon: Icon(Icons.arrow_back, color: fgColor),
      ) : null,

      title: Text(title!, style: poppinsMedium.copyWith(color: fgColor)),
      centerTitle: true,
      backgroundColor: isDarkTheme ? Theme.of(context).cardColor : ColorResources.headerYellow,
      actions: [
        IconButton(
            icon: Stack(clipBehavior: Clip.none, children: [
              Image.asset(Images.cartIcon, color: fgColor, width: 25),
              Positioned(
                top: -7,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).primaryColor),
                  child: Text('${Provider.of<CartProvider>(context).cartList.length}',
                      style: TextStyle(color: Theme.of(context).cardColor, fontSize: 10)),
                ),
              ),
            ]),
            onPressed: () {
              RouteHelper.getCartScreen();
            }),
        IconButton(
            icon: Icon(Icons.search, size: 30, color: fgColor),
            onPressed: () {
              RouteHelper.getSearchProduct();
            }),
      ],
    );
  }

  @override

  Size get preferredSize => const Size(double.maxFinite, 50);
}
