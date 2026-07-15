class SettingsModel {
  final bool showPhotoPreview;
  final bool showIncomePreview;
  final String calendarViewMode;

  SettingsModel({
    required this.showPhotoPreview,
    required this.showIncomePreview,
    required this.calendarViewMode,
  });

  SettingsModel copyWith({
    bool? showPhotoPreview,
    bool? showIncomePreview,
    String? calendarViewMode,
  }) {
    return SettingsModel(
      showPhotoPreview: showPhotoPreview ?? this.showPhotoPreview,
      showIncomePreview: showIncomePreview ?? this.showIncomePreview,
      calendarViewMode: calendarViewMode ?? this.calendarViewMode,
    );
  }
}
