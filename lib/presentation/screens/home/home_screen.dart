import 'package:feature_discovery/feature_discovery.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:marquee/marquee.dart';
import 'package:varadvani/core/extensions/extension.dart';
import 'package:varadvani/core/helper/guide_ids.dart';
import 'package:varadvani/core/helper/helper.dart';
import 'package:varadvani/presentation/providers/home/get_quote_provider.dart';
import 'package:varadvani/presentation/widgets/retry_view.dart';
import 'package:varadvani/presentation/widgets/widget_helper.dart';
import 'package:varadvani/core/routes/app_routes.dart';
import 'package:varadvani/theme/color_code.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String quote = '';
  String first = '';
  String rest = '';

  @override
  void initState() {
    super.initState();
    final currentState = ref.read(getQuoteProvider);
    if (currentState.data != null) {
      quote = currentState.data!.data.quote;
      final (firstValue, restValue) = quote.splitFirstGrapheme();
      first = firstValue;
      rest = restValue;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await ref
            .read(getQuoteProvider.notifier)
            .getQuote(DateFormat('EEEE').format(DateTime.now()).toLowerCase());

        if (!mounted) return;

        // Wait one more frame so the loader is replaced by the real content
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            FeatureDiscovery.discoverFeatures(context, GuideIds.all);
          }
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final quoteState = ref.watch(getQuoteProvider);
    quote = quoteState.data?.data.quote ?? '';
    final (firstValue, restValue) = quote.splitFirstGrapheme();
    first = firstValue;
    rest = restValue;

    final showLoader = quoteState.isLoading;
    final showRetry =
        !showLoader && quoteState.data == null && quoteState.error != null;

    return showLoader
        ? Center(child: WidgetHelper.buildLoader())
        : showRetry
        ? RetryView(
            message: quoteState.error ?? context.l10n.something_went_wrong,
            onRetry: () => ref
                .read(getQuoteProvider.notifier)
                .getQuote(
                  DateFormat('EEEE').format(DateTime.now()).toLowerCase(),
                ),
          )
        : SingleChildScrollView(
            child: Column(
              spacing: 15,
              children: [
                Container(
                  height: 30,
                  padding: EdgeInsetsGeometry.only(top: 3),
                  decoration: BoxDecoration(color: context.colors.primary),
                  child: Marquee(
                    text:
                        'स्मरणहि तंव संजीवन आम्हा । तंव तेजातील अंशहि दे । कार्य चालवू पुढे निरंतर । सेवेचे वरदानही दे ।। वरदा हे वरदानही दे ।।',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Mukta_medium',
                      color: Color(ColorCode.white),
                    ),
                    scrollAxis: Axis.horizontal,
                    blankSpace: 40.0, // gap before it repeats
                    velocity: 30.0, // scroll speed
                    pauseAfterRound: Duration(seconds: 1),
                    startPadding: 20.0,
                    accelerationDuration: Duration(seconds: 1),
                    accelerationCurve: Curves.linear,
                    decelerationDuration: Duration(milliseconds: 500),
                    decelerationCurve: Curves.easeOut,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    right: 20,
                    left: 20,
                    top: 10,
                    bottom: 20,
                  ),
                  child: Column(
                    spacing: 30,
                    children: [
                      Column(
                        children: [
                          WidgetHelper.buildStartText(),
                          SizedBox(height: 15),
                          Text(
                            'श्रीनारायण जय नारायण l जय जय नारायण नारायण ll',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Mukta_medium',
                              fontWeight: FontWeight.w600,
                              color: context.colors.onSurface,
                              letterSpacing: 0,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        spacing: 10,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          WidgetHelper.buildHeader('दर्शन'),
                          WidgetHelper.buildCard(
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(13),
                                    bottomLeft: Radius.circular(13),
                                    bottomRight: Radius.circular(13),
                                  ),
                                  child: Image.asset(
                                    width: double.infinity,
                                    'assets/image/darshan.jpg',
                                    fit: BoxFit.fitWidth,
                                  ),
                                ),
                                Positioned.fill(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(13),
                                      bottomLeft: Radius.circular(13),
                                      bottomRight: Radius.circular(13),
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.transparent,
                                            Color(
                                              ColorCode.black,
                                            ).withValues(alpha: 0.9),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 15,
                                  child: Text(
                                    'll समर्थ गणूदास हे मजवरी कृपाळू असो ll',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Mukta',
                                      fontWeight: FontWeight.w600,
                                      color: Color(ColorCode.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Column(
                        spacing: 10,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          WidgetHelper.buildHeader('वरदवाणी'),
                          WidgetHelper.buildCard(
                            WidgetHelper.buildRichText(
                              first,
                              rest,
                              TextStyle(
                                fontSize: 24,
                                fontFamily: 'Mukta_medium',
                                color: Color(ColorCode.orange),
                                height: 1.5,
                              ),
                              TextStyle(
                                fontSize: 16,
                                fontFamily: 'Mukta',
                                color: context.colors.onSurface,
                                height: 1.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        spacing: 10,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          WidgetHelper.buildHeader('प्रतिष्ठान उद्दिष्टे'),
                          WidgetHelper.buildCard(
                            Column(
                              children: [
                                WidgetHelper.buildRichText(
                                  'स',
                                  'त्कर्माची प्रेरणा देणारे, अकर्म टाळण्याची सूचना देणारे, सत्याचा निर्देश करणारे, सन्मार्ग दाखविणारे, उत्तम शिक्षण देणारे व सुबोध करणारे - असे सहा जन मनुष्यासाठी गुरु समान असतात, अशा अर्थाचे एक शास्त्र वचन आहे.',
                                  TextStyle(
                                    fontSize: 24,
                                    fontFamily: 'Mukta_medium',
                                    color: Color(ColorCode.orange),
                                    height: 1.5,
                                  ),
                                  TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Mukta',
                                    color: context.colors.onSurface,
                                    height: 1.7,
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: WidgetHelper.buildButtonWithoutText(
                                    context,
                                    SvgPicture.asset(
                                      'assets/svg/arrow.svg',
                                      colorFilter: ColorFilter.mode(
                                        Color(ColorCode.white),
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    AppRoutes.objectivesScreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Column(
                        spacing: 10,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          WidgetHelper.buildHeader('संपर्क'),
                          WidgetHelper.buildCard(
                            Column(
                              spacing: 5,
                              children: [
                                Text(
                                  'श्री दासगणू महाराज प्रतिष्ठान, गोरटे, ता. उमरी, जि. नांदेड, महाराष्ट्र - ४३१ ८०७.',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Mukta',
                                    color: context.colors.onSurface,
                                  ),
                                ),
                                _buildContactRow(
                                  'santkavidasganu@gmail.com',
                                  ColorCode.orange,
                                  'assets/svg/email.svg',
                                  () => Helper.launchUrlFromApp(
                                    'mailto:santkavidasganu@gmail.com',
                                  ),
                                ),
                                _buildContactRow(
                                  '+९१ ९४२१९०१०९८',
                                  ColorCode.orange,
                                  'assets/svg/phone.svg',
                                  () => Helper.launchUrlFromApp(
                                    'tel:+919421901098',
                                  ),
                                ),
                                _buildContactRow(
                                  'www.santkavidasganu.org',
                                  ColorCode.orange,
                                  'assets/svg/earth.svg',
                                  () => Helper.launchUrlFromApp(
                                    'https://www.santkavidasganu.org',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
  }

  Widget _buildContactRow(
    String text,
    int textColor,
    String assetName,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        spacing: 10,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(assetName, height: 20),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Mukta',
                color: Color(textColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
