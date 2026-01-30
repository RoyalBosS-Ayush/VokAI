import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../services/ai_model_service.dart';

class VocabScreen extends StatefulWidget {
  final AiModelService aiService;

  const VocabScreen({super.key, required this.aiService});

  @override
  State<VocabScreen> createState() => _VocabScreenState();
}

class _VocabScreenState extends State<VocabScreen> {
  final TextEditingController _controller = TextEditingController();
  String _result = "";
  bool _isLoading = false;

  bool _isModelReady = false;
  String? _initError;
  int _downloadProgress = 0;

  @override
  void initState() {
    super.initState();
    _initializeModel();
  }

  Future<void> _initializeModel() async {
    try {
      await widget.aiService.initialize(
        onProgress: (progress) {
          if (mounted) {
            setState(() {
              _downloadProgress = progress;
            });
          }
        },
      );
      if (mounted) {
        setState(() {
          _isModelReady = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _initError = "Failed to load model: $e";
        });
      }
    }
  }

  void _generateVocab() async {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _result = "";
    });

    final word = _controller.text.trim();
    final prompt =
        """
          Explain the word '$word' for a vocabulary learner.
          Include definition, synonyms, antonyms, and 2 example sentences.
          Respond in simple markdown format.
        """;

    try {
      final response = await widget.aiService.generateResponse(prompt);
      setState(() {
        _result = response.replaceAll("\\n", "\n");
        _controller.clear();
      });
    } catch (e) {
      setState(() {
        _result = "Error: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Vokai Builder',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2E3192), Color(0xFF1BFFFF)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const SizedBox(height: 20),

                if (!_isModelReady) ...[
                  if (_initError != null)
                    Card(
                      color: Colors.red.withValues(alpha: 0.8),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _initError!,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    )
                  else
                    Column(
                      children: [
                        const Text(
                          "Downloading Model...",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(value: _downloadProgress / 100),
                        const SizedBox(height: 10),
                        Text(
                          "$_downloadProgress%",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  const SizedBox(height: 20),
                ],

                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Colors.white.withValues(alpha: 0.9),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: TextField(
                      controller: _controller,
                      enabled: _isModelReady,
                      decoration: const InputDecoration(
                        hintText: "Enter a word to master...",
                        border: InputBorder.none,
                        icon: Icon(Icons.search, color: Colors.deepPurple),
                      ),
                      onSubmitted: (_) =>
                          _isModelReady ? _generateVocab() : null,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: (_isModelReady && !_isLoading)
                      ? _generateVocab
                      : null,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(
                    _isLoading ? "Magic happening..." : "Build Vocabulary",
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurpleAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Expanded(
                  child: _result.isEmpty && !_isLoading
                      ? Center(
                          child: Text(
                            "Your AI vocabulary assistant.\nType a word to start.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 16,
                            ),
                          ),
                        )
                      : Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Markdown(
                            data: _result,
                            styleSheet: MarkdownStyleSheet(
                              p: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                height: 1.5,
                              ),
                              h1: const TextStyle(color: Colors.white),
                              h2: const TextStyle(color: Colors.white),
                              h3: const TextStyle(color: Colors.white),
                              listBullet: const TextStyle(color: Colors.white),
                              strong: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              em: const TextStyle(
                                color: Colors.white,
                                fontStyle: FontStyle.italic,
                              ),
                              blockquote: const TextStyle(
                                color: Colors.white70,
                              ),
                              code: TextStyle(
                                color: Colors.white,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.1,
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
