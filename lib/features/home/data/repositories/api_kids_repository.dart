import 'package:nursery_shared/nursery_shared.dart';

import '../models/kid_home_info.dart';
import 'kids_repository.dart';

class ApiKidsRepository implements KidsRepository {
  ApiKidsRepository(this._client);

  final ApiClient _client;

  /// A guardian has a handful of children, not a roster, so one generous page
  /// replaces paging UI the home screen does not have.
  static const int _pageSize = 50;

  @override
  Future<List<KidHomeInfo>> fetchMyKids() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/kids',
      queryParameters: {'page': 1, 'page_size': _pageSize},
    );
    // No `status` filter: a parent must still see a child who is waiting to be
    // approved, otherwise a just-enrolled child appears to have vanished.
    return PaginatedResult.fromJson(response.data!, KidHomeInfo.fromJson).items;
  }

  @override
  Future<Kid> createKid({
    required String fullName,
    required DateTime dateOfBirth,
    String? allergies,
    String? nationality,
    String? religion,
    String? homeAddress,
    required String emergencyContactName,
    required String emergencyContactPhone,
  }) async {
    final dob =
        '${dateOfBirth.year.toString().padLeft(4, '0')}-${dateOfBirth.month.toString().padLeft(2, '0')}-${dateOfBirth.day.toString().padLeft(2, '0')}';
    final response = await _client.post<Map<String, dynamic>>(
      '/kids',
      data: {
        'full_name': fullName,
        'date_of_birth': dob,
        'allergies': allergies,
        'nationality': nationality,
        'religion': religion,
        'home_address': homeAddress,
        'emergency_contact_name': emergencyContactName,
        'emergency_contact_phone': emergencyContactPhone,
      },
    );
    return Kid.fromJson(response.data!);
  }
}
