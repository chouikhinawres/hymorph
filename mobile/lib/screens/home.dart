import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class Home extends StatefulWidget {
  @override
  State<Home> createState() => _HomeState();
}

class _ChatMessage {
  final String role; // 'user' | 'assistant'
  final String content;
  final bool isError;
  _ChatMessage({required this.role, required this.content, this.isError = false});
}

class _HomeState extends State<Home> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _inputFocus = FocusNode();

  final List<_ChatMessage> messages = [];
  bool isLoading = false;
  bool _hasText = false;

  static const kBg = Color(0xFF06031A);
  static const kBgAppBar = Color(0xFF0D0630);
  static const kBgInput = Color(0xFF0A0524);
  static const kAccent = Color(0xFF8C64FF);
  static const kAccentStrong = Color(0xFF7B2FFF);
  static const kAccentBlue = Color(0xFF3A7BFF);
  static const kTextSoft = Color(0xFFDCC8FF);

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void sendMessage([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty || isLoading) return;

    setState(() {
      messages.add(_ChatMessage(role: 'user', content: text));
      isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      final rawHistory = messages
          .map((m) => {"role": m.role, "content": m.content})
          .toList();
      final response = await ApiService.sendDream(text, rawHistory);
      setState(() {
        messages.add(_ChatMessage(role: 'assistant', content: response));
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        messages.add(_ChatMessage(
          role: 'assistant',
          content: 'Unable to reach the cosmos right now. Please try again.',
          isError: true,
        ));
        isLoading = false;
      });
    }
    _scrollToBottom();
  }

  Widget _buildEmptyState() {
    final suggestions = [
      'I was flying over a city made of glass',
      'I kept losing my teeth in the dream',
      'I was back in my childhood home',
    ];
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌠', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 16),
            Text(
              'What did you dream about?',
              textAlign: TextAlign.center,
              style: GoogleFonts.cinzel(
                fontSize: 18, color: const Color(0xFFE8D9FF), letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Describe it in a few sentences and let\'s uncover its meaning.',
              textAlign: TextAlign.center,
              style: GoogleFonts.raleway(
                fontSize: 13, color: kTextSoft.withOpacity(0.5), height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
              children: suggestions.map((s) {
                return GestureDetector(
                  onTap: () => sendMessage(s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kAccent.withOpacity(0.25)),
                      color: Colors.white.withOpacity(0.03),
                    ),
                    child: Text(
                      s,
                      style: GoogleFonts.raleway(fontSize: 12, color: kTextSoft.withOpacity(0.8)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMessage(_ChatMessage msg) {
    final isUser = msg.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          gradient: isUser ? const LinearGradient(colors: [kAccentStrong, kAccentBlue]) : null,
          color: isUser
              ? null
              : msg.isError
                  ? const Color(0xFFFF6B6B).withOpacity(0.08)
                  : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16), topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: isUser
              ? null
              : Border.all(
                  color: msg.isError
                      ? const Color(0xFFFF6B6B).withOpacity(0.3)
                      : kAccent.withOpacity(0.2),
                ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (msg.isError) ...[
              const Icon(Icons.error_outline, size: 15, color: Color(0xFFFF9E9E)),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                msg.content,
                style: GoogleFonts.raleway(
                  fontSize: 14, height: 1.5,
                  color: isUser
                      ? Colors.white
                      : msg.isError
                          ? const Color(0xFFFF9E9E)
                          : kTextSoft.withOpacity(0.9),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          border: Border.all(color: kAccent.withOpacity(0.2)),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16), topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4), bottomRight: Radius.circular(16),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14, height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: kAccent),
            ),
            const SizedBox(width: 10),
            Text(
              'Reading the stars...',
              style: GoogleFonts.raleway(fontSize: 12, color: kAccent, letterSpacing: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: kBgAppBar,
        elevation: 0,
        title: Row(children: [
          const Text('🌠', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Text('Dream Interpreter',
              style: GoogleFonts.cinzel(fontSize: 17, color: const Color(0xFFE8D9FF), letterSpacing: 1)),
        ]),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: kAccent.withOpacity(0.2)),
        ),
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: messages.length + (isLoading ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i == messages.length) return _buildTypingBubble();
                      return buildMessage(messages[i]);
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            decoration: BoxDecoration(
              color: kBgInput,
              border: Border(top: BorderSide(color: kAccent.withOpacity(0.15))),
            ),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _inputFocus,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  style: GoogleFonts.raleway(color: const Color(0xFFE8D9FF), fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Describe your dream...',
                    hintStyle: TextStyle(color: const Color(0xFFC8B4FF).withOpacity(0.25), fontSize: 14),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.04),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: kAccent.withOpacity(0.2)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: kAccent.withOpacity(0.2)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: kAccent.withOpacity(0.6)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  ),
                  onSubmitted: (_) => sendMessage(),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: (_hasText && !isLoading) ? () => sendMessage() : null,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: (_hasText && !isLoading) ? 1 : 0.4,
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [kAccentStrong, kAccentBlue]),
                      boxShadow: (_hasText && !isLoading)
                          ? [BoxShadow(color: kAccent.withOpacity(0.5), blurRadius: 16)]
                          : [],
                    ),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}