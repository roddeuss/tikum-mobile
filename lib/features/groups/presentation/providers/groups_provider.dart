import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/models/group.dart';

enum GroupsStatus { initial, loading, loaded, error }

class GroupsState {
  final GroupsStatus status;
  final List<Group> groups;
  final int total;
  final String? errorMessage;
  final Group? selectedGroup;

  const GroupsState({
    this.status = GroupsStatus.initial,
    this.groups = const [],
    this.total = 0,
    this.errorMessage,
    this.selectedGroup,
  });

  GroupsState copyWith({
    GroupsStatus? status,
    List<Group>? groups,
    int? total,
    String? errorMessage,
    Group? selectedGroup,
  }) {
    return GroupsState(
      status: status ?? this.status,
      groups: groups ?? this.groups,
      total: total ?? this.total,
      errorMessage: errorMessage,
      selectedGroup: selectedGroup ?? this.selectedGroup,
    );
  }
}

class GroupsNotifier extends StateNotifier<GroupsState> {
  final ApiClient _apiClient;

  GroupsNotifier(this._apiClient) : super(const GroupsState());

  Future<void> fetchGroups({
    String? categoryId,
    String? dateFrom,
    String? dateTo,
    double? latitude,
    double? longitude,
    double? radiusKm,
    String? difficulty,
    bool? slotsAvailable,
    int page = 1,
    int limit = 20,
  }) async {
    if (page == 1) {
      state = state.copyWith(status: GroupsStatus.loading, errorMessage: null);
    }

    try {
      final params = <String, dynamic>{
        if (categoryId != null) 'categoryId': categoryId,
        if (dateFrom != null) 'dateFrom': dateFrom,
        if (dateTo != null) 'dateTo': dateTo,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (radiusKm != null) 'radiusKm': radiusKm,
        if (difficulty != null) 'difficulty': difficulty,
        if (slotsAvailable != null && slotsAvailable) 'slotsAvailable': true,
        'page': page,
        'limit': limit,
      };

      final response = await _apiClient.dio.get('/groups', queryParameters: params);
      final data = response.data;
      final groups = (data['groups'] as List<dynamic>)
          .map((j) => Group.fromJson(j as Map<String, dynamic>))
          .toList();

      state = state.copyWith(
        status: GroupsStatus.loaded,
        groups: page == 1 ? groups : [...state.groups, ...groups],
        total: data['total'] as int,
      );
    } on Exception catch (e) {
      state = state.copyWith(
        status: GroupsStatus.error,
        errorMessage: _extractError(e),
      );
    }
  }

  Future<void> fetchGroupDetail(String id) async {
    try {
      final response = await _apiClient.dio.get('/groups/$id');
      final data = response.data['data'] as Map<String, dynamic>;
      state = state.copyWith(
        selectedGroup: Group.fromJson(data),
      );
    } on Exception catch (e) {
      state = state.copyWith(errorMessage: _extractError(e));
    }
  }

  Future<bool> createGroup({
    required String title,
    String? description,
    required String categoryId,
    required String startAt,
    String? locationName,
    double? latitude,
    double? longitude,
    int quota = 10,
    String? difficulty,
    bool requiresApproval = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'title': title,
        'categoryId': categoryId,
        'startAt': startAt,
        'quota': quota,
        'requiresApproval': requiresApproval,
        if (description != null && description.isNotEmpty)
          'description': description,
        if (locationName != null && locationName.isNotEmpty)
          'locationName': locationName,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (difficulty != null && difficulty.isNotEmpty)
          'difficulty': difficulty,
        
      };

      await _apiClient.dio.post('/groups', data: body);
      return true;
    } on Exception catch (e) {
      state = state.copyWith(errorMessage: _extractError(e));
      return false;
    }
  }

  Future<bool> joinGroup(String groupId) async {
    try {
      await _apiClient.dio.post('/groups/$groupId/join');
      await fetchGroupDetail(groupId);
      await fetchGroups();
      return true;
    } on Exception catch (e) {
      state = state.copyWith(errorMessage: _extractError(e));
      return false;
    }
  }

  Future<bool> leaveGroup(String groupId) async {
    try {
      await _apiClient.dio.post('/groups/$groupId/leave');
      await fetchGroupDetail(groupId);
      await fetchGroups();
      return true;
    } on Exception catch (e) {
      state = state.copyWith(errorMessage: _extractError(e));
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  String _extractError(Exception e) {
    if (e is DioException) {
      if (e.response?.data != null) {
        final msg = e.response?.data['message'];
        if (msg is String) return msg;
        if (msg is List && msg.isNotEmpty) return msg.first.toString();
      }
    }
    return 'Terjadi kesalahan. Coba lagi.';
  }
}

final groupsProvider =
    StateNotifierProvider<GroupsNotifier, GroupsState>((ref) {
  return GroupsNotifier(ApiClient.instance);
});


