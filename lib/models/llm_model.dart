enum LlmStatus {
  unloaded,
  loading,
  loaded,
}

class LlmModel {
  final String name;
  final String path;
  final LlmStatus status;

  LlmModel({
    required this.name,
    required this.path,
    this.status = LlmStatus.unloaded,
  });
}
