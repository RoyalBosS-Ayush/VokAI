import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:vokai/models/vocab_word.dart';
import 'package:vokai/services/ai_model_service.dart';

class VocabScreen extends StatefulWidget {
  final AiModelService aiService;

  const VocabScreen({super.key, required this.aiService});

  @override
  State<VocabScreen> createState() => _VocabScreenState();
}

class _VocabScreenState extends State<VocabScreen> {
  final TextEditingController _controller = TextEditingController();
  VocabWord? _vocabWord;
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
        // Load initial word
        _loadNewWord();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _initError = "Failed to load model: $e";
        });
      }
    }
  }

  void _loadNewWord([String? word]) async {
    if (!_isModelReady) return;

    setState(() {
      _isLoading = true;
      _vocabWord = null;
    });

    try {
      final response = await widget.aiService.getVocabWordData(word);
      setState(() {
        _vocabWord = response;
        if (word != null) _controller.clear();
      });
    } catch (e) {
      debugPrint("Error loading word: $e");
      // Fallback for UI if error occurs
      setState(() {
        _vocabWord = null;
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
      backgroundColor: const Color(0xFF0F172A),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'VOKAI Discovery',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.cyanAccent),
            onPressed: (_isModelReady && !_isLoading)
                ? () => _loadNewWord()
                : null,
            tooltip: 'Get Random Word',
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            // Background Gradient
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0F172A),
                      Color(0xFF1E293B),
                      Color(0xFF0F172A),
                    ],
                  ),
                ),
              ),
            ),
            // Animated glow effects
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blueAccent.withAlpha(25),
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.purpleAccent.withAlpha(25),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!_isModelReady) ...[
                      const SizedBox(height: 40),
                      _buildLoader(),
                    ] else ...[
                      const SizedBox(height: 10),
                      _buildSearchBar(),
                      const SizedBox(height: 20),
                      Expanded(
                        child: _isLoading ? _buildShimmer() : _buildContent(),
                      ),
                      const SizedBox(height: 20),
                      _buildActionButtons(),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoader() {
    if (_initError != null) {
      return Card(
        color: Colors.redAccent.withAlpha(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                _initError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializeModel,
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 100),
        const CircularProgressIndicator(color: Colors.cyanAccent),
        const SizedBox(height: 24),
        Text(
          "Preparing AI Intelligence...",
          style: TextStyle(
            color: Colors.white.withAlpha(230),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 240,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: LinearProgressIndicator(
            value: _downloadProgress / 100,
            backgroundColor: Colors.transparent,
            color: Colors.cyanAccent,
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "$_downloadProgress%",
          style: const TextStyle(
            color: Colors.cyanAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(25)),
      ),
      child: TextField(
        controller: _controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: "Search for a specific word...",
          hintStyle: TextStyle(color: Colors.white.withAlpha(75)),
          prefixIcon: const Icon(Icons.search, color: Colors.cyanAccent),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 15,
          ),
        ),
        onSubmitted: (val) {
          FocusScope.of(context).unfocus();
          if (val.trim().isEmpty) {
            _loadNewWord();
          } else {
            _loadNewWord(val.trim());
          }
        },
      ),
    );
  }

  Widget _buildShimmer() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Colors.purpleAccent),
          const SizedBox(height: 20),
          Text(
            "Analyzing vocabulary...",
            style: TextStyle(color: Colors.white.withAlpha(127)),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_vocabWord == null) {
      return Center(
        child: Text(
          "Press the button below to discover a new word!",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withAlpha(127), fontSize: 16),
        ),
      );
    }

    final String markdownData =
        """
# ${_vocabWord!.word}

## Definition
${_vocabWord!.definition}

## Usage Examples
${_vocabWord!.examples.map((e) => "- $e").join('\n')}

## ${_vocabWord!.synonyms.isNotEmpty && _vocabWord!.antonyms.isNotEmpty
            ? "Synonyms & Antonyms"
            : _vocabWord!.synonyms.isNotEmpty
            ? "Synonyms"
            : _vocabWord!.antonyms.isNotEmpty
            ? "Antonyms"
            : ""}
${_vocabWord!.synonyms.isNotEmpty ? "- **Synonyms**: ${_vocabWord!.synonyms.join(', ')}" : ""}
${_vocabWord!.antonyms.isNotEmpty ? "- **Antonyms**: ${_vocabWord!.antonyms.join(', ')}" : ""}
""";

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(8),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withAlpha(12)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Markdown(
          data: markdownData,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          styleSheet: MarkdownStyleSheet(
            h1: const TextStyle(
              color: Colors.cyanAccent,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
            h2: const TextStyle(
              color: Colors.purpleAccent,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 2.0,
            ),
            p: const TextStyle(color: Colors.white, fontSize: 17, height: 1.6),
            listBullet: const TextStyle(color: Colors.cyanAccent, fontSize: 18),
            strong: const TextStyle(
              color: Colors.cyanAccent,
              fontWeight: FontWeight.bold,
            ),
            em: const TextStyle(
              color: Colors.purpleAccent,
              fontStyle: FontStyle.italic,
            ),
            blockquote: const TextStyle(
              color: Colors.white70,
              fontStyle: FontStyle.italic,
            ),
            blockquotePadding: const EdgeInsets.all(16),
            code: TextStyle(
              color: Colors.white,
              backgroundColor: Colors.white.withAlpha(25),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.cyanAccent.withAlpha(25),
            Colors.purpleAccent.withAlpha(25),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withAlpha(25)),
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _isLoading ? null : () => _loadNewWord(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome),
                  SizedBox(width: 8),
                  Text(
                    "DISCOVER NEW WORD",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
