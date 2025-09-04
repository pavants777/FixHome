import 'package:flutter/material.dart';
import 'package:fixhomebusiness/Constant/appAssets.dart';
import 'package:fixhomebusiness/Constant/sizeConfig.dart';
import 'package:fixhomebusiness/l10n/app_localizations.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool centerTitle;
  final List<Widget>? actions;
  final isLeading;

  const CustomAppBar({
    super.key,
    required this.title,
    this.centerTitle = false,
    this.actions,
    this.isLeading = false,
  });

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    return AppBar(
      leading : isLeading ? IconButton(onPressed: (){
        Navigator.pop(context);
      }, icon: Icon(Icons.arrow_back)) : null,
      title: Row(
        children: [
          isLeading ? Container() : SizedBox(width: 1 * SizeConfig.blockWidth),
          Image.asset(
            AppAssets.translogo,
            height: 8 * SizeConfig.blockHeight,
            width: 8 * SizeConfig.blockWidth,
          ),
          SizedBox(width: 3 * SizeConfig.blockWidth),
          Text(title),
        ],
      ),
      centerTitle: centerTitle,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
