import 'package:developer_collab/user/register.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class AddMembers extends StatefulWidget {
  final int groupId;
  const AddMembers({super.key, required this.groupId});

  @override
  State<AddMembers> createState() => _AddMembersState();
}

class _AddMembersState extends State<AddMembers> {
  List<dynamic> suggestions = [];
  Set<int> existingMembers = {}; // Track already added members
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMembersAndSuggestions();
  }

  Future<void> _loadMembersAndSuggestions() async {
    await _getExistingMembers();
    await _getSuggestions();
    setState(() {
      isLoading = false;
    });
  }

  // Fetch existing members to exclude them from suggestions
  Future<void> _getExistingMembers() async {
    try {
      final response = await dio.get('$baseurl/ViewGroupUsers_API/${widget.groupId}');
      print('Existing members: ${response.data}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        List<dynamic> data = response.data ?? [];
        // Extract user_id from API response safely
        existingMembers = data
            .map((m) => m['user_id'])
            .where((id) => id != null)
            .cast<int>()
            .toSet();
      }
    } catch (e) {
      print("Error fetching existing members: $e");
    }
  }

  // Fetch suggested users and filter out existing members
  Future<void> _getSuggestions() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      int? loginId = prefs.getInt('login_id');
      if (loginId == null) return;

      final response = await dio.get('$baseurl/SuggestUsers_API/$loginId');
      if (response.statusCode == 200 || response.statusCode == 201) {
        List<dynamic> allSuggestions = response.data ?? [];
        // Filter out users who are already members
        _filterSuggestions(allSuggestions);
      }
    } catch (e) {
      print("Error fetching suggestions: $e");
    }
  }

  // Filter suggestions to exclude existing members
  void _filterSuggestions(List<dynamic> allSuggestions) {
    setState(() {
      suggestions = allSuggestions
          .where((s) => !existingMembers.contains(s['id']))
          .toList();
    });
  }

  // Add a member to the group
  Future<void> _addMember(int userId) async {
    try {
      final response = await dio.post(
        '$baseurl/Add_Members_API/${widget.groupId}',
        data: {'user_ids': [userId]},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Member added successfully')),
        );
        
        // Update state to remove the added member from suggestions
        setState(() {
          existingMembers.add(userId);
          suggestions.removeWhere((s) => s['id'] == userId);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add member')),
        );
      }
    } catch (e) {
      print("Error adding member: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error adding member')),
      );
    }
  }

  // Refresh the suggestions list
  Future<void> _refreshSuggestions() async {
    setState(() {
      isLoading = true;
    });
    await _loadMembersAndSuggestions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Members'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshSuggestions,
          ),
        ],
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _refreshSuggestions,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/logo.png',
                              height: 60,
                              width: 60,
                            ),
                            const SizedBox(width: 8),
                            Column(
                              children: const [
                                Text(
                                  'DEV_SYNC',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 28,
                                  ),
                                ),
                                Text(
                                  'Developer Collaboration Hub',
                                  style: TextStyle(
                                    color: Color.fromARGB(179, 255, 255, 255),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 8.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        const Padding(
                          padding: EdgeInsets.only(left: 20.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Suggestions',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                              ),
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(left: 24.0, top: 4),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Find Your Next Collaboration',
                              style: TextStyle(
                                color: Color.fromARGB(188, 255, 255, 255),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        suggestions.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(20),
                                child: Text(
                                  'No new suggestions available',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: suggestions.length,
                                itemBuilder: (context, index) {
                                  final sugg = suggestions[index];
                                  final userId = sugg['id'] ?? 0;

                                  return Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Card(
                                      elevation: 8,
                                      color: const Color.fromARGB(133, 73, 159, 230),
                                      child: ListTile(
                                        title: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 10.0),
                                          child: Text(
                                            sugg['name'] ?? 'Unknown User',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        trailing: CircleAvatar(
                                          backgroundColor: Colors.green,
                                          child: IconButton(
                                            onPressed: () {
                                              _addMember(userId);
                                            },
                                            icon: const Icon(
                                              Icons.add,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        subtitle: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                sugg['email'] ?? 'No email',
                                                style: const TextStyle(color: Colors.white),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                sugg['phone']?.toString() ?? 'No phone',
                                                style: const TextStyle(color: Colors.white),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}