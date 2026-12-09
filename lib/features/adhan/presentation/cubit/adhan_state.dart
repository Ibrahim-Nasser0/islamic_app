import 'package:equatable/equatable.dart';

import '../../../settings/presentation/models/muadhin_option.dart';
import '../models/adhan_args.dart';

/// Immutable presentation state for [AdhanCubit].
class AdhanState extends Equatable {
  final AdhanArgs args;
  final MuadhinOption muadhin;
  final bool isPlaying;
  final bool audioFailed;

  const AdhanState({
    required this.args,
    required this.muadhin,
    this.isPlaying = true,
    this.audioFailed = false,
  });

  factory AdhanState.initial(AdhanArgs args) => AdhanState(
        args: args,
        muadhin: MuadhinOption.defaultList.first,
        isPlaying: true,
        audioFailed: false,
      );

  AdhanState copyWith({
    AdhanArgs? args,
    MuadhinOption? muadhin,
    bool? isPlaying,
    bool? audioFailed,
  }) {
    return AdhanState(
      args: args ?? this.args,
      muadhin: muadhin ?? this.muadhin,
      isPlaying: isPlaying ?? this.isPlaying,
      audioFailed: audioFailed ?? this.audioFailed,
    );
  }

  @override
  List<Object?> get props => [args, muadhin, isPlaying, audioFailed];
}
