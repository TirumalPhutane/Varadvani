import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:varadvani/core/extensions/extension.dart';
import 'package:varadvani/presentation/widgets/widget_helper.dart';
import 'package:varadvani/core/routes/app_routes.dart';
import 'package:varadvani/theme/color_code.dart';

class VaradanandBharatiScreen extends StatefulWidget {
  const VaradanandBharatiScreen({super.key});

  @override
  State<VaradanandBharatiScreen> createState() =>
      _VaradanandBharatiScreenState();
}

class _VaradanandBharatiScreenState extends State<VaradanandBharatiScreen> {
  final List<Map<String, dynamic>> options = [
    {'title': 'पू. अप्पांचा जीवनपट', 'route': AppRoutes.appaJeevanpatScreen},
    {'title': 'संक्षिप्त चरित्र', 'route': AppRoutes.charitraScreen},
    {'title': 'दादा व अप्पा', 'route': AppRoutes.dadaAppaScreen},
    {
      'title': 'संजीवक चरित्र सारामृत',
      'route': AppRoutes.charitraSaramrutaScreen,
    },
    {'title': 'ग्रंथसंपदा', 'route': AppRoutes.appaGranthSampadaScreen},
  ];
  static const _appaImage = AssetImage('assets/image/appa.jpg');
  bool _ready = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return; // run only once
    _started = true;
    precacheImage(_appaImage, context).whenComplete(() {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return !_ready
        ? Center(child: WidgetHelper.buildLoader())
        : SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(
                right: 20,
                left: 20,
                top: 10,
                bottom: 20,
              ),
              child: Column(
                spacing: 15,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  WidgetHelper.buildStartText(),
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      'ब्रह्मीभूत प. पू. स्वामी वरदानंद भारती (पूर्वाश्रमीचे प्राचार्य अनंतराव आठवले)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Mukta_medium',
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                        color: context.colors.onSurface,
                      ),
                    ),
                  ),
                  WidgetHelper.buildCard(
                    ClipRRect(
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(13),
                        bottomLeft: Radius.circular(13),
                        bottomRight: Radius.circular(13),
                      ),
                      child: AspectRatio(
                        aspectRatio: 4 / 5,
                        child: Image(
                          image: _appaImage,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          frameBuilder:
                              (context, child, frame, wasSynchronouslyLoaded) {
                                if (wasSynchronouslyLoaded) return child;
                                return AnimatedOpacity(
                                  opacity: frame == null ? 0 : 1,
                                  duration: const Duration(milliseconds: 300),
                                  child: child,
                                );
                              },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(),
                  Column(
                    spacing: 15,
                    children: options.map((option) {
                      return _buildListItem(option['title'], option['route']);
                    }).toList(),
                  ),
                ],
              ),
            ),
          );
  }

  Widget _buildListItem(String title, String routeName) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, routeName),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: context.theme.cardColor,
          boxShadow: [
            BoxShadow(
              color: Color(ColorCode.black).withValues(alpha: 0.04),
              blurRadius: 5,
              spreadRadius: 1,
              offset: Offset(0, 1),
            ),
          ],
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Mukta',
                  color: context.colors.onSurface,
                  letterSpacing: 0,
                  height: 1.5,
                ),
              ),
              SvgPicture.asset(
                'assets/svg/arrow.svg',
                colorFilter: ColorFilter.mode(
                  context.colors.onSurface,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
