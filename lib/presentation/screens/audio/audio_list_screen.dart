import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:varadvani/core/extensions/extension.dart';
import 'package:varadvani/data/data_sources/local/local_datasource.dart';
import 'package:varadvani/domain/entities/audio/audio_entity.dart';
import 'package:varadvani/l10n/app_localizations.dart';
import 'package:varadvani/presentation/providers/audio/audio_player_provider.dart';
import 'package:varadvani/presentation/widgets/custom_app_bar.dart';
import 'package:varadvani/presentation/widgets/mini_player_bar.dart';
import 'package:varadvani/theme/color_code.dart';

class AudioListScreen extends ConsumerStatefulWidget {
  const AudioListScreen({
    super.key,
    required this.category,
    required this.items,
  });

  final String category;
  final List<AudioEntity> items;

  @override
  ConsumerState<AudioListScreen> createState() => _AudioListScreenState();
}

class _AudioListScreenState extends ConsumerState<AudioListScreen> {
  @override
  Widget build(BuildContext context) {
    Map<String, String> categoriesData = ref
        .watch(localDataSourceProvider)
        .getAudioCategories();

    return Scaffold(
      appBar: CustomAppBar(title: categoriesData[widget.category]!),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 5),
              child: Column(
                spacing: 15,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ${widget.items.length} ${AppLocalizations.of(context)!.audio}',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Mukta_light',
                      color: context.colors.onSurface,
                      letterSpacing: 0,
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      //physics: NeverScrollableScrollPhysics(),
                      itemCount: widget.items.length,
                      itemBuilder: (context, index) {
                        final audio = widget.items[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 15),
                          child: buildCard(audio),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const MiniPlayerBar(),
        ],
      ),
    );
  }

  Widget buildCard(AudioEntity audio) {
    final playerState = ref.watch(audioPlayerProvider);
    final isCurrentlyPlaying =
        playerState.currentAudio?.file == audio.file && playerState.isPlaying;

    return GestureDetector(
      onTap: () {
        final notifier = ref.read(audioPlayerProvider.notifier);
        final state = ref.read(audioPlayerProvider);
        final isCurrent = state.currentAudio?.file == audio.file;

        if (isCurrent) {
          notifier.togglePlayPause();
        } else {
          notifier.playAudio(audio, widget.items.reversed.toList());
        }
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: context.theme.cardColor,
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            top: 10,
            bottom: 10,
            left: 15,
            right: 15,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(12)),
                child: Image.network(
                  audio.thumbnail,
                  width: 45,
                  height: 50,
                  fit: BoxFit.fill,
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  spacing: 5,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      audio.title,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Mukta',
                        color: context.colors.onSurface,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
                    Text(
                      _formatDuration(Duration(seconds: audio.duration)),
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Mukta_light',
                        color: context.colors.onSurface,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 15),
              SvgPicture.asset(
                isCurrentlyPlaying
                    ? 'assets/svg/stop.svg'
                    : 'assets/svg/play.svg',
                //width: 18,
                colorFilter: ColorFilter.mode(
                  Color(ColorCode.orange),
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
