import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/models/interest.dart';

enum InterestsListStatus { initial, loading, loaded, error }

class InterestsListState {
  final InterestsListStatus status;
  final List<Interest> interests;
  final String? errorMessage;

  const InterestsListState({
    this.status = InterestsListStatus.initial,
    this.interests = const [],
    this.errorMessage,
  });

  InterestsListState copyWith({
    InterestsListStatus? status,
    List<Interest>? interests,
    String? errorMessage,
  }) {
    return InterestsListState(
      status: status ?? this.status,
      interests: interests ?? this.interests,
      errorMessage: errorMessage,
    );
  }
}

class InterestsListNotifier extends StateNotifier<InterestsListState> {
  final ApiClient _apiClient;

  InterestsListNotifier(this._apiClient) : super(const InterestsListState());

  Future<void> fetchInterests() async {
    if (state.status == InterestsListStatus.loaded) return;
    state = state.copyWith(status: InterestsListStatus.loading);
    try {
      final response = await _apiClient.dio.get('/interests');
      final data = response.data['data'] as List<dynamic>;
      state = state.copyWith(
        status: InterestsListStatus.loaded,
        interests:
            data.map((i) => Interest.fromJson(i as Map<String, dynamic>)).toList(),
      );
    } on Exception catch (e) {
      state = state.copyWith(
        status: InterestsListStatus.error,
        errorMessage: _extractError(e),
      );
    }
  }

  String _extractError(Exception e) {
    if (e is DioException && e.response?.data != null) {
      final msg = e.response?.data['message'];
      if (msg is String) return msg;
    }
    return 'Gagal memuat minat.';
  }
}

final interestsListProvider =
    StateNotifierProvider<InterestsListNotifier, InterestsListState>((ref) {
  return InterestsListNotifier(ApiClient.instance);
});
