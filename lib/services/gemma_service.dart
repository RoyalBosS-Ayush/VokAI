import 'package:flutter/material.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:vokai/models/vocab_word.dart';
import 'ai_model_service.dart';

class GemmaService implements AiModelService {
  bool _isInitialized = false;
  InferenceModel? _model;

  @override
  Future<void> initialize({void Function(int progress)? onProgress}) async {
    if (_isInitialized) return;
    try {
      await FlutterGemma.initialize();

      const modelUrl =
          'https://huggingface.co/litert-community/Gemma3-1B-IT/resolve/main/Gemma3-1B-IT_multi-prefill-seq_q4_ekv2048.task?download=true';

      try {
        await FlutterGemma.installModel(modelType: ModelType.gemmaIt)
            .fromNetwork(
              modelUrl,
              token: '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',
            )
            .withProgress((progress) {
              if (onProgress != null) {
                onProgress(progress);
              }
            })
            .install();
      } catch (e) {
        debugPrint("Model installation error: $e");
        rethrow;
      }

      _model = await FlutterGemma.getActiveModel(maxTokens: 1024);
      _isInitialized = true;
    } catch (e) {
      debugPrint("Error initializing Gemma: $e");
      rethrow;
    }
  }

  @override
  Future<String> generateResponse(String prompt) async {
    if (!_isInitialized || _model == null) {
      await initialize();
    }
    InferenceModelSession? session;
    try {
      session = await _model!.createSession();
      await session.addQueryChunk(Message.text(text: prompt, isUser: true));
      final response = await session.getResponse();
      return response;
    } catch (e) {
      debugPrint("Error generating response: $e");
      return "Error generating response: $e";
    } finally {
      session?.close();
    }
  }

  @override
  Future<VocabWord> getVocabWordData(String? word) async {
    final random = DateTime.now().millisecondsSinceEpoch;
    final letters = 'ABCDEFGHIJKLMNOPRSTUVW';
    final randomLetter = letters[random % letters.length];

    final prompt =
        """
You are a Communication Coach. Suggest a useful vocabulary word for daily life conversation or explain '$word' if provided.
Choose words that are practical, expressive, and common in natural English speaking.
Output the data using these exact tags. 

CRITICAL RULES:
1. Provide ONLY the raw content inside the tags. 
2. Do NOT include phrases like "Definition is:", "For example:", or labels like "Synonym:".
3. Provide exactly two different example types in separate <ex> tags: One short single-line sentence, and one multi-line conversational context or short dialogue.
4. Include synonyms in the <syn> tag ONLY if they are common and relatable for daily conversation.
5. Include antonyms in the <ant> tag ONLY if they are common and relatable for daily conversation.
6. If no relatable synonym/antonym exists, leave the tag empty.
7. Every tag (<word>, <def>, <ex>, <syn>, <ant>) is MANDATORY.
8. No chatty remarks.

Format Example (Daily Usage):
<word>Resilient</word>
<def>Able to withstand or recover quickly from difficult conditions.</def>
<ex>She's remarkably resilient and was back at work just two days after the surgery.</ex>
<ex>A: "The business failed, but he's already planning a new one."
B: "Wow, he's incredibly resilient."</ex>
<syn>Tough, Strong, Hardy</syn>
<ant>Fragile, Vulnerable, Weak</ant>

Now, generate the entry for: ${word ?? "a common but expressive word for daily life conversation starting with the letter '$randomLetter'"}.
""";

    final response = await generateResponse(prompt);

    debugPrint("Response: $response");

    String sanitize(String input) {
      return input.replaceAll('[', '').replaceAll(']', '').trim();
    }

    String extract(String tag, String text) {
      final startTag = '<$tag>';
      final endTag = '</$tag>';
      final startIdx = text.indexOf(startTag);
      final endIdx = text.indexOf(endTag);

      if (startIdx == -1 || endIdx == -1) return '';

      final content = text.substring(startIdx + startTag.length, endIdx);
      return sanitize(content);
    }

    List<String> extractMultiple(String tag, String text) {
      final List<String> results = [];
      int offset = 0;
      while (true) {
        final startTag = '<$tag>';
        final endTag = '</$tag>';
        final startIdx = text.indexOf(startTag, offset);
        final endIdx = text.indexOf(endTag, offset);
        if (startIdx == -1 || endIdx == -1) break;
        final content = text.substring(startIdx + startTag.length, endIdx);
        results.add(sanitize(content));
        offset = endIdx + endTag.length;
      }
      return results;
    }

    final parsedWord = extract('word', response);
    final definition = extract('def', response);
    final examples = extractMultiple('ex', response);
    final synStr = extract('syn', response);
    final antStr = extract('ant', response);

    return VocabWord(
      word: parsedWord.isNotEmpty ? parsedWord : (word ?? 'Vocab'),
      definition: definition.isNotEmpty ? definition : response,
      synonyms: synStr
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      antonyms: antStr
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      examples: examples,
    );
  }
}
