/// Request lifecycle status, kept in every bloc state as `apiStatus`.
enum ApiStatus { initial, loading, success, error }

extension ApiStatusX on ApiStatus {
  bool get isInitial => this == ApiStatus.initial;
  bool get isLoading => this == ApiStatus.loading;
  bool get isSuccess => this == ApiStatus.success;
  bool get isError => this == ApiStatus.error;
}
