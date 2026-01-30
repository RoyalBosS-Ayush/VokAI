import 'package:vokai/models/vocab_word.dart';

abstract class AiModelService {
  Future<void> initialize({void Function(int progress)? onProgress});
  Future<String> generateResponse(String prompt);
  Future<VocabWord> getVocabWordData(String? word);
}
