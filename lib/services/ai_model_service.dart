abstract class AiModelService {
  Future<void> initialize({void Function(int progress)? onProgress});
  Future<String> generateResponse(String prompt);
}
