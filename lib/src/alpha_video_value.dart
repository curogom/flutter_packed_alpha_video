import 'dart:ui';

class AlphaVideoValue {
  const AlphaVideoValue({
    required this.isInitialized,
    required this.isPlaying,
    required this.duration,
    required this.position,
    required this.size,
    this.errorDescription,
  });

  const AlphaVideoValue.uninitialized()
    : isInitialized = false,
      isPlaying = false,
      duration = Duration.zero,
      position = Duration.zero,
      size = Size.zero,
      errorDescription = null;

  final bool isInitialized;
  final bool isPlaying;
  final Duration duration;
  final Duration position;
  final Size size;
  final String? errorDescription;

  bool get hasError => errorDescription != null;

  AlphaVideoValue copyWith({
    bool? isInitialized,
    bool? isPlaying,
    Duration? duration,
    Duration? position,
    Size? size,
    Object? errorDescription = _sentinel,
  }) {
    return AlphaVideoValue(
      isInitialized: isInitialized ?? this.isInitialized,
      isPlaying: isPlaying ?? this.isPlaying,
      duration: duration ?? this.duration,
      position: position ?? this.position,
      size: size ?? this.size,
      errorDescription: identical(errorDescription, _sentinel)
          ? this.errorDescription
          : errorDescription as String?,
    );
  }

  @override
  String toString() {
    return 'AlphaVideoValue('
        'isInitialized: $isInitialized, '
        'isPlaying: $isPlaying, '
        'duration: $duration, '
        'position: $position, '
        'size: $size, '
        'errorDescription: $errorDescription'
        ')';
  }
}

const Object _sentinel = Object();
