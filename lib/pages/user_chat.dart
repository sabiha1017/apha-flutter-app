import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class UserChatPage extends StatefulWidget {
  final int grievanceId;

  const UserChatPage({super.key, required this.grievanceId});

  @override
  State<UserChatPage> createState() => _UserChatPageState();
}

class _UserChatPageState extends State<UserChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<dynamic> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? districtName;

  @override
  void initState() {
    super.initState();
    _loadAndFetch();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAndFetch() async {
    final prefs = await SharedPreferences.getInstance();
    String? districtNameStr = prefs.getString('selected_district_name');

    setState(() {
      districtName = districtNameStr;
    });

    await _fetchMessages();
    await _markAsRead();
  }

  Future<void> _fetchMessages() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Fetch all messages from single API
      final url = Uri.parse(
        "https://apha.in/api/chatbox_api.php"
        "?action=chat"
        "&grievance_id=${widget.grievanceId}",
      );

      debugPrint('📡 Fetching Messages: $url');

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (!mounted) return;

      debugPrint('📥 Response: ${response.statusCode}');
      debugPrint('📥 Response Body: ${response.body}');

      List<dynamic> allMessages = [];

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData["status"] == "success") {
          final messagesData = jsonData["data"]?["messages"];
          if (messagesData is List) {
            allMessages = messagesData;
            debugPrint('📩 Loaded ${allMessages.length} messages');
          }
        } else {
          debugPrint('❌ API Error: ${jsonData["message"]}');
        }
      } else {
        debugPrint('❌ HTTP Error: ${response.statusCode}');
      }

      // Sort by timestamp (newest first for reverse display)
      allMessages.sort((a, b) {
        try {
          DateTime dateA = DateTime.parse(a["created_at"] ?? "");
          DateTime dateB = DateTime.parse(b["created_at"] ?? "");
          return dateB.compareTo(dateA); // Reverse order
        } catch (e) {
          return 0;
        }
      });

      setState(() {
        _messages = allMessages;
        _isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      debugPrint('❌ Error fetching messages: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _sendMessage() async {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty) {
      _showSnackBar('Please enter a message', Colors.orange);
      return;
    }

    // Optimistic UI: Add message immediately
    final optimisticMessage = {
      'message': messageText,
      'created_at': DateTime.now().toIso8601String(),
      'sender_type': 'user',
    };

    setState(() {
      _messages.insert(0, optimisticMessage);
      _isSending = true;
      _messageController.clear();
    });
    _scrollToBottom();

    try {
      final url = Uri.parse(
        "https://apha.in/api/chatbox_api.php"
        "?action=reply"
        "&user_id=0" // Set to 0 as per API requirement
        "&grievance_id=${widget.grievanceId}"
        "&message=${Uri.encodeComponent(messageText)}"
        "&sender_type=user",
      );

      debugPrint('📤 Sending Message: $url');

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      debugPrint('📥 Send Response: ${response.statusCode} - ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData["status"] == "success") {
          debugPrint('✅ Message sent successfully');
          _showSnackBar('Message sent', Colors.green);

          // Refresh messages to get the actual server response
          await _fetchMessages();
        } else {
          // Remove optimistic message on failure
          setState(() {
            _messages.removeAt(0);
          });
          _showSnackBar(jsonData["message"] ?? "Failed to send", Colors.red);
        }
      } else {
        // Remove optimistic message on failure
        setState(() {
          _messages.removeAt(0);
        });
        _showSnackBar('Failed to send message', Colors.red);
      }
    } catch (e) {
      debugPrint('❌ Error sending message: $e');
      if (mounted) {
        setState(() {
          _messages.removeAt(0);
        });
        _showSnackBar('Network error. Try again.', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _markAsRead() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'last_read_${widget.grievanceId}',
      DateTime.now().toIso8601String(),
    );
  }

  void _showSnackBar(String message, Color backgroundColor) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF006837)),
                  )
                : _buildMessagesList(),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: const Color(0xFF006837),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Image.asset(
              'assets/images/logo.jpg',
              height: 30,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.business, color: Color(0xFF006837));
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Grievances Chat",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (districtName != null && districtName!.isNotEmpty)
                  Text(
                    districtName!,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          onPressed: _fetchMessages,
          tooltip: 'Refresh',
        ),
      ],
    );
  }

  Widget _buildMessagesList() {
    if (_messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'No messages yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Start the conversation!',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final messageText = message["message"]?.toString() ?? "";
        final timestamp = message["created_at"]?.toString() ?? "";

        // Check sender_type from API response
        final senderType = (message["sender_type"]?.toString() ?? "")
            .toLowerCase()
            .trim();

        // Determine if message is from user or admin
        // API returns: "user" or "admin" in sender_type field
        bool isUserMessage = (senderType == "user");

        debugPrint(
          '💬 Message: "$messageText" | sender_type: "$senderType" | isUser: $isUserMessage',
        );

        return Align(
          alignment: isUserMessage
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(12),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            decoration: BoxDecoration(
              gradient: isUserMessage
                  ? const LinearGradient(
                      colors: [Color(0xFF006837), Color(0xFF008c45)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isUserMessage ? null : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: isUserMessage
                  ? null
                  : Border.all(color: Colors.grey.shade300, width: 1),
              boxShadow: [
                BoxShadow(
                  color: isUserMessage
                      ? const Color(0xFF006837).withOpacity(0.3)
                      : Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: isUserMessage
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                // Sender Label
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isUserMessage ? Icons.person : Icons.admin_panel_settings,
                      color: isUserMessage
                          ? Colors.white
                          : const Color(0xFF006837),
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isUserMessage ? 'You' : 'Admin',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isUserMessage
                            ? Colors.white
                            : const Color(0xFF006837),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Message Text
                Text(
                  messageText,
                  style: TextStyle(
                    color: isUserMessage ? Colors.white : Colors.black87,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                // Timestamp
                Text(
                  timestamp.isNotEmpty
                      ? DateFormat(
                          'MMM d, h:mm a',
                        ).format(DateTime.parse(timestamp))
                      : '',
                  style: TextStyle(
                    fontSize: 10,
                    color: isUserMessage
                        ? Colors.white.withOpacity(0.8)
                        : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: "Type your message...",
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
                textInputAction: TextInputAction.newline,
                onSubmitted: (_) => _isSending ? null : _sendMessage(),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF006837), Color(0xFF008c45)],
                ),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: _isSending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.send_rounded, color: Colors.white),
                onPressed: _isSending ? null : _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
