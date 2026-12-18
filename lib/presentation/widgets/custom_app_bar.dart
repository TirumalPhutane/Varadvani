import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:varadvani/core/extensions/extension.dart';
import 'package:varadvani/core/helper/guide_ids.dart';
import 'package:varadvani/presentation/widgets/guide_overlay.dart';
import 'package:varadvani/theme/color_code.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.isFromHome = false,
    this.isShowLeading = false,
  });

  final String title;
  final bool? isFromHome;
  final bool? isShowLeading;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: context.theme.scaffoldBackgroundColor,
      centerTitle: true,
      leadingWidth: isFromHome! ? 50 : 50,
      title: Text(
        title,
        style: TextStyle(
          fontSize: isFromHome! ? 24 : 20,
          fontFamily: 'Gotu',
          fontWeight: FontWeight.bold,
          color: isFromHome!
              ? Color(ColorCode.orange)
              : context.colors.onSurface,
        ),
      ),
      leading: isShowLeading!
          ? Builder(
              builder: (context) => InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                onTap: () {
                  Scaffold.of(context).openDrawer();
                },
                child: Padding(
                  padding: const EdgeInsets.only(left: 15),
                  child: GuideOverlay(
                    featureId: GuideIds.menu,
                    title: context.l10n.menu,
                    description: context.l10n.guide_menu_desc,
                    tapTarget: SvgPicture.asset(
                      'assets/svg/menu.svg',
                      colorFilter: ColorFilter.mode(
                        context.colors.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                    child: SvgPicture.asset(
                      'assets/svg/menu.svg',
                      colorFilter: ColorFilter.mode(
                        context.colors.onSurface,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            )
          : InkWell(
              onTap: () => Navigator.pop(context),
              child: Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Transform.rotate(
                  angle: 180 * math.pi / 180,
                  child: SvgPicture.asset(
                    'assets/svg/arrow.svg',
                    colorFilter: ColorFilter.mode(
                      context.colors.onSurface,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
