import 'dart:async';
import 'dart:math';

import 'package:audio_session/audio_session.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/features/zikr_audio_player/data/models/audio_delay_type_enum.dart';
import 'package:muslim/src/features/zikr_audio_player/data/models/audio_repeat_type_enum.dart';
import 'package:muslim/src/features/zikr_audio_player/data/repository/azkar_sounds_download_service.dart';
import 'package:muslim/src/features/zikr_audio_player/data/repository/zikr_audio_player_repo.dart';
import 'package:muslim/src/features/zikr_viewer/data/models/zikr_content.dart';

part 'zikr_audio_player_state.dart';

class ZikrAudioPlayerCubit extends Cubit<ZikrAudioPlayerState> {
  final AudioPlayer _player = AudioPlayer(playerId: "zikr_audio_player");
  final ZikrAudioPlayerRepo zikrAudioPlayerRepo;

  /// Resolves playbacks that are not bundled anymore: downloaded
  /// copies under the documents directory first, then a single-file
  /// download, then the bundled asset (backwards compatibility).
  final AzkarSoundsDownloadService? azkarSoundsService;

  ZikrAudioPlayerCubit(this.zikrAudioPlayerRepo, [this.azkarSoundsService]) : super(const ZikrAudioPlayerState());

  late Function(DbContent zikr)? onDonePlaying;
  int Function(int index)? getActiveZikrCount;
  StreamSubscription<void>? _completionSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration>? _durationSub;
  StreamSubscription<void>? _noisySub;

  Future<void> init({
    Function(DbContent zikr)? onDonePlaying,
    int Function(int index)? getActiveZikrCount,
    List<DbContent>? zikrList,
  }) async {
    this.onDonePlaying = onDonePlaying;
    this.getActiveZikrCount = getActiveZikrCount;
    emit(
      state.copyWith(
        currentIndex: 0,
        isPlaying: false,
        autoPlay: true,
        playbackSpeed: zikrAudioPlayerRepo.getSpeed(),
        volume: zikrAudioPlayerRepo.getVolume(),
        delayType: zikrAudioPlayerRepo.getDelay(),
        delayDuration: zikrAudioPlayerRepo.getDelayDuration(),
        repeatType: zikrAudioPlayerRepo.getRepeat(),
        position: Duration.zero,
        totalDuration: Duration.zero,
        zikrList: zikrList,
      ),
    );

    try {
      await _player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            stayAwake: true,
            contentType: AndroidContentType.speech,
          ),
          iOS: AudioContextIOS(
            options: const {
              AVAudioSessionOptions.mixWithOthers,
            },
          ),
        ),
      );
    } catch (e) {
      hisnPrint('AudioPlayer Error setting context: $e');
    }

    try {
      _player.setReleaseMode(ReleaseMode.stop);
      await _player.stop();
    } catch (e) {
      hisnPrint('AudioPlayer Error stopping in init: $e');
    }

    _completionSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _noisySub?.cancel();

    _completionSub = _player.onPlayerComplete.listen((_) async {
      await _onPlaybackCompleted();
    });

    _positionSub = _player.onPositionChanged.listen((p) {
      if (!isClosed) emit(state.copyWith(position: p));
    });

    _durationSub = _player.onDurationChanged.listen((d) {
      if (!isClosed) emit(state.copyWith(totalDuration: d));
    });

    // audioplayers does not pause on headset/Bluetooth disconnect by itself.
    try {
      _noisySub = (await AudioSession.instance)
          .becomingNoisyEventStream
          .listen((_) => pause());
    } catch (e) {
      hisnPrint('AudioPlayer Error subscribing to noisy events: $e');
    }
  }

  Future<void> saveSettings({
    double? speed,
    double? volume,
    AudioDelayTypeEnum? delayType,
    int? delayDuration,
    AudioRepeatTypeEnum? repeatType,
  }) async {
    zikrAudioPlayerRepo.saveSettings(
      speed: speed,
      volume: volume,
      delay: delayType,
      delayDuration: delayDuration,
      repeat: repeatType,
    );

    if (speed != null) {
      await _player.setPlaybackRate(speed);
      emit(state.copyWith(playbackSpeed: speed));
    }
    if (volume != null) {
      await _player.setVolume(volume);
      emit(state.copyWith(volume: volume));
    }
    if (delayType != null) {
      emit(state.copyWith(delayType: delayType));
    }
    if (delayDuration != null) {
      emit(state.copyWith(delayDuration: delayDuration));
    }
    if (repeatType != null) {
      emit(state.copyWith(repeatType: repeatType));
    }
  }

  Future<void> _handleDelayAndWait() async {
    if (state.delayType == AudioDelayTypeEnum.fixedTime) {
      await Future.delayed(Duration(seconds: state.delayDuration));
    } else if (state.delayType == AudioDelayTypeEnum.byPreviousZikr) {
      final int adjustedMilliseconds = (state.totalDuration.inMilliseconds / state.playbackSpeed)
          .round();
      await Future.delayed(Duration(milliseconds: adjustedMilliseconds));
    }
  }

  Future<void> _onPlaybackCompleted() async {
    if (isClosed) return;

    emit(state.copyWith(position: Duration.zero));

    final currentZikr = state.currentZikr;
    // Save index before delays
    final int savedIndex = state.currentIndex;
    if (currentZikr == null) return;

    final int currentCount = getActiveZikrCount?.call(state.currentIndex) ?? currentZikr.count;

    if (currentCount > 1 && state.repeatType == AudioRepeatTypeEnum.byZikrCount) {
      hisnPrint('count: $currentCount');

      emit(state.copyWith(isDelayingBetweenZikr: true));

      onDonePlaying?.call(currentZikr);

      await _handleDelayAndWait();

      if (!state.isPlaying || state.isPaused || isClosed || state.currentIndex != savedIndex) {
        if (!isClosed) emit(state.copyWith(isDelayingBetweenZikr: false));
        return;
      }

      emit(state.copyWith(isDelayingBetweenZikr: false));
      await playZikrAt(state.currentIndex);
      return;
    }

    if (state.autoPlay) {
      emit(state.copyWith(isDelayingBetweenZikr: true));

      onDonePlaying?.call(currentZikr);

      await _handleDelayAndWait();

      if (!state.isPlaying || state.isPaused || isClosed || state.currentIndex != savedIndex) {
        if (!isClosed) emit(state.copyWith(isDelayingBetweenZikr: false));
        return;
      }

      emit(state.copyWith(isDelayingBetweenZikr: false));

      await _playNextZikr();
    } else {
      onDonePlaying?.call(currentZikr);
    }
  }

  Future<void> playZikrAt(int index) async {
    if (index < 0 || index >= state.zikrList.length) return;

    final zikr = state.zikrList[index];
    if (!zikr.hasAudio) return;

    if (zikr.count == 0) {
      if (!isClosed) emit(state.copyWith(currentIndex: index, isPlaying: true));
      _onPlaybackCompleted();
      return;
    }

    hisnPrint(_player.playerId);

    final audioPath = 'sounds/azkar/${zikr.audio}';
    final Source source = await _resolveSource(audioPath, zikr.audio);

    try {
      await _player.stop();
      await Future.delayed(const Duration(milliseconds: 50));

      if (!isClosed) {
        emit(
          state.copyWith(
            currentIndex: index,
            isPlaying: true,
            isPaused: false,
            position: Duration.zero,
          ),
        );
      }

      await _player.play(source);
      await _player.setPlaybackRate(state.playbackSpeed);
      await _player.setVolume(state.volume);
      _player.setReleaseMode(ReleaseMode.stop);
    } catch (e) {
      hisnPrint('AudioPlayer Error playing Zikr: $e');
      if (!isClosed) emit(state.copyWith(isPlaying: false, isPaused: false));
    }
  }

  /// Picks the playback source for [fileName]: a downloaded copy when
  /// present, otherwise a one-off download, and finally the bundled
  /// asset (older builds / tests that still ship the files).
  Future<Source> _resolveSource(String assetPath, String fileName) async {
    // Web: no on-disk pack and the azkar audio is not bundled — stream
    // the single file from the same release URL the pack uses.
    if (kIsWeb) {
      final url = AzkarSoundsDownloadService.fileUrlTemplate.replaceAll('{file}', fileName);
      return UrlSource(url);
    }
    final service = azkarSoundsService;
    if (service != null) {
      final local = await service.localPathFor(fileName);
      if (local != null) return DeviceFileSource(local);
      final downloaded = await service.downloadSingle(fileName);
      if (downloaded != null) return DeviceFileSource(downloaded);
    }
    return AssetSource(assetPath);
  }

  Future<void> _playNextZikr() async {
    if (isClosed) return;
    final nextIndex = state.currentIndex + 1;
    if (nextIndex < state.zikrList.length) {
      await playZikrAt(nextIndex);
    } else {
      if (!isClosed) emit(state.copyWith(isPlaying: false));
    }
  }

  Future<void> playAll() async {
    if (state.zikrList.isEmpty) return;
    try {
      await playZikrAt(state.currentIndex);
    } catch (e) {
      hisnPrint('AudioPlayer Error playAll: $e');
    }
  }

  Future<void> pause() async {
    try {
      await _player.pause();
      if (!isClosed) emit(state.copyWith(isPaused: true, isPlaying: false));
    } catch (e) {
      hisnPrint('AudioPlayer Error pause: $e');
    }
  }

  Future<void> resume() async {
    if (state.currentZikr != null && state.position > Duration.zero) {
      try {
        await _player.resume();
        if (!isClosed) emit(state.copyWith(isPaused: false, isPlaying: true));
      } catch (e) {
        hisnPrint('AudioPlayer Error resume: $e');
      }
    } else {
      await playAll();
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
      if (!isClosed) {
        emit(
          state.copyWith(
            isPlaying: false,
            isPaused: false,
            position: Duration.zero,
          ),
        );
      }
    } catch (e) {
      hisnPrint('AudioPlayer Error stop: $e');
      if (!isClosed) emit(state.copyWith(isPlaying: false, isPaused: false));
    }
  }

  Future<void> seek(Duration position) async {
    try {
      await _player.seek(position);
    } catch (e) {
      hisnPrint('AudioPlayer Error seek: $e');
    }
  }

  Future<void> skipToNextZikr() async {
    final nextIndex = min(state.currentIndex + 1, state.zikrList.length - 1);
    await playZikrAt(nextIndex);
  }

  Future<void> startPlayFromIndex(int index) async {
    await playZikrAt(index);
  }

  @override
  Future<void> close() async {
    try {
      await _player.stop();
    } catch (_) {}
    await _completionSub?.cancel();
    await _positionSub?.cancel();
    await _durationSub?.cancel();
    await _noisySub?.cancel();
    await _player.dispose();
    await Future.delayed(const Duration(milliseconds: 100));
    return super.close();
  }
}
