// lib/presentation/providers/audio/audio_player_provider.dart

import 'package:flutter_riverpod/legacy.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:varadvani/domain/entities/audio/audio_entity.dart';

class AudioPlayerState {
  final AudioEntity? currentAudio;
  final List<AudioEntity> playlist;
  final int currentIndex;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;

  const AudioPlayerState({
    this.currentAudio,
    this.playlist = const [],
    this.currentIndex = -1,
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  AudioPlayerState copyWith({
    AudioEntity? currentAudio,
    List<AudioEntity>? playlist,
    int? currentIndex,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
  }) {
    return AudioPlayerState(
      currentAudio: currentAudio ?? this.currentAudio,
      playlist: playlist ?? this.playlist,
      currentIndex: currentIndex ?? this.currentIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
    );
  }

  bool get hasNext => currentIndex >= 0 && currentIndex < playlist.length - 1;
  bool get hasPrevious => currentIndex > 0;
}

class AudioPlayerNotifier extends StateNotifier<AudioPlayerState> {
  AudioPlayerNotifier() : super(const AudioPlayerState()) {
    _player.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });

    _player.durationStream.listen((dur) {
      if (dur != null) {
        state = state.copyWith(duration: dur);
      }
    });

    // 2. Sync state when user taps Next/Previous from the phone's notification bar
    _player.currentIndexStream.listen((index) {
      if (index != null && index >= 0 && index < state.playlist.length) {
        state = state.copyWith(
          currentIndex: index,
          currentAudio: state.playlist[index],
        );
      }
    });

    _player.playerStateStream.listen((playerState) {
      state = state.copyWith(
        isPlaying: playerState.playing,
        isLoading:
            playerState.processingState == ProcessingState.loading ||
            playerState.processingState == ProcessingState.buffering,
      );

      // Reset to start if the entire playlist finishes
      if (playerState.processingState == ProcessingState.completed &&
          !state.hasNext) {
        _player.seek(Duration.zero, index: 0);
        _player.pause();
      }
    });
  }

  final AudioPlayer _player = AudioPlayer();

  Future<void> playAudio(AudioEntity audio, List<AudioEntity> playlist) async {
    final index = playlist.indexWhere((a) => a.file == audio.file);
    final validIndex = index >= 0 ? index : 0;

    state = state.copyWith(
      currentAudio: audio,
      playlist: playlist,
      currentIndex: validIndex,
      isLoading: true,
    );

    try {
      // 3. Map your playlist into AudioSources with MediaItem tags
      final sources = playlist.map((item) {
        return AudioSource.uri(
          Uri.parse(item.file),
          tag: MediaItem(
            // Must be unique per track (using item.file or item.id)
            id: item.file,
            title: item.title,
            artist: item.description,
            artUri: item.thumbnail.isNotEmpty
                ? Uri.parse(item.thumbnail)
                : null,
          ),
        );
      }).toList();

      // 4. Load the playlist starting at the selected track
      await _player.setAudioSources(sources, initialIndex: validIndex);
      await _player.play();
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> skipForward({int seconds = 10}) async {
    final newPosition = state.position + Duration(seconds: seconds);
    final clamped = newPosition > state.duration ? state.duration : newPosition;
    await _player.seek(clamped);
  }

  Future<void> skipBackward({int seconds = 10}) async {
    final newPosition = state.position - Duration(seconds: seconds);
    final clamped = newPosition < Duration.zero ? Duration.zero : newPosition;
    await _player.seek(clamped);
  }

  Future<void> replay() async {
    await _player.seek(Duration.zero);
    await _player.play();
  }

  // 5. Use native seekToNext / seekToPrevious so UI and notification stay in sync
  Future<void> playNext() async {
    if (!state.hasNext) return;
    await _player.seekToNext();
    await _player.play();
  }

  Future<void> playPrevious() async {
    if (!state.hasPrevious) return;
    await _player.seekToPrevious();
    await _player.play();
  }

  Future<void> stop() async {
    await _player.stop();
    state = const AudioPlayerState();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}

final audioPlayerProvider =
    StateNotifierProvider<AudioPlayerNotifier, AudioPlayerState>(
      (ref) => AudioPlayerNotifier(),
    );
