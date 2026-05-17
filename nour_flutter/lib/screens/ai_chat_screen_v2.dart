import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/vector_mascot.dart';
import '../localization/app_localizations.dart';
import '../providers/profile_provider.dart';
import '../models/child_profile.dart';
import '../services/api_service.dart';
import '../models/chat_message.dart';
class AiChatScreenV2 extends StatefulWidget {
  const AiChatScreenV2({Key? key}) : super(key: key);

  @override
  State<AiChatScreenV2> createState() => _AiChatScreenV2State();
}

class _AiChatScreenV2State extends State<AiChatScreenV2>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();

  bool _isListening = false;
  bool _isThinking = false;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Send greeting if no history
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = Provider.of<ProfileProvider>(context, listen: false);
      if (profile.chatHistory.isEmpty && profile.currentProfile != null) {
        _sendGreeting(profile.currentProfile!);
      }
    });
  }

  @override
  void dispose() {
    _waveController.dispose();
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _sendGreeting(ChildProfile profile) async {
    setState(() => _isThinking = true);
    final greeting = await ApiService.sendChatMessage(
      message: 'مرحبا! قدم نفسك لـ ${profile.name} بشكل ودي ومناسب لعمره ${profile.age} سنوات.',
      profile: profile,
      history: [],
    );
    if (mounted) {
      final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
      await profileProvider.addMessage(ChatMessage(
        text: greeting,
        isUser: false,
        timestamp: DateTime.now(),
      ));
      setState(() => _isThinking = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    final profile = profileProvider.currentProfile;
    if (profile == null) return;

    final userMessage = ChatMessage(text: text, isUser: true, timestamp: DateTime.now());
    await profileProvider.addMessage(userMessage);
    _textController.clear();

    setState(() => _isThinking = true);
    _scrollToBottom();

    final reply = await ApiService.sendChatMessage(
      message: text,
      profile: profile,
      history: profileProvider.chatHistory,
    );

    if (mounted) {
      final aiMessage = ChatMessage(text: reply, isUser: false, timestamp: DateTime.now());
      await profileProvider.addMessage(aiMessage);
      setState(() => _isThinking = false);
      _scrollToBottom();
    }
  }

  void _onMicTapDown() {
    setState(() => _isListening = true);
    _waveController.repeat();
  }

  void _onMicTapUp() {
    setState(() => _isListening = false);
    _waveController.stop();
    // TODO: integrate speech_to_text package
    // For now simulates voice input
    _sendMessage('أريد أن أتعلم شيئاً جديداً');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, l10n),
            Expanded(child: _buildChatList()),
            _buildInputArea(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    final profile = Provider.of<ProfileProvider>(context).currentProfile;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(LucideIcons.arrowRight, color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          Column(
            children: [
              FloatingWidget(
                  durationSeconds: 3, yOffset: 5, child: const VectorMascot(size: 50)),
              Row(
                children: [
                  Container(
                    width: 8, height: 8,
                    decoration: BoxDecoration(
                      color: _isThinking ? AppColors.candyPink : AppColors.mintGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _isThinking ? l10n.translate('nour_thinking') : l10n.translate('nour_online'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _isThinking ? AppColors.candyPink : AppColors.mintGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          if (profile != null)
            Container(
              width: 40, height: 40,
              decoration: const BoxDecoration(
                  color: AppColors.candyPink, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Text(
                profile.name.isNotEmpty ? profile.name[0] : '؟',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildChatList() {
    return Consumer<ProfileProvider>(
      builder: (context, provider, _) {
        final messages = provider.chatHistory;
        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16.0),
          itemCount: messages.length + (_isThinking ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == messages.length) return _buildTypingIndicator();
            return _buildChatBubble(messages[index]);
          },
        );
      },
    );
  }

  Widget _buildChatBubble(ChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerLeft : Alignment.centerRight,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
        decoration: BoxDecoration(
          color: msg.isUser ? AppColors.babyBlue : Colors.white,
          borderRadius: BorderRadius.circular(24).copyWith(
            topLeft: msg.isUser ? const Radius.circular(0) : const Radius.circular(24),
            topRight: !msg.isUser ? const Radius.circular(0) : const Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Text(
          msg.text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: msg.isUser ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(24).copyWith(topRight: const Radius.circular(0)),
          boxShadow: [
            BoxShadow(
              color: AppColors.candyPink.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const SizedBox(width: 40, height: 20, child: _LoadingDots()),
      ),
    );
  }

  Widget _buildInputArea(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isListening) _buildVoiceWaves(),
          if (_isListening) const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _textController,
                  decoration: InputDecoration(
                    hintText: l10n.translate('chat_placeholder'),
                    hintStyle:
                        TextStyle(color: AppColors.textSecondary.withOpacity(0.5)),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                  onSubmitted: _sendMessage,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTapDown: (_) => _onMicTapDown(),
                onTapUp: (_) => _onMicTapUp(),
                onTapCancel: () => _onMicTapUp(),
                child: PulseGlowWidget(
                  glowColor: _isListening ? AppColors.candyPink : AppColors.babyBlue,
                  child: Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(
                      color: _isListening ? AppColors.candyPink : AppColors.babyBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(LucideIcons.mic, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => _sendMessage(_textController.text),
                child: Container(
                  width: 50, height: 50,
                  decoration: const BoxDecoration(
                      color: AppColors.mintGreen, shape: BoxShape.circle),
                  child: const Icon(LucideIcons.send, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceWaves() {
    return SizedBox(
      height: 30,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(5, (index) {
          return AnimatedBuilder(
            animation: _waveController,
            builder: (context, child) {
              final double h = 10 +
                  20 *
                      ((math.sin((_waveController.value * 2 * math.pi) +
                                  (index * 1.5)) +
                              1) /
                          2);
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 6,
                height: h,
                decoration: BoxDecoration(
                    color: AppColors.candyPink,
                    borderRadius: BorderRadius.circular(10)),
              );
            },
          );
        }),
      ),
    );
  }
}

class _LoadingDots extends StatefulWidget {
  const _LoadingDots({Key? key}) : super(key: key);
  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))
          ..repeat();
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(3, (index) {
            return Container(
              width: 8, height: 8,
              decoration: BoxDecoration(
                color: AppColors.babyBlue.withOpacity(
                    (math.sin((_controller.value * 2 * math.pi) + index) + 1) / 2),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
