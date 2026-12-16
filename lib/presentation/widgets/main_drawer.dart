import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:varadvani/core/extensions/extension.dart';
import 'package:varadvani/core/service/app_info.dart';
import 'package:varadvani/l10n/app_localizations.dart';
import 'package:varadvani/core/routes/app_routes.dart';
import 'package:varadvani/theme/color_code.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final version = 'Version ${AppInfo.version}';
    final List<Map<String, dynamic>> drawerItems = [
      {
        'icon': SvgPicture.asset(
          'assets/svg/pratishthan.svg',
          height: 20,
          colorFilter: ColorFilter.mode(
            context.colors.onSurface,
            BlendMode.srcIn,
          ),
        ),
        'title': AppLocalizations.of(context)!.foundation,
        'route': AppRoutes.relatedWebsitesScreen,
      },
      {
        'icon': SvgPicture.asset(
          'assets/svg/book.svg',
          //height: 20,
          colorFilter: ColorFilter.mode(
            context.colors.onSurface,
            BlendMode.srcIn,
          ),
        ),
        'title': AppLocalizations.of(context)!.literary_works,
        'route': AppRoutes.literaryWorksScreen,
      },
      {
        'icon': SvgPicture.asset(
          'assets/svg/map.svg',
          //height: 20,
          colorFilter: ColorFilter.mode(
            context.colors.onSurface,
            BlendMode.srcIn,
          ),
        ),
        'title': AppLocalizations.of(context)!.book_availability,
        'route': AppRoutes.bookAvailabilityScreen,
      },
      {
        'icon': SvgPicture.asset(
          'assets/svg/picture.svg',
          //height: 20,
          colorFilter: ColorFilter.mode(
            context.colors.onSurface,
            BlendMode.srcIn,
          ),
        ),
        'title': AppLocalizations.of(context)!.photo_gallery,
        'route': AppRoutes.photoGallaryScreen,
      },
      {
        'icon': SvgPicture.asset(
          'assets/svg/video.svg',
          //height: 20,
          colorFilter: ColorFilter.mode(
            context.colors.onSurface,
            BlendMode.srcIn,
          ),
        ),
        'title': AppLocalizations.of(context)!.video,
        'route': AppRoutes.videosScreen,
      },
      {
        'icon': SvgPicture.asset(
          'assets/svg/exams.svg',
          //height: 20,
          colorFilter: ColorFilter.mode(
            context.colors.onSurface,
            BlendMode.srcIn,
          ),
        ),
        'title': AppLocalizations.of(context)!.exams,
        'route': AppRoutes.examsScreen,
      },
      {
        'icon': SvgPicture.asset(
          'assets/svg/award.svg',
          //height: 20,
          colorFilter: ColorFilter.mode(
            context.colors.onSurface,
            BlendMode.srcIn,
          ),
        ),
        'title': AppLocalizations.of(context)!.awards,
        'route': AppRoutes.relatedWebsitesScreen,
      },
      {
        'icon': SvgPicture.asset(
          'assets/svg/link.svg',
          //height: 20,
          colorFilter: ColorFilter.mode(
            context.colors.onSurface,
            BlendMode.srcIn,
          ),
        ),
        'title': AppLocalizations.of(context)!.related_websites,
        'route': AppRoutes.relatedWebsitesScreen,
      },
      {
        'icon': SvgPicture.asset(
          'assets/svg/settings.svg',
          height: 20,
          colorFilter: ColorFilter.mode(
            context.colors.onSurface,
            BlendMode.srcIn,
          ),
        ),
        'title': AppLocalizations.of(context)!.settings,
        'route': AppRoutes.settingsScreen,
      },
    ];

    return Drawer(
      backgroundColor: context.theme.cardColor,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 0, top: 20),
          child: Column(
            spacing: 0,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 25, right: 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      spacing: 10,
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 40, // Controls the size — increase for bigger
                          backgroundImage: AssetImage(
                            'assets/image/dasganu.jpeg',
                          ),
                          backgroundColor: Colors.transparent,
                        ),
                        Text(
                          AppLocalizations.of(context)!.dasganu_pratishthan,
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: 'Gotu',
                            fontWeight: FontWeight.bold,
                            color: Color(ColorCode.orange),
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 7,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Color(ColorCode.orange),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 5),
                child: Divider(
                  thickness: 0.5,
                  color: context.colors.onSurface.withValues(alpha: 0.4),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: drawerItems.length,
                  itemBuilder: (context, index) {
                    return index == 0 || index == 6
                        ? buildExpandableItem(
                            index,
                            drawerItems[index]['icon'],
                            drawerItems[index]['title'],
                            context,
                          )
                        : buildListItem(
                            context,
                            index,
                            drawerItems[index]['icon'],
                            drawerItems[index]['title'],
                            () => Navigator.pushNamed(
                              context,
                              drawerItems[index]['route'],
                            ),
                          );
                  },
                  separatorBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(left: 25, right: 25),
                    child: Divider(
                      thickness: 0.5,
                      color: context.colors.onSurface.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  version,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Mukta',
                    color: context.colors.onSurface.withValues(alpha: 0.5),
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget buildListItem(
  BuildContext context,
  int index,
  Widget icon,
  String title,
  VoidCallback ontap,
) {
  return ListTile(
    contentPadding: EdgeInsets.only(left: 25),
    leading: CircleAvatar(
      radius: 15,
      backgroundColor: context.colors.onSurface.withValues(alpha: 0.06),
      child: icon,
    ),
    title: Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontFamily: 'Mukta_medium',
        color: context.colors.onSurface,
        letterSpacing: 0,
      ),
    ),
    onTap: ontap,
    splashColor: Colors.transparent,
  );
}

Widget buildExpandableItem(
  int index,
  Widget icon,
  String title,
  //VoidCallback onTap,
  BuildContext context,
) {
  ExpansibleController controller = ExpansibleController();
  final ValueNotifier<bool> isExpanded = ValueNotifier(false);

  final List<Map<String, dynamic>> expandableItems = index == 0
      ? [
          {
            'title': AppLocalizations.of(context)!.about_foundation,
            'route': AppRoutes.aboutPratishthanScreen,
          },
          {
            'title': AppLocalizations.of(context)!.daily_schedule,
            'route': AppRoutes.dinkramScreen,
          },
          {
            'title': AppLocalizations.of(context)!.festivals,
            'route': AppRoutes.festivalsScreen,
          },
          {
            'title': AppLocalizations.of(context)!.sanjivan,
            'route': AppRoutes.sanjeevanScreen,
          },
          {
            'title': AppLocalizations.of(context)!.meditation_hall,
            'route': AppRoutes.dhyanMandirScreen,
          },
          {
            'title': AppLocalizations.of(context)!.board_of_trustees,
            'route': AppRoutes.vishwastaMandalScreen,
          },
          {
            'title': AppLocalizations.of(context)!.heritage_preservation,
            'route': AppRoutes.paramparaRakshanScreen,
          },
          {
            'title': AppLocalizations.of(context)!.other_departments,
            'route': AppRoutes.otherDepartmentsScreen,
          },
          {
            'title': AppLocalizations.of(context)!.how_to_reach,
            'route': AppRoutes.howToReachScreen,
          },
        ]
      : [
          {
            'title': AppLocalizations.of(context)!.dasganu_award,
            'route': AppRoutes.shreeDasganuAwardScreen,
          },
          {
            'title': AppLocalizations.of(context)!.anantshri_award,
            'route': AppRoutes.anantshreeAwardScreen,
          },
        ];

  return ExpansionTile(
    splashColor: Colors.transparent,
    controller: controller,
    onExpansionChanged: (expanded) => isExpanded.value = expanded,
    leading: ValueListenableBuilder<bool>(
      valueListenable: isExpanded,
      builder: (context, expanded, _) => CircleAvatar(
        radius: 15,
        backgroundColor: context.colors.onSurface.withValues(alpha: 0.06),
        child: icon,
      ),
    ),
    title: ValueListenableBuilder<bool>(
      valueListenable: isExpanded,
      builder: (context, expanded, _) {
        return Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Mukta_medium',
            color: context.colors.onSurface,
            letterSpacing: 0,
          ),
        );
      },
    ),
    trailing: ValueListenableBuilder<bool>(
      valueListenable: isExpanded,
      builder: (context, expanded, _) {
        return AnimatedRotation(
          turns: expanded ? 0.125 : 0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: SvgPicture.asset(
            'assets/svg/add.svg',
            colorFilter: ColorFilter.mode(
              expanded ? context.colors.primary : context.colors.onSurface,
              BlendMode.srcIn,
            ),
          ),
        );
      },
    ),
    tilePadding: EdgeInsets.only(left: 25, right: 20),
    childrenPadding: const EdgeInsets.only(left: 16),
    collapsedBackgroundColor: Colors.transparent,
    backgroundColor: Colors.transparent,
    shape: const Border(),
    collapsedShape: const Border(),
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(expandableItems.length, (index) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildExpandableListItem(
                context,
                expandableItems[index]['title'],
                expandableItems[index]['route'],
              ),
              if (index != expandableItems.length - 1)
                Padding(
                  padding: const EdgeInsets.only(left: 55, right: 25),
                  child: Divider(
                    thickness: 0.5,
                    height: 1,
                    color: context.colors.onSurface.withValues(alpha: 0.2),
                  ),
                ),
            ],
          );
        }),
      ),
    ],
  );
}

Widget buildExpandableListItem(
  BuildContext context,
  String title,
  String routeName,
) {
  return InkWell(
    onTap: () => Navigator.pushNamed(context, routeName),
    child: Padding(
      padding: const EdgeInsets.only(left: 55, right: 20, top: 16, bottom: 15),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Mukta_medium',
            color: context.colors.onSurface,
            letterSpacing: 0,
          ),
        ),
      ),
    ),
  );
}
