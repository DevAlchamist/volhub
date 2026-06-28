import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/features/create_event/domain/entities/create_event_draft.dart';

class CreateEventDraftNotifier extends AsyncNotifier<CreateEventDraft> {
  @override
  Future<CreateEventDraft> build() async {
    return ref.read(createEventRepositoryProvider).loadSeedDraft();
  }

  void setDraft(CreateEventDraft draft) {
    state = AsyncData(draft);
  }

  CreateEventDraft get current => state.value ?? const CreateEventDraft();
}

final createEventDraftProvider =
    AsyncNotifierProvider<CreateEventDraftNotifier, CreateEventDraft>(
  CreateEventDraftNotifier.new,
);
