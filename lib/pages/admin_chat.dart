// ignore_for_file: prefer_interpolation_to_compose_strings, unused_catch_stack, use_build_context_synchronously, unnecessary_null_comparison

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AdminChatPage extends StatefulWidget {
  final int grievanceId;
  final int adminId;
  final int? districtId;

  const AdminChatPage({
    super.key,
    required this.grievanceId,
    required this.adminId,
    this.districtId,
  });

  @override
  State<AdminChatPage> createState() => _AdminChatPageState();
}

class _AdminChatPageState extends State<AdminChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> messages = [];

  bool isSending = false;
  bool isFetching = false;
  bool _isDisposed = false;

  Timer? _autoRefreshTimer;
  String? _lastMessageId;
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      print('='.padRight(60, '='));
      print('🟢 ADMIN CHAT INITIALIZED');
      print('    Grievance ID: ${widget.grievanceId}');
      print('    Admin ID: ${widget.adminId}');
      print('    District ID: ${widget.districtId}');
      print('='.padRight(60, '='));
    }

    _loadLocalMessages().then((_) {
      _safeFetchMessages();
    });

    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 8), (timer) {
      if (!_isDisposed && mounted && !isSending && !isFetching) {
        _safeFetchMessages(silentCheck: true);
      }
    });
  }

  @override
  void dispose() {
    if (kDebugMode) print('🔴 ADMIN CHAT DISPOSED');
    _isDisposed = true;
    _autoRefreshTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _safeFetchMessages({bool silentCheck = false}) async {
    if (isFetching) return;
    await fetchChatMessages(silentCheck: silentCheck);
  }

  Future<void> _loadLocalMessages() async {
    try {
      if (kDebugMode) print('📂 LOADING LOCAL MESSAGES...');
      final prefs = await SharedPreferences.getInstance();
      final cachedChat = prefs.getString('chat_admin_${widget.grievanceId}');

      if (cachedChat != null) {
        if (kDebugMode) print('✅ LOCAL CACHE FOUND');
        final List<dynamic> localMessages = json.decode(cachedChat);
        if (kDebugMode) print('📦 LOCAL MESSAGES: ${localMessages.length}');

        if (mounted && !_isDisposed) {
          setState(() {
            messages = List<Map<String, dynamic>>.from(localMessages);
            _lastMessageCount = messages.length;
          });
          if (messages.isNotEmpty) {
            _lastMessageId = messages.last['id']?.toString();
          }
          _scrollToBottom();
        }
      } else {
        if (kDebugMode) print('❌ NO LOCAL CACHE');
      }
    } catch (e) {
      if (kDebugMode) print('❌ LOAD ERROR: $e');
    }
  }

  Future<void> fetchChatMessages({bool silentCheck = false}) async {
    if (_isDisposed || !mounted) return;
    if (isFetching) return;

    isFetching = true;

    try {
      // ✅ SINGLE API: grivence_chatbox_api.php
      final apiUrl =
          'https://apha.in/api/grivence_chatbox_api.php?action=chat&grievance_id=${widget.grievanceId}&admin_id=${widget.adminId}';

      if (kDebugMode && !silentCheck) {
        print('📡 FETCHING FROM: $apiUrl');
      }

      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () => throw TimeoutException('API Timeout'),
          );

      if (!mounted || _isDisposed) return;

      if (kDebugMode && !silentCheck) {
        print('📥 Response Status: ${response.statusCode}');
        print('📥 Response Body: ${response.body}');
      }

      List<dynamic> allMessages = [];

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 'success') {
          // Check both possible structures
          allMessages =
              jsonData['messages'] ?? jsonData['data']?['messages'] ?? [];

          if (kDebugMode && !silentCheck) {
            print('📥 FETCHED: ${allMessages.length} messages');
          }
        } else {
          if (kDebugMode && !silentCheck) {
            print('❌ API Error: ${jsonData["message"]}');
          }
        }
      } else {
        if (kDebugMode && !silentCheck) {
          print('❌ HTTP Error: ${response.statusCode}');
        }
      }

      if (allMessages.isEmpty && messages.isEmpty) {
        if (!silentCheck && kDebugMode) print('⚠️ NO MESSAGES');
        return;
      }

      if (silentCheck && allMessages.length <= _lastMessageCount) return;

      // ✅ Process messages
      if (allMessages.isNotEmpty) {
        final fetchedMessages = allMessages.map((msg) {
          final msgId = msg['id']?.toString();
          final senderType = msg['sender_type']?.toString().toLowerCase() ?? '';
          final adminId = msg['admin_id'];
          final isOriginal = msg['is_original'] == true;

          // Determine if it's an admin message
          bool isAdminMessage = false;

          if (isOriginal) {
            // Original grievance = User message
            isAdminMessage = false;
          } else if (senderType == 'admin' || adminId != null) {
            // Has admin marker = Admin message
            isAdminMessage = true;
          } else {
            // Default = User message
            isAdminMessage = false;
          }

          if (kDebugMode && !silentCheck) {
            print(
              '📨 ID:$msgId | sender:$senderType | admin_id:$adminId | orig:$isOriginal → isAdmin:$isAdminMessage',
            );
          }

          return {
            'id': msgId ?? DateTime.now().millisecondsSinceEpoch.toString(),
            'is_user_message': isAdminMessage ? 0 : 1,
            'reply_message': msg['message']?.toString() ?? '',
            'created_at':
                msg['created_at']?.toString() ?? DateTime.now().toString(),
            'is_read': msg['is_read'] ?? 0,
            'sender_type': isAdminMessage ? 'admin' : 'user',
            'admin_id': isAdminMessage ? (adminId ?? widget.adminId) : null,
            'is_original': isOriginal,
          };
        }).toList();

        // Sort by time
        fetchedMessages.sort((a, b) {
          try {
            final dateA = DateTime.parse(a['created_at']);
            final dateB = DateTime.parse(b['created_at']);
            return dateA.compareTo(dateB);
          } catch (e) {
            return 0;
          }
        });

        final String? newLastMessageId = fetchedMessages.isNotEmpty
            ? fetchedMessages.last['id']?.toString()
            : null;
        final bool hasNewMessages =
            newLastMessageId != null && newLastMessageId != _lastMessageId;

        if (hasNewMessages || !listEquals(messages, fetchedMessages)) {
          _lastMessageId = newLastMessageId;
          _lastMessageCount = fetchedMessages.length;

          if (mounted && !_isDisposed) {
            setState(() {
              messages = fetchedMessages;
            });

            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(
              'chat_admin_${widget.grievanceId}',
              json.encode(messages),
            );
            if (kDebugMode)
              print('💾 SAVED TO CACHE (${messages.length} messages)');

            _scrollToBottom();
          }
        }
      }
    } catch (e) {
      if (!silentCheck && kDebugMode) print('❌ FETCH ERROR: $e');
    } finally {
      isFetching = false;
    }
  }

  Future<void> sendMessage() async {
    if (_isDisposed || !mounted) return;

    final messageText = _messageController.text.trim();
    if (messageText.isEmpty) return;
    if (isSending) return;

    if (kDebugMode) print('\n📤 SENDING MESSAGE: $messageText');

    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempTimestamp = DateTime.now().toString();

    setState(() => isSending = true);

    final tempMessage = {
      'id': tempId,
      'is_user_message': 0, // Admin → Right side
      'reply_message': messageText,
      'created_at': tempTimestamp,
      'is_read': 0,
      'sender_type': 'admin',
      'admin_id': widget.adminId,
    };

    setState(() {
      messages.add(tempMessage);
      _lastMessageCount = messages.length;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'chat_admin_${widget.grievanceId}',
        json.encode(messages),
      );
    } catch (e) {
      if (kDebugMode) print('❌ CACHE ERROR: $e');
    }

    try {
      final encodedMessage = Uri.encodeComponent(messageText);
      String apiUrl =
          'https://apha.in/api/grivence_chatbox_api.php?action=reply&grievance_id=${widget.grievanceId}&admin_id=${widget.adminId}&message=$encodedMessage';

      if (widget.districtId != null) {
        apiUrl += '&district_id=${widget.districtId}';
      }

      if (kDebugMode) print('📤 SEND URL: $apiUrl');

      final url = Uri.parse(apiUrl);
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (kDebugMode)
        print('📥 SEND Response: ${response.statusCode} - ${response.body}');

      if (!mounted || _isDisposed) return;

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 'success') {
          final replyId = jsonResponse['data']?['reply_id']?.toString();
          final createdAt = jsonResponse['data']?['created_at']?.toString();

          if (mounted && !_isDisposed) {
            setState(() {
              final index = messages.indexWhere((m) => m['id'] == tempId);
              if (index != -1) {
                messages[index] = {
                  'id': replyId ?? tempId,
                  'is_user_message': 0,
                  'reply_message': messageText,
                  'created_at': createdAt ?? tempTimestamp,
                  'is_read': 0,
                  'sender_type': 'admin',
                  'admin_id': widget.adminId,
                };
              }
            });

            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(
              'chat_admin_${widget.grievanceId}',
              json.encode(messages),
            );

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Message sent'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 1),
              ),
            );
          }
        } else {
          if (kDebugMode) print('❌ Send failed: ${jsonResponse["message"]}');
          _handleSendError(tempId);
        }
      } else {
        if (kDebugMode) print('❌ HTTP Error: ${response.statusCode}');
        _handleSendError(tempId);
      }
    } catch (e) {
      if (kDebugMode) print('❌ SEND ERROR: $e');
      _handleSendError(tempId);
    } finally {
      if (mounted && !_isDisposed) setState(() => isSending = false);
    }
  }

  Future<void> _handleSendError(String tempId) async {
    final index = messages.indexWhere((m) => m['id'] == tempId);
    if (index != -1) {
      setState(() {
        messages[index]['local_only'] = true;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'chat_admin_${widget.grievanceId}',
        json.encode(messages),
      );
    }
  }

  void _scrollToBottom() {
    if (!mounted || _isDisposed) return;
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

  String _formatTime(String? dateTime) {
    if (dateTime == null) return '';
    try {
      final dt = DateTime.parse(dateTime).toLocal();
      final now = DateTime.now().toLocal();
      final difference = now.difference(dt);
      if (difference.inDays == 0) {
        return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else {
        return '${dt.day}/${dt.month}/${dt.year}';
      }
    } catch (e) {
      return '';
    }
  }

  Widget _buildReadReceipt(Map<String, dynamic> msg) {
    final bool isUser = msg['is_user_message'] == 1;
    if (isUser) return const SizedBox.shrink();

    final bool isTemp = msg['id']?.toString().startsWith('temp_') == true;
    final bool isLocalOnly = msg['local_only'] == true;

    if (isTemp)
      return const Icon(Icons.access_time, size: 14, color: Colors.white70);
    if (isLocalOnly)
      return const Icon(Icons.cloud_off, size: 14, color: Colors.yellow);

    final isRead = msg['is_read'] == 1;
    return Icon(
      isRead ? Icons.done_all : Icons.done,
      size: 14,
      color: isRead ? Colors.blueAccent : Colors.white70,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Header
          SafeArea(
            bottom: false,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF006837), Color(0xFF004d28)],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF006837).withOpacity(0.4),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/images/logo.jpg',
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'APHA Admin',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),
          // Messages List
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(color: Colors.white),
              child: messages.isEmpty
                  ? const Center(
                      child: Text(
                        'No messages yet. Start the conversation.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        final bool isUserMessage = msg['is_user_message'] == 1;

                        return Align(
                          alignment: isUserMessage
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.75,
                            ),
                            decoration: BoxDecoration(
                              color: isUserMessage
                                  ? Colors.grey.shade200
                                  : const Color(0xFF006837),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: isUserMessage
                                    ? const Radius.circular(4)
                                    : const Radius.circular(16),
                                bottomRight: isUserMessage
                                    ? const Radius.circular(16)
                                    : const Radius.circular(4),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isUserMessage ? 'User' : 'Admin',
                                  style: TextStyle(
                                    color: isUserMessage
                                        ? Colors.grey.shade700
                                        : Colors.white.withOpacity(0.8),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        msg['reply_message'] ?? '',
                                        style: TextStyle(
                                          color: isUserMessage
                                              ? Colors.black87
                                              : Colors.white,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Row(
                                      children: [
                                        Text(
                                          _formatTime(msg['created_at']),
                                          style: TextStyle(
                                            color: isUserMessage
                                                ? Colors.black54
                                                : Colors.white70,
                                            fontSize: 11,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        if (!isUserMessage)
                                          _buildReadReceipt(msg),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          // Input Box
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type your reply...',
                      border: InputBorder.none,
                    ),
                    maxLines: null,
                    enabled: !isSending,
                  ),
                ),
                Material(
                  color: isSending
                      ? Colors.grey.shade400
                      : const Color(0xFF006837),
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: isSending ? null : sendMessage,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: isSending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
