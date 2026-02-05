# Vokai 🧠✨

**Vokai** is an intelligent, on-device vocabulary builder powered by Google's Gemma LLM. It transforms the way you discover and learn new words by providing contextually rich definitions, examples, and linguistic relationships—all without ever needing an internet connection once the model is ready.

---

## 🚀 Key Features

- **On-Device AI Intelligence**: Leverages `flutter_gemma` to run advanced language models directly on your smartphone. Your data stays private, and discovery works anywhere—even in airplane mode.
- **Dynamic Word Discovery**: Get suggested useful vocabulary for daily life or search for specific words you want to master.
- **Context-Rich Learning**:
  - 📖 **Precise Definitions**: Clear and concise explanations.
  - 💬 **Usage Examples**: Includes both single-line sentences and multi-line conversational dialogues.
  - 🔗 **Linguistic Links**: Curated lists of common synonyms and antonyms for better context.
- **Stunning Modern UI**: A premium, dark-themed interface featuring glassmorphism, smooth animations, and a focus on readability.
- **Progress Tracking**: Visual feedback during the model initialization and download process.

---

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) - For a seamless cross-platform experience.
- **AI Core**: [flutter_gemma](https://pub.dev/packages/flutter_gemma) - Integrating Google's Gemma model locally.
- **Rendering**: [flutter_markdown_plus](https://pub.dev/packages/flutter_markdown_plus) - For beautiful, structured content presentation.
- **State Management**: Standard Flutter state management for simplicity and performance.

---

## 📦 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Latest stable version recommended)
- A device with sufficient storage and RAM to run on-device LLMs (typically 4GB+ RAM recommended for Gemma models).

### Installation

1. **Clone the repository**:

   ```bash
   git clone https://github.com/RoyalBosS-Ayush/VokAI.git
   cd VokAI
   ```

2. **Install dependencies**:

   ```bash
   flutter pub get
   ```

3. **Run the application**:
   ```bash
   flutter run
   ```

### 🧠 Model Initialization

On the first launch, the app will download and install the **Gemma-IT** model from Hugging Face. This process may take a few minutes depending on your connection speed. Once installed, **Vokai** becomes 100% offline.

---

## 🎨 UI Aesthetics

Vokai is designed with a **Cyber-Modern** theme:

- **Base**: Deep Slate and Navy (`#0F172A`).
- **Accents**: Neon Cyan and Vibrant Purple.
- **Experience**: Glassmorphic cards, smooth fades, and interactive elements designed for a premium feel.

---

Built with ❤️ using Flutter and Gemma.
