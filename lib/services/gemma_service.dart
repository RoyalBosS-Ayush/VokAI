import 'package:flutter/material.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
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
          // 'https://huggingface.co/litert-community/gemma-3-270m-it/resolve/main/gemma3-270m-it-q8.task?download=true';
          // 'https://huggingface.co/litert-community/TinyLlama-1.1B-Chat-v1.0/resolve/main/TinyLlama-1.1B-Chat-v1.0_multi-prefill-seq_q8_ekv1280.task?download=true';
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
}
