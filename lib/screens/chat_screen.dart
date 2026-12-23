import 'package:flutter/material.dart';
import '../l10n/app_lang.dart';
import '../services/api_service.dart';
import '../widgets/app_page.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _textCtrl = TextEditingController();
  final _messages = <ChatMessage>[];
  bool _isLoading = false;

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _send(String input) async {
    final text = input.trim();
    if (text.isEmpty || _isLoading) return;
    setState(() {
      _messages.add(ChatMessage(true, text));
      _isLoading = true;
    });
    _textCtrl.clear();
    try {
      final reply = await ApiService.chat(_messages);
      if (mounted) setState(() => _messages.add(ChatMessage(false, reply)));
    } catch (e) {
      if (!mounted) return;
      // Give the question back so it can be sent again
      setState(() => _messages.removeLast());
      _textCtrl.text = text;
      showMessage(context, e is AiException ? e.message : tr('unexpected'),
          error: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    AppLang.watch(context);
    return AppPage(
      title: tr('chatbot'),
      child: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? ListView(padding: const EdgeInsets.all(20), children: [
                    Center(
                      child: Image.asset('assets/farmer.png',
                          width: 120, height: 120),
                    ),
                    const SizedBox(height: 16),
                    Text(tr('chat_intro'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, height: 1.6)),
                    const SizedBox(height: 16),
                    for (final key in ['chat_q1', 'chat_q2', 'chat_q3'])
                      Card(
                        child: ListTile(
                            title: Text(tr(key)), onTap: () => _send(tr(key))),
                      ),
                  ])
                : ListView(
                    reverse: true, // keeps the newest message in view
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_isLoading)
                        _bubble(ChatMessage(false, tr('thinking'))),
                      for (final m in _messages.reversed) _bubble(m),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _textCtrl,
                  maxLength: 1000,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _send,
                  decoration: InputDecoration(
                    hintText: tr('chat_hint'),
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _isLoading ? null : () => _send(_textCtrl.text),
                icon: const Icon(Icons.send_rounded),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(tr('ai_note'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Colors.black54)),
          ),
        ],
      ),
    );
  }

  Widget _bubble(ChatMessage m) => Row(
        mainAxisAlignment:
            m.fromUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!m.fromUser) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child:
                  Image.asset('assets/farmer.png', width: 40, height: 40),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(child: _bubbleText(m)),
        ],
      );

  Widget _bubbleText(ChatMessage m) => Container(
        constraints: const BoxConstraints(maxWidth: 440),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: m.fromUser ? const Color(0xFF2E7D32) : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: SelectableText(m.text,
            style: TextStyle(
                height: 1.6,
                color: m.fromUser ? Colors.white : Colors.black87)),
      );
}
