import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:volhub/core/constants/user_role.dart';

class MockSessionState {
  const MockSessionState({
    this.isLoggedIn = false,
    this.hasCompletedOnboarding = false,
    this.role,
    this.isGuest = false,
    this.onboardingStep = 0,
    this.selectedRoleId,
    this.selectedInterests = const [],
    this.profileName = '',
    this.profileCity = '',
    this.profileBio = '',
  });

  final bool isLoggedIn;
  final bool hasCompletedOnboarding;
  final UserRole? role;
  final bool isGuest;
  final int onboardingStep;
  final String? selectedRoleId;
  final List<String> selectedInterests;
  final String profileName;
  final String profileCity;
  final String profileBio;

  MockSessionState copyWith({
    bool? isLoggedIn,
    bool? hasCompletedOnboarding,
    UserRole? role,
    bool? isGuest,
    int? onboardingStep,
    String? selectedRoleId,
    List<String>? selectedInterests,
    String? profileName,
    String? profileCity,
    String? profileBio,
  }) {
    return MockSessionState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      role: role ?? this.role,
      isGuest: isGuest ?? this.isGuest,
      onboardingStep: onboardingStep ?? this.onboardingStep,
      selectedRoleId: selectedRoleId ?? this.selectedRoleId,
      selectedInterests: selectedInterests ?? this.selectedInterests,
      profileName: profileName ?? this.profileName,
      profileCity: profileCity ?? this.profileCity,
      profileBio: profileBio ?? this.profileBio,
    );
  }
}

class MockSessionNotifier extends Notifier<MockSessionState> {
  @override
  MockSessionState build() => const MockSessionState();

  void startOnboarding() {
    state = const MockSessionState(
      onboardingStep: 1,
      selectedInterests: [],
    ).copyWith(
      selectedRoleId: 'volunteer',
      role: UserRole.volunteer,
    );
  }

  bool get isOnboardingInProgress =>
      state.onboardingStep > 0 && !state.hasCompletedOnboarding;

  void setRole(String roleId) {
    state = state.copyWith(
      selectedRoleId: roleId,
      role: UserRole.fromId(roleId),
    );
  }

  void nextOnboardingStep() {
    state = state.copyWith(onboardingStep: state.onboardingStep + 1);
  }

  void prevOnboardingStep() {
    if (state.onboardingStep > 1) {
      state = state.copyWith(onboardingStep: state.onboardingStep - 1);
    }
  }

  void toggleInterest(String interest) {
    final list = List<String>.from(state.selectedInterests);
    if (list.contains(interest)) {
      list.remove(interest);
    } else {
      list.add(interest);
    }
    state = state.copyWith(selectedInterests: list);
  }

  void updateProfile({String? name, String? city, String? bio}) {
    state = state.copyWith(
      profileName: name ?? state.profileName,
      profileCity: city ?? state.profileCity,
      profileBio: bio ?? state.profileBio,
    );
  }

  void completeOnboarding({bool skipProfile = false}) {
    state = state.copyWith(
      hasCompletedOnboarding: true,
      isLoggedIn: true,
      onboardingStep: 0,
    );
  }

  void login() {
    state = state.copyWith(
      isLoggedIn: true,
      hasCompletedOnboarding: true,
      role: state.role ?? UserRole.volunteer,
    );
  }

  void continueAsGuest() {
    state = state.copyWith(
      isGuest: true,
      hasCompletedOnboarding: true,
      role: UserRole.volunteer,
    );
  }

  void logout() {
    state = const MockSessionState();
  }
}

final sessionProvider =
    NotifierProvider<MockSessionNotifier, MockSessionState>(
  MockSessionNotifier.new,
);
