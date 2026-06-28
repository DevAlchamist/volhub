import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/applications/data/repositories/mock_application_repository.dart';
import 'package:volhub/features/config/data/repositories/mock_config_repository.dart';
import 'package:volhub/features/create_event/data/repositories/mock_create_event_repository.dart';
import 'package:volhub/features/events/data/repositories/mock_event_repository.dart';
import 'package:volhub/features/events/domain/entities/event.dart';
import 'package:volhub/features/events/domain/repositories/event_repository.dart';
import 'package:volhub/features/home/data/repositories/mock_home_repository.dart';
import 'package:volhub/features/impact/data/repositories/mock_impact_repository.dart';
import 'package:volhub/features/messages/data/repositories/mock_messages_repository.dart';
import 'package:volhub/features/notifications/data/repositories/mock_notification_repository.dart';
import 'package:volhub/features/onboarding/data/repositories/mock_onboarding_repository.dart';
import 'package:volhub/features/organizer/data/repositories/mock_organizer_repository.dart';
import 'package:volhub/features/profile/data/repositories/mock_user_repository.dart';
import 'package:volhub/features/registration/data/repositories/mock_registration_repository.dart';
import 'package:volhub/features/settings/data/repositories/mock_settings_repository.dart';

final jsonDataSourceProvider = Provider<JsonAssetDataSource>(
  (ref) => JsonAssetDataSource(),
);

final configRepositoryProvider = Provider<MockConfigRepository>(
  (ref) => MockConfigRepository(ref.watch(jsonDataSourceProvider)),
);

final onboardingRepositoryProvider = Provider<MockOnboardingRepository>(
  (ref) => MockOnboardingRepository(ref.watch(jsonDataSourceProvider)),
);

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => MockEventRepository(ref.watch(jsonDataSourceProvider)),
);

final homeRepositoryProvider = Provider<MockHomeRepository>(
  (ref) => MockHomeRepository(ref.watch(jsonDataSourceProvider)),
);

final userRepositoryProvider = Provider<MockUserRepository>(
  (ref) => MockUserRepository(ref.watch(jsonDataSourceProvider)),
);

final notificationRepositoryProvider = Provider<MockNotificationRepository>(
  (ref) => MockNotificationRepository(ref.watch(jsonDataSourceProvider)),
);

final applicationRepositoryProvider = Provider<MockApplicationRepository>(
  (ref) => MockApplicationRepository(ref.watch(jsonDataSourceProvider)),
);

final impactRepositoryProvider = Provider<MockImpactRepository>(
  (ref) => MockImpactRepository(ref.watch(jsonDataSourceProvider)),
);

final settingsRepositoryProvider = Provider<MockSettingsRepository>(
  (ref) => MockSettingsRepository(ref.watch(jsonDataSourceProvider)),
);

final messagesRepositoryProvider = Provider<MockMessagesRepository>(
  (ref) => MockMessagesRepository(ref.watch(jsonDataSourceProvider)),
);

final organizerRepositoryProvider = Provider<MockOrganizerRepository>(
  (ref) => MockOrganizerRepository(ref.watch(jsonDataSourceProvider)),
);

final registrationRepositoryProvider = Provider<MockRegistrationRepository>(
  (ref) => MockRegistrationRepository(ref.watch(jsonDataSourceProvider)),
);

final createEventRepositoryProvider = Provider<MockCreateEventRepository>(
  (ref) => MockCreateEventRepository(ref.watch(jsonDataSourceProvider)),
);

final appConfigProvider = FutureProvider(
  (ref) => ref.watch(configRepositoryProvider).getConfig(),
);

final onboardingDataProvider = FutureProvider(
  (ref) => ref.read(onboardingRepositoryProvider).load(),
);

final featuredEventsProvider = FutureProvider(
  (ref) => ref.watch(eventRepositoryProvider).getFeatured(),
);

final nearbyEventsProvider = FutureProvider(
  (ref) => ref.watch(eventRepositoryProvider).getNearby(),
);

final opportunitiesProvider = FutureProvider(
  (ref) => ref.watch(homeRepositoryProvider).getOpportunities(),
);

final categoriesProvider = FutureProvider(
  (ref) => ref.watch(homeRepositoryProvider).getCategories(),
);

final currentUserProvider = FutureProvider(
  (ref) => ref.watch(userRepositoryProvider).getCurrentUser(),
);

final savedEventsProvider = FutureProvider(
  (ref) => ref.watch(eventRepositoryProvider).getSaved(),
);

final impactDataProvider = FutureProvider(
  (ref) => ref.watch(impactRepositoryProvider).load(),
);

final organizerDashboardProvider = FutureProvider(
  (ref) => ref.watch(organizerRepositoryProvider).getDashboard(),
);


final eventByIdProvider = FutureProvider.family<Event?, String>(
  (ref, id) => ref.read(eventRepositoryProvider).getById(id),
);

final applicationByIdProvider = FutureProvider.family(
  (ref, String id) => ref.watch(applicationRepositoryProvider).getById(id),
);
