import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/models/interest.dart';
import '../../../../shared/models/profile.dart';

enum ProfileStatus { initial, loading, loaded, error }

class ProfileState {
  final ProfileStatus status;
  final Profile? profile;
  final String? errorMessage;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.profile,
    this.errorMessage,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    Profile? profile,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      errorMessage: errorMessage,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final ApiClient _apiClient;

  ProfileNotifier(this._apiClient) : super(const ProfileState());

  Future<void> fetchProfile() async {
    state = state.copyWith(status: ProfileStatus.loading, errorMessage: null);
    try {
      final response = await _apiClient.dio.get('/profile/me');
      final data = response.data['data'] as Map<String, dynamic>;
      state = state.copyWith(
        status: ProfileStatus.loaded,
        profile: Profile.fromJson(data),
      );
    } on Exception catch (e) {
      state = state.copyWith(
        status: ProfileStatus.error,
        errorMessage: _extractError(e),
      );
    }
  }

  Future<void> updateProfile({
    String? fullName,
    String? city,
    String? bio,
    String? avatarUrl,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (fullName != null) body['fullName'] = fullName;
      if (city != null) body['city'] = city;
      if (bio != null) body['bio'] = bio;
      if (avatarUrl != null) body['avatarUrl'] = avatarUrl;

      final response = await _apiClient.dio.patch('/profile/me', data: body);
      final data = response.data['data'] as Map<String, dynamic>;
      state = state.copyWith(profile: Profile.fromJson(data));
    } on Exception catch (e) {
      state = state.copyWith(errorMessage: _extractError(e));
    }
  }

  Future<void> replaceInterests(List<Interest> interests) async {
    try {
      final interestIds = interests.map((i) => i.id).toList();
      final response = await _apiClient.dio.put(
        '/profile/me/interests',
        data: {'interestIds': interestIds},
      );
      final data = response.data['data'] as Map<String, dynamic>;
      state = state.copyWith(profile: Profile.fromJson(data));
    } on Exception catch (e) {
      state = state.copyWith(errorMessage: _extractError(e));
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  String _extractError(Exception e) {
    if (e is DioException && e.response?.data != null) {
      final msg = e.response?.data['message'];
      if (msg is String) return msg;
      if (msg is List && msg.isNotEmpty) return msg.first.toString();
    }
    return 'Gagal memuat profil.';
  }
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(ApiClient.instance);
});
