import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

class WordEntryScreen extends StatefulWidget {
  const WordEntryScreen({super.key});

  @override
  State<WordEntryScreen> createState() => _WordEntryScreenState();
}

class _WordEntryScreenState extends State<WordEntryScreen>
    with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _showSubmitButton = false;

  @override
  void initState() {
    super.initState();
    
    // Listen to text changes
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _showSubmitButton) {
        setState(() {
          _showSubmitButton = hasText;
        });
      }
    });

    // Auto-focus the text field when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          _focusNode.requestFocus();
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onWordSubmitted() {
    final word = _controller.text.trim();
    if (word.isNotEmpty) {
      // Add haptic feedback
      HapticFeedback.lightImpact();

      // TODO: Save word to storage
      // TODO: Navigate to calendar view after animation
      
      // Show success animation and feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Today\'s word: "$word" saved'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title with entrance animation
              Text(
                'Today\'s Word',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 200.ms)
                  .slideY(begin: -0.3, end: 0, duration: 600.ms, delay: 200.ms),

              const SizedBox(height: 60),

              // Main text input with smooth entrance animation
              Container(
                constraints: const BoxConstraints(maxWidth: 400),
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w300,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'enter word',
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _onWordSubmitted(),
                  maxLength: 50,
                  buildCounter: (context, {required int currentLength, required bool isFocused, int? maxLength}) => null,
                )
                    .animate()
                    .fadeIn(duration: 800.ms, delay: 600.ms)
                    .scaleXY(
                      begin: 0.8,
                      end: 1.0,
                      duration: 800.ms,
                      delay: 600.ms,
                      curve: Curves.elasticOut,
                    ),
              ),

              const SizedBox(height: 40),

              // Subtle instruction text
              Text(
                'Tap to enter your word for today',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                ),
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 1200.ms)
                  .slideY(begin: 0.3, end: 0, duration: 600.ms, delay: 1200.ms),

              const SizedBox(height: 60),

              // Submit button (appears when text is entered)
              if (_showSubmitButton)
                ElevatedButton(
                  onPressed: _onWordSubmitted,
                  child: const Text('Save Word'),
                )
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .scaleXY(begin: 0.8, end: 1.0, duration: 300.ms),

              const Spacer(),

              // Calendar button (bottom right)
              Align(
                alignment: Alignment.bottomRight,
                child: FloatingActionButton(
                  onPressed: () {
                    // TODO: Navigate to calendar view
                  },
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  child: const Icon(Icons.calendar_today),
                )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 1600.ms)
                    .scaleXY(
                      begin: 0.5,
                      end: 1.0,
                      duration: 600.ms,
                      delay: 1600.ms,
                      curve: Curves.elasticOut,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

