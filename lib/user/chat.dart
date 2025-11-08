import 'package:developer_collab/user/addmembers.dart';
import 'package:developer_collab/user/register.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class GroupChatPage extends StatefulWidget {
  final String groupName;
  final String groupImage;
  final int groupid;

  const GroupChatPage({
    super.key,
    required this.groupName,
    required this.groupImage,
    required this.groupid,
  });

  @override
  State<GroupChatPage> createState() => _GroupChatPageState();
}

class _GroupChatPageState extends State<GroupChatPage> {
  final List<Map<String, String>> _messages = [];
  final List<Map<String, dynamic>> _files = [];
  final List<Map<String, dynamic>> _members = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _currentUserName;
  bool _showMembers = false;

  @override
  void initState() {
    super.initState();
    _getCurrentUser();
    get_file();
    _fetchGroupMembers();
  }

  Future<void> _fetchGroupMembers() async {
    try {
      final response = await dio.get(
        '$baseurl/ViewGroupUsers_API/${widget.groupid}',
      );
      print("Members Response: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        setState(() {
          _members.clear();
          if (data is List) {
            _members.addAll(
              data.map<Map<String, dynamic>>((member) {
                return {
                  'id': member['id']?.toString() ?? '',
                  'name': member['name']?.toString() ?? 'Unknown',
                  'email': member['email']?.toString() ?? '',
                  // 'profile_image': member['profile_image']?.toString() ?? '',
                };
              }),
            );
          } else if (data is Map) {
            _members.add({
              'id': data['id']?.toString() ?? '',
              'name': data['name']?.toString() ?? 'Unknown',
              'email': data['email']?.toString() ?? '',
              // 'profile_image': data['profile_image']?.toString() ?? '',
            });
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to fetch group members')),
        );
      }
    } catch (e) {
      print("Error fetching members: $e");
    }
  }

  Future<void> get_file() async {
    try {
      final response = await dio.get(
        '$baseurl/ViewGroupFile_API/${widget.groupid}',
      );
      print("File Response: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        setState(() {
          _files.clear();
          if (data is List) {
            _files.addAll(
              data.map<Map<String, dynamic>>((file) {
                return {
                  'document': file['Document']?.toString() ?? '',
                  'file_name': _getFileNameFromUrl(
                    file['Document']?.toString() ?? '',
                  ),
                  'timestamp': file['timestamp']?.toString() ?? '',
                };
              }),
            );
          } else if (data is Map) {
            _files.add({
              'document': data['Document']?.toString() ?? '',
              'file_name': _getFileNameFromUrl(
                data['Document']?.toString() ?? '',
              ),
              'timestamp': data['timestamp']?.toString() ?? '',
            });
          }
        });
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to fetch files')));
      }
    } catch (e) {
      print("Error fetching files: $e");
    }
  }

  String _getFileNameFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;
      if (pathSegments.isNotEmpty) {
        return pathSegments.last;
      }
      return 'Document';
    } catch (e) {
      return 'Document';
    }
  }

  Future<void> _openFileInBrowser(String fileUrl) async {
    try {
      print("Attempting to open file in browser: $fileUrl");

      if (fileUrl.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('File URL is empty')));
        return;
      }

      // Ensure the URL is complete
      String finalUrl = fileUrl;
      if (!fileUrl.startsWith('http://') && !fileUrl.startsWith('https://')) {
        // If it's a relative URL, prepend the base URL
        finalUrl = '$baseurl$fileUrl';
        print("Converted URL to: $finalUrl");
      }

      final uri = Uri.parse(finalUrl);

      print("Launching URL in browser: $finalUrl");
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication, // Opens in external browser
      );
    } catch (e) {
      print("Error opening file in browser: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error opening file: ${e.toString()}')),
      );
    }
  }

  void _showFilesDialog() {
    if (_files.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No files available')));
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D25),
        title: Row(
          children: [
            const Icon(Icons.attach_file, color: Colors.white70),
            const SizedBox(width: 8),
            Text(
              'Group Files (${_files.length})',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _files.length,
            itemBuilder: (context, index) {
              final file = _files[index];
              final fileName = file['file_name'] ?? 'Document';
              final fileUrl = file['document'] ?? '';

              return Card(
                color: const Color(0xFF252833),
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                  title: Text(
                    fileName,
                    style: const TextStyle(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: file['timestamp'] != null
                      ? Text(
                          _formatTimestamp(file['timestamp']),
                          style: const TextStyle(color: Colors.white54),
                        )
                      : null,
                  trailing: const Icon(
                    Icons.open_in_browser,
                    color: Colors.white70,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _openFileInBrowser(fileUrl);
                  },
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  void _toggleMembersView() {
    setState(() {
      _showMembers = !_showMembers;
    });
  }

  /// ✅ Get current user name from shared preferences
  Future<void> _getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? username =
        prefs.getString('username') ??
        prefs.getString('user_name') ??
        prefs.getString('name') ??
        'sachin';

    setState(() {
      _currentUserName = username;
    });

    debugPrint("Current username: $_currentUserName");
    _fetchMessages();
  }

  /// ✅ Send a message to the backend and update the local list
  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final int? loginId = prefs.getInt('login_id');
    if (loginId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not logged in')));
      return;
    }

    // Add locally first (optimistic update) - use current user name
    setState(() {
      _messages.add({
        'text': text,
        'sender': _currentUserName ?? 'sachin',
        'timestamp': DateTime.now().toString(),
      });
      _controller.clear();
    });

    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);

    try {
      final response = await dio.post(
        '$baseurl/SendMessage_API/$loginId/${widget.groupid}/',
        data: {'Message': text},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Refresh messages after successful send
        await _fetchMessages();
      } else {
        throw Exception('Failed to send message');
      }
    } catch (e) {
      debugPrint('Error sending message: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to send message')));

      // Remove the optimistic update if failed
      setState(() {
        _messages.removeLast();
      });
    }
  }

  /// ✅ Fetch all group messages
  Future<void> _fetchMessages() async {
    try {
      final response = await dio.get(
        '$baseurl/ViewGroupChat_API/${widget.groupid}',
      );

      debugPrint("Response: ${response.data}");
      debugPrint("Current username for comparison: $_currentUserName");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        setState(() {
          if (data is List) {
            _messages
              ..clear()
              ..addAll(
                data.map<Map<String, String>>((msg) {
                  return {
                    'id': msg['id']?.toString() ?? '',
                    'sender': msg['sender']?.toString() ?? '',
                    'text': msg['message']?.toString() ?? '',
                    'timestamp': msg['timestamp']?.toString() ?? '',
                  };
                }),
              );
          } else if (data is Map) {
            _messages
              ..clear()
              ..add({
                'id': data['id']?.toString() ?? '',
                'sender': data['sender']?.toString() ?? '',
                'text': data['message']?.toString() ?? '',
                'timestamp': data['timestamp']?.toString() ?? '',
              });
          } else {
            _messages.clear();
          }
        });

        // Scroll to bottom after loading messages
        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to fetch messages')),
        );
      }
    } catch (e) {
      debugPrint('Error fetching messages: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error fetching messages')));
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  /// ✅ UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0F16),
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            if (_showMembers)
              _buildMembersList()
            else
              Expanded(child: _buildMessageList()),
            _buildInputField(),
          ],
        ),
      ),
    );
  }

  /// 🧱 Members List
  Widget _buildMembersList() {
    return Expanded(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Icon(Icons.people, color: Colors.white70, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Group Members (${_members.length})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _members.isEmpty
                ? const Center(
                    child: Text(
                      'No members found',
                      style: TextStyle(color: Colors.white54, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _members.length,
                    itemBuilder: (context, index) {
                      final member = _members[index];
                      return Card(
                        color: const Color(0xFF252833),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.white24,
                            child: Icon(Icons.person),
                          ),
                          title: Text(
                            member['name'] ?? 'Unknown',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          subtitle:
                              member['email']?.toString().isNotEmpty == true
                              ? Text(
                                  member['email'] ?? '',
                                  style: const TextStyle(color: Colors.white54),
                                )
                              : null,
                          trailing: const Icon(
                            Icons.person,
                            color: Colors.white70,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// 🧱 Top Bar with PDF Icon Button
  Widget _buildAppBar(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF278ED2), Color(0xFF1363A6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white24,
            backgroundImage: widget.groupImage.startsWith('http')
                ? NetworkImage(widget.groupImage)
                : AssetImage(widget.groupImage) as ImageProvider,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.groupName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // PDF Files Icon Button
          Stack(
            children: [
              IconButton(
                onPressed: _showFilesDialog,
                icon: const Icon(Icons.attach_file, color: Colors.white),
                tooltip: 'Group Files',
              ),
              if (_files.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '${_files.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          // Add Members Icon Button
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddMembers(groupId: widget.groupid),
                ),
              );
            },
            icon: const Icon(Icons.person_add, color: Colors.white),
            tooltip: 'Add Members',
          ),
          // View Members Icon Button
          IconButton(
            onPressed: _toggleMembersView,
            icon: Icon(
              _showMembers ? Icons.chat : Icons.people,
              color: Colors.white,
            ),
            tooltip: _showMembers ? 'Show Chat' : 'Show Members',
          ),
        ],
      ),
    );
  }

  /// 🧱 Messages List
  Widget _buildMessageList() {
    if (_messages.isEmpty) {
      return const Center(
        child: Text(
          'No messages yet',
          style: TextStyle(color: Colors.white54, fontSize: 16),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListView.builder(
        controller: _scrollController,
        reverse: true,
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          final message = _messages[_messages.length - 1 - index];
          final isMe = message['sender'] == _currentUserName;

          return Align(
            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              decoration: BoxDecoration(
                gradient: isMe
                    ? const LinearGradient(
                        colors: [Color(0xFF278ED2), Color(0xFF1E5A99)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFF1A1D25), Color(0xFF252833)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(isMe ? 20 : 5),
                  topRight: Radius.circular(isMe ? 5 : 20),
                  bottomLeft: const Radius.circular(20),
                  bottomRight: const Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    Text(
                      message['sender'] ?? '',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  Text(
                    message['text'] ?? '',
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTimestamp(message['timestamp'] ?? ''),
                    style: const TextStyle(color: Colors.white38, fontSize: 10),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// 🧱 Format timestamp for better display
  String _formatTimestamp(String timestamp) {
    try {
      final dateTime = timestamp.contains(' ')
          ? DateTime.parse(timestamp.replaceAll(' ', 'T'))
          : DateTime.parse(timestamp);
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return timestamp;
    }
  }

  /// 🧱 Input Field
  Widget _buildInputField() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1D25),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _controller,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(color: Colors.white54, fontSize: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: Color(0xFF278ED2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
