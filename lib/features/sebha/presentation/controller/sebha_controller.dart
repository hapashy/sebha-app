import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sebha/features/reminders/domain/entities/notification_settings.dart';
import 'package:sebha/features/reminders/domain/entities/place.dart';
import 'package:sebha/features/reminders/domain/entities/prayer_id.dart';
import 'package:sebha/features/reminders/domain/entities/reminder_slot.dart';
import 'package:sebha/features/reminders/domain/entities/reminders.dart';
import 'package:sebha/features/reminders/domain/usecases/save_reminder_settings.dart';
import 'package:sebha/features/reminders/domain/usecases/sync_reminders.dart';
import 'package:sebha/features/reminders/presentation/providers/reminders_providers.dart';
import 'package:sebha/features/sections/domain/entities/adhkar_category.dart';
import 'package:sebha/features/sections/domain/entities/adhkar_item.dart';
import 'package:sebha/features/sections/domain/entities/session_progress.dart';
import 'package:sebha/features/sections/domain/usecases/tap_session.dart';
import 'package:sebha/features/sections/presentation/providers/sections_providers.dart';

import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/sebha_state.dart';
import '../../domain/entities/sebha_target.dart';
import '../../domain/usecases/add_dhikr.dart';
import '../../domain/usecases/change_target.dart';
import '../../domain/usecases/tap_count.dart';
import '../providers/sebha_providers.dart';
import 'sebha_ui_state.dart';

/// The bell that closes a round.
const String _chimeAsset = 'assets/audio/done.wav';

/// Holds the screen's state and drives the use cases.
///
/// It owns no rules of its own: counting, resetting, changing the target and
/// managing the list all happen in the domain layer. What lives here is the
/// timing the screen needs: the pause before the completion card, the hint that
/// fades after five seconds, the tap that speaks and buzzes.
class SebhaController extends Notifier<SebhaUiState> {
  static const Duration _completionDelay = Duration(milliseconds: 240);
  static const Duration _hintLifetime = Duration(seconds: 5);

  Timer? _hintTimer;
  Timer? _completionTimer;
  SebhaState? _undoSnapshot;
  bool _locked = false;
  bool _disposed = false;

  @override
  SebhaUiState build() {
    ref.onDispose(() {
      _disposed = true;
      _hintTimer?.cancel();
      _completionTimer?.cancel();
    });

    return SebhaUiState.initial(
      state: ref.watch(initialStateProvider),
      hint: AppStrings.tapHint,
    );
  }

  /// Loads the clip for the dhikr on screen, so the first tap is not late.
  /// A dhikr the owner added has no clip, and stays silent.
  Future<void> warmAudio() async {
    final String? asset = state.dhikr.audioAsset;
    if (asset == null) return;
    try {
      await ref.read(dhikrAudioProvider).warm(asset);
    } on Object {
      // A device with no audio session still counts: silence is not an error.
    }
  }

  /// One bead.
  Future<void> tap() async {
    if (_locked || state.sheetOpen || state.completionVisible) return;

    final TapCountResult result = await ref.read(tapCountProvider)(state.state);
    if (_disposed) return;

    final String? asset = state.dhikr.audioAsset;
    if (!state.muted && asset != null) {
      await ref.read(dhikrAudioProvider).speak(asset);
    }
    await ref.read(hapticsProvider).tap();
    if (_disposed) return;

    state = state.copyWith(
      state: result.state,
      tapTick: state.tapTick + 1,
      hint: AppStrings.tapHint,
      hintLive: false,
      undoAvailable: false,
    );

    if (result.completedTarget) {
      _locked = true;
      _completionTimer?.cancel();
      _completionTimer = Timer(_completionDelay, () {
        if (_disposed) return;
        state = state.copyWith(completionVisible: true);
        _playCompletion();
      });
    } else if (result.completedFreeCycle) {
      await ref.read(hapticsProvider).freeCycle();
    }
  }

  Future<void> _playCompletion() async {
    if (!state.muted) {
      await ref.read(dhikrAudioProvider).chime(_chimeAsset);
    }
    await ref.read(hapticsProvider).completion();
  }

  /// Closes the completion card, either starting a new round or keeping the
  /// count where it finished.
  Future<void> dismissCompletion({required bool restart}) async {
    _completionTimer?.cancel();
    _locked = false;

    if (restart) {
      final SebhaState next = await ref.read(resetCountProvider)(state.state);
      if (_disposed) return;
      state = state.copyWith(state: next, tapTick: state.tapTick + 1);
    }
    if (_disposed) return;
    state = state.copyWith(completionVisible: false);
  }

  /// Puts the dhikr being counted back to zero, with a way back.
  Future<void> reset() async {
    if (state.count == 0) {
      _showHint(AppStrings.alreadyZero);
      return;
    }

    _undoSnapshot = state.state;
    final SebhaState next = await ref.read(resetCountProvider)(state.state);
    if (_disposed) return;

    state = state.copyWith(state: next, tapTick: state.tapTick + 1);
    _showHint(AppStrings.cleared, undo: true);
  }

  /// Puts back what was live before the last reset or target change.
  Future<void> undo() async {
    final SebhaState? snapshot = _undoSnapshot;
    if (snapshot == null) return;

    _undoSnapshot = null;
    await ref.read(restoreStateProvider)(snapshot);
    if (_disposed) return;

    _hintTimer?.cancel();
    state = state.copyWith(
      state: snapshot,
      tapTick: state.tapTick + 1,
      hint: AppStrings.tapHint,
      hintLive: false,
      undoAvailable: false,
    );
    await warmAudio();
  }

  /// 33, 99, 100 or open counting, for the dhikr on screen.
  Future<void> setTarget(SebhaTarget target) async {
    final ChangeTargetResult? result =
        await ref.read(changeTargetProvider)(state.state, target);
    if (_disposed || result == null) return;

    _undoSnapshot = result.restarted ? state.state : null;
    state = state.copyWith(state: result.state, tapTick: state.tapTick + 1);
    _showHint(
      result.restarted
          ? AppStrings.targetChangedRestarted(target.count)
          : AppStrings.targetChanged(target.count),
      undo: result.restarted,
    );
  }

  Future<void> selectDhikr(String dhikrId) async {
    final SebhaState? next =
        await ref.read(selectDhikrProvider)(state.state, dhikrId);
    if (_disposed) return;

    state = state.copyWith(sheetOpen: false);
    if (next == null) return;

    state = state.copyWith(state: next, tapTick: state.tapTick + 1);
    await warmAudio();
  }

  Future<void> toggleMute() async {
    final bool muted = !state.muted;
    final SebhaState next = await ref.read(setMutedProvider)(state.state, muted);
    if (_disposed) return;

    if (muted) {
      await ref.read(dhikrAudioProvider).stopVoice();
      if (_disposed) return;
    }
    state = state.copyWith(state: next);
    _showHint(muted ? AppStrings.soundMuted : AppStrings.soundOn);
  }

  void openSheet() {
    _hintTimer?.cancel();
    state = state.copyWith(sheetOpen: true);
  }

  void closeSheet() {
    if (!state.sheetOpen) return;
    state = state.copyWith(sheetOpen: false);
  }

  // ---- managing the list ----

  /// Adds the owner's own dhikr and switches to it.
  Future<bool> addDhikr({
    required String name,
    required String text,
    required int count,
  }) async {
    final AddDhikrResult result = await ref.read(addDhikrProvider)(
      state.state,
      name: name,
      text: text,
      count: count,
    );
    if (_disposed) return false;
    if (result.addedId == null) return false;

    state = state.copyWith(state: result.state, tapTick: state.tapTick + 1);
    await warmAudio();
    if (_disposed) return true;
    _showHint(AppStrings.dhikrAdded);
    return true;
  }

  /// Renames a dhikr, changes its count, or corrects the words of one the
  /// owner added. The running count is left alone.
  Future<bool> updateDhikr({
    required String dhikrId,
    String? name,
    String? text,
    int? count,
  }) async {
    final SebhaState? next = await ref.read(updateDhikrProvider)(
      state.state,
      dhikrId: dhikrId,
      name: name,
      text: text,
      count: count,
    );
    if (_disposed || next == null) return false;

    state = state.copyWith(state: next, tapTick: state.tapTick + 1);
    _showHint(AppStrings.dhikrUpdated);
    return true;
  }

  /// Removes a dhikr from the list. Returns false when it is the last one.
  Future<bool> deleteDhikr(String dhikrId) async {
    final SebhaState? next =
        await ref.read(deleteDhikrProvider)(state.state, dhikrId);
    if (_disposed) return false;
    if (next == null) {
      _showHint(state.library.entryFor(dhikrId)?.isCustom == false
          ? AppStrings.shippedNotDeletable
          : AppStrings.cannotDeleteLast);
      return false;
    }

    state = state.copyWith(state: next, tapTick: state.tapTick + 1);
    await warmAudio();
    if (_disposed) return true;
    _showHint(AppStrings.dhikrDeleted);
    return true;
  }

  /// Drags a dhikr to another place in the list.
  Future<void> reorderDhikr(int oldIndex, int newIndex) async {
    final SebhaState? next = await ref.read(reorderDhikrProvider)(
      state.state,
      oldIndex: oldIndex,
      newIndex: newIndex,
    );
    if (_disposed || next == null) return;

    state = state.copyWith(state: next, tapTick: state.tapTick + 1);
  }

  /// Back to the shipped seven, in the shipped order, with every running count
  /// kept.
  Future<bool> resetLibrary() async {
    final SebhaState? next = await ref.read(resetLibraryProvider)(state.state);
    if (_disposed) return false;
    if (next == null) return false;

    state = state.copyWith(state: next, tapTick: state.tapTick + 1);
    await warmAudio();
    if (_disposed) return true;
    _showHint(AppStrings.libraryRestored);
    return true;
  }

  // ---- adhkar sections ----

  /// One tap in a section: the item on screen is counted to its own number and
  /// the section moves on when that number is reached.
  Future<TapSessionResult?> tapSession(AdhkarCategory category) async {
    final SebhaState current = state.state;
    final SessionProgress progress =
        current.sessions[category.id] ?? SessionProgress.start(category.id);
    final AdhkarItem? item = category.itemOrNull(progress.index);
    if (item == null) return null;

    final TapSessionResult result =
        await ref.read(tapSessionProvider)(current, category);
    if (_disposed) return null;

    if (!state.muted && item.hasAudio) {
      await ref.read(dhikrAudioProvider).speak(item.audioAsset!);
      if (_disposed) return null;
    }
    await ref.read(hapticsProvider).tap();
    if (_disposed) return null;

    state = state.copyWith(state: result.state, tapTick: state.tapTick + 1);

    if (result.itemCompleted) {
      if (result.sessionCompleted) {
        await _playCompletion();
      } else {
        await ref.read(hapticsProvider).freeCycle();
      }
    }
    return result;
  }

  /// Skips to another item of the section, counting nothing.
  Future<void> moveSession(AdhkarCategory category, int index) async {
    final SebhaState? next =
        await ref.read(moveSessionProvider)(state.state, category, index);
    if (_disposed || next == null) return;
    state = state.copyWith(state: next, tapTick: state.tapTick + 1);
  }

  /// Starts the section over from its first item.
  Future<void> resetSession(AdhkarCategory category) async {
    final SebhaState? next =
        await ref.read(resetSessionProvider)(state.state, category);
    if (_disposed || next == null) return;
    state = state.copyWith(state: next, tapTick: state.tapTick + 1);
    _showHint(AppStrings.cleared);
  }

  // ---- reminders ----

  /// Saves a change to any of the seven reminders and rebuilds the queue.
  ///
  /// Returns null when nothing changed, and otherwise what the system did with
  /// it, so the sheet can tell the owner the truth about a refused permission.
  Future<ReminderSaveResult?> saveReminders({
    NotificationSettings? notifications,
    Reminders? adhkar,
  }) async {
    final ReminderSaveResult? result = await ref.read(
      saveReminderSettingsProvider,
    )(state.state, notifications: notifications, adhkar: adhkar);
    if (_disposed || result == null) return null;

    state = state.copyWith(state: result.state);
    return result;
  }

  /// Turns one of the two adhkar reminders on or off, or moves its time.
  Future<ReminderSaveResult?> setReminder(ReminderSlot slot) {
    if (!slot.isValid) return Future<ReminderSaveResult?>.value();
    return saveReminders(adhkar: state.state.reminders.withSlot(slot));
  }

  /// Turns one of the five prayers on or off.
  Future<ReminderSaveResult?> setPrayer(PrayerId prayer, bool on) =>
      saveReminders(
        notifications: state.state.notifications.withPrayer(prayer, on),
      );

  /// Turns all seven reminders off, or back on as they were.
  Future<ReminderSaveResult?> setNotificationsEnabled(bool enabled) =>
      saveReminders(
        notifications: state.state.notifications.copyWith(enabled: enabled),
      );

  /// How long after the prayer the reminder comes.
  Future<ReminderSaveResult?> setPrayerOffset(int minutes) => saveReminders(
        notifications: state.state.notifications.copyWith(
          prayerOffsetMinutes:
              minutes.clamp(NotificationSettings.minOffsetMinutes,
                  NotificationSettings.maxOffsetMinutes),
        ),
      );

  /// The city the times are calculated for.
  Future<ReminderSaveResult?> setPlace(Place place) {
    if (!place.isValid) return Future<ReminderSaveResult?>.value();
    return saveReminders(
      notifications: state.state.notifications.copyWith(place: place),
    );
  }

  /// Rebuilds the queue from what is already saved, without asking anything.
  ///
  /// Run when the app opens, when it comes back to the foreground, and after a
  /// tap: the window rolls forward, a changed timezone is picked up, and a
  /// queue the system dropped is put back.
  Future<ReminderSyncResult> resyncReminders() =>
      ref.read(syncRemindersProvider)(state.state);

  void _showHint(String text, {bool undo = false}) {
    _hintTimer?.cancel();
    state = state.copyWith(hint: text, hintLive: true, undoAvailable: undo);
    _hintTimer = Timer(_hintLifetime, () {
      if (_disposed) return;
      state = state.copyWith(
        hint: AppStrings.tapHint,
        hintLive: false,
        undoAvailable: false,
      );
    });
  }
}
