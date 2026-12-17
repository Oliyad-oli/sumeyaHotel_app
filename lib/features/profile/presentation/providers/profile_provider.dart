import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ProfileLanguage { english, amharic }

extension ProfileLanguageX on ProfileLanguage {
  String get label {
    switch (this) {
      case ProfileLanguage.english:
        return 'English';
      case ProfileLanguage.amharic:
        return 'Amharic';
    }
  }
}

class ProfilePreferencesState {
  final ProfileLanguage language;
  final bool bookingNotifications;
  final bool serviceNotifications;
  final bool promotionalNotifications;

  const ProfilePreferencesState({
    this.language = ProfileLanguage.english,
    this.bookingNotifications = true,
    this.serviceNotifications = true,
    this.promotionalNotifications = false,
  });

  ProfilePreferencesState copyWith({
    ProfileLanguage? language,
    bool? bookingNotifications,
    bool? serviceNotifications,
    bool? promotionalNotifications,
  }) {
    return ProfilePreferencesState(
      language: language ?? this.language,
      bookingNotifications: bookingNotifications ?? this.bookingNotifications,
      serviceNotifications: serviceNotifications ?? this.serviceNotifications,
      promotionalNotifications:
          promotionalNotifications ?? this.promotionalNotifications,
    );
  }
}

class ProfilePreferencesNotifier extends Notifier<ProfilePreferencesState> {
  @override
  ProfilePreferencesState build() => const ProfilePreferencesState();

  void setLanguage(ProfileLanguage language) {
    state = state.copyWith(language: language);
  }

  void setBookingNotifications(bool enabled) {
    state = state.copyWith(bookingNotifications: enabled);
  }

  void setServiceNotifications(bool enabled) {
    state = state.copyWith(serviceNotifications: enabled);
  }

  void setPromotionalNotifications(bool enabled) {
    state = state.copyWith(promotionalNotifications: enabled);
  }
}

final profilePreferencesProvider =
    NotifierProvider<ProfilePreferencesNotifier, ProfilePreferencesState>(
      ProfilePreferencesNotifier.new,
    );
