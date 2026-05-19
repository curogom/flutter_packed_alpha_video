enum AlphaVideoLayout { topBottom, sideBySide }

extension AlphaVideoLayoutName on AlphaVideoLayout {
  String get channelName => switch (this) {
    AlphaVideoLayout.topBottom => 'topBottom',
    AlphaVideoLayout.sideBySide => 'sideBySide',
  };
}
