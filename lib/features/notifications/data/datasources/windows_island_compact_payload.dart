/// Extended Dynamic Island Phase 2 Pro payload for live tabs, modes, Focus, & Audio.
class WindowsIslandCompactExtras {
  final String azkarSkipLabel;
  final bool preAdhanActive;
  final String preAdhanLabel;
  final bool prayerGraceActive;
  final String prayerGraceTitle;
  final String prayerGraceActionLabel;
  final String graceDateKey;
  final String gracePrayerKey;
  final bool focusActive;
  final String focusLabel;
  final double focusProgress;
  final String focusBtnLabel;
  final bool dndActive;
  final String dndLabel;
  final String seasonalBanner;
  final String tasbeehFormula;
  final String tasbeehCountText;
  final double tasbeehProgress;
  final String tasbeehActionLabel;
  final String wirdTitle;
  final String wirdText;
  final bool wirdDone;
  final String wirdActionLabel;
  final String hadithTitle;
  final String hadithText;
  final String hadithActionLabel;
  final bool preferHadithInStream;
  final int prevPrayerEpochMs;
  final int nextPrayerEpochMs;
  final bool audioPlaying;
  final String audioTitle;

  const WindowsIslandCompactExtras({
    this.azkarSkipLabel = '',
    this.preAdhanActive = false,
    this.preAdhanLabel = '',
    this.prayerGraceActive = false,
    this.prayerGraceTitle = '',
    this.prayerGraceActionLabel = '',
    this.graceDateKey = '',
    this.gracePrayerKey = '',
    this.focusActive = false,
    this.focusLabel = '',
    this.focusProgress = 0.0,
    this.focusBtnLabel = '',
    this.dndActive = false,
    this.dndLabel = '',
    this.seasonalBanner = '',
    this.tasbeehFormula = '',
    this.tasbeehCountText = '0 / 33',
    this.tasbeehProgress = 0.0,
    this.tasbeehActionLabel = '+1',
    this.wirdTitle = '',
    this.wirdText = '',
    this.wirdDone = false,
    this.wirdActionLabel = '',
    this.hadithTitle = '',
    this.hadithText = '',
    this.hadithActionLabel = '',
    this.preferHadithInStream = false,
    this.prevPrayerEpochMs = 0,
    this.nextPrayerEpochMs = 0,
    this.audioPlaying = false,
    this.audioTitle = '',
  });

  WindowsIslandCompactExtras withPrayerEpochs({
    required int prevEpochMs,
    required int nextEpochMs,
  }) =>
      WindowsIslandCompactExtras(
        azkarSkipLabel: azkarSkipLabel,
        preAdhanActive: preAdhanActive,
        preAdhanLabel: preAdhanLabel,
        prayerGraceActive: prayerGraceActive,
        prayerGraceTitle: prayerGraceTitle,
        prayerGraceActionLabel: prayerGraceActionLabel,
        graceDateKey: graceDateKey,
        gracePrayerKey: gracePrayerKey,
        focusActive: focusActive,
        focusLabel: focusLabel,
        focusProgress: focusProgress,
        focusBtnLabel: focusBtnLabel,
        dndActive: dndActive,
        dndLabel: dndLabel,
        seasonalBanner: seasonalBanner,
        tasbeehFormula: tasbeehFormula,
        tasbeehCountText: tasbeehCountText,
        tasbeehProgress: tasbeehProgress,
        tasbeehActionLabel: tasbeehActionLabel,
        wirdTitle: wirdTitle,
        wirdText: wirdText,
        wirdDone: wirdDone,
        wirdActionLabel: wirdActionLabel,
        hadithTitle: hadithTitle,
        hadithText: hadithText,
        hadithActionLabel: hadithActionLabel,
        preferHadithInStream: preferHadithInStream,
        prevPrayerEpochMs: prevEpochMs,
        nextPrayerEpochMs: nextEpochMs,
        audioPlaying: audioPlaying,
        audioTitle: audioTitle,
      );

  Map<String, dynamic> toChannelMap() => {
        'azkarSkipLabel': azkarSkipLabel,
        'preAdhanActive': preAdhanActive,
        'preAdhanLabel': preAdhanLabel,
        'prayerGraceActive': prayerGraceActive,
        'prayerGraceTitle': prayerGraceTitle,
        'prayerGraceActionLabel': prayerGraceActionLabel,
        'graceDateKey': graceDateKey,
        'gracePrayerKey': gracePrayerKey,
        'focusActive': focusActive,
        'focusLabel': focusLabel,
        'focusProgress': focusProgress.clamp(0.0, 1.0),
        'focusBtnLabel': focusBtnLabel,
        'dndActive': dndActive,
        'dndLabel': dndLabel,
        'seasonalBanner': seasonalBanner,
        'tasbeehFormula': tasbeehFormula,
        'tasbeehCountText': tasbeehCountText,
        'tasbeehProgress': tasbeehProgress.clamp(0.0, 1.0),
        'tasbeehActionLabel': tasbeehActionLabel,
        'wirdTitle': wirdTitle,
        'wirdText': wirdText,
        'wirdDone': wirdDone,
        'wirdActionLabel': wirdActionLabel,
        'hadithTitle': hadithTitle,
        'hadithText': hadithText,
        'hadithActionLabel': hadithActionLabel,
        'preferHadithInStream': preferHadithInStream,
        'prevPrayerEpochMs': prevPrayerEpochMs,
        'nextPrayerEpochMs': nextPrayerEpochMs,
        'audioPlaying': audioPlaying,
        'audioTitle': audioTitle,
      };
}
