import 'package:flutter/material.dart';
import 'services/gemma_service.dart';
import 'ui/vocab_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final aiService = GemmaService();

    return MaterialApp(
      title: 'Vokai',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: VocabScreen(aiService: aiService),
    );
  }
}
