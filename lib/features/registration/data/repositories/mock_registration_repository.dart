import 'package:volhub/core/constants/asset_paths.dart';
import 'package:volhub/core/data/json_asset_data_source.dart';
import 'package:volhub/features/registration/domain/entities/registration_data.dart';

class MockRegistrationRepository {
  MockRegistrationRepository(this._dataSource);

  final JsonAssetDataSource _dataSource;

  Future<RegistrationDefaults> loadDefaults() async {
    final json = await _dataSource.loadJson(AssetPaths.registration);
    final attendee = json['defaultAttendee'] as Map<String, dynamic>;
    return RegistrationDefaults(
      ticketTypes: (json['ticketTypes'] as List<dynamic>)
          .map(
            (e) => TicketType(
              id: e['id'] as String,
              title: e['title'] as String,
              description: e['description'] as String,
              priceLabel: e['priceLabel'] as String,
              isFree: e['isFree'] as bool? ?? true,
            ),
          )
          .toList(),
      fullName: attendee['fullName'] as String,
      email: attendee['email'] as String,
    );
  }
}
