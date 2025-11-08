import 'package:developer_collab/user/register.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Complaint extends StatefulWidget {
  const Complaint({super.key});

  @override
  State<Complaint> createState() => _ComplaintState();
}

class _ComplaintState extends State<Complaint> {
  TextEditingController comp = TextEditingController();
  final formkey = GlobalKey<FormState>();
  List<dynamic> replayList = [];

  Future<void> post_com(context) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      int? loginid = prefs.getInt('login_id');

      final response = await dio.post(
        '$baseurl/Complaint_API/$loginid/',
        data: {'Complaint': comp.text},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Complaint submitted successfully')),
        );
        comp.clear();
        // Refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit complaint')),
        );
      }
    } catch (e) {
      print("Error in post_com: $e");
    }
  }

  Future<void> get_replay(context) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      int? loginid = prefs.getInt('login_id');

      final response = await dio.get('$baseurl/Complaint_API/$loginid/');
      print("Response: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          // ✅ Handle both list or single object
          if (response.data is List) {
            replayList = response.data;
          } else if (response.data is Map) {
            replayList = [response.data];
          } else {
            replayList = [];
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to fetch complaint')),
        );
      }
    } catch (e) {
      print("Error fetching replay: $e");
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    get_replay(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          height: double.infinity,
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/background.png'),

              fit: BoxFit.cover,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SafeArea(
              child: SingleChildScrollView(
                child: Form(
                  key: formkey,
                  child: Column(
                    children: [
                      SizedBox(height: 60),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/logo.png',
                              height: 60,
                              width: 60,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 8.0,
                                right: 8,
                                bottom: 8,
                              ),
                              child: Column(
                                children: [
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
                                      color: const Color.fromARGB(
                                        179,
                                        255,
                                        255,
                                        255,
                                      ),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 8.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 50),
                      Padding(
                        padding: const EdgeInsets.only(left: 14.0),
                        child: Row(
                          children: [
                            Column(
                              children: [
                                Text(
                                  'Raise Your Complaint',
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      254,
                                      255,
                                      255,
                                    ),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                  ),
                                ),

                                SizedBox(height: 5),
                                Padding(
                                  padding: const EdgeInsets.only(right: 50.0),
                                  child: Text(
                                    "Tell Us What's Wrong ",
                                    style: TextStyle(
                                      color: const Color.fromARGB(
                                        169,
                                        255,
                                        255,
                                        255,
                                      ),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 30),
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          children: [
                            TextFormField(
                              maxLines: 10,
                              validator: (value) {
                                if (formkey.currentState!.validate()) {
                                  return 'Enter Your Complaint';
                                }
                                return null;
                              },
                              controller: comp,
                              style: TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                label: Text(
                                  'Describe Your Complaint',
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      206,
                                      255,
                                      255,
                                      255,
                                    ),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(
                                    color: const Color.fromARGB(
                                      255,
                                      101,
                                      173,
                                      174,
                                    ),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(
                                    color: const Color.fromARGB(
                                      255,
                                      101,
                                      173,
                                      174,
                                    ),
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(
                                    color: const Color.fromARGB(
                                      255,
                                      101,
                                      173,
                                      174,
                                    ),
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                            ),
                            SizedBox(height: 50),

                            SizedBox(height: 40),
                            ElevatedButton(
                              onPressed: () {
                                post_com(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  39,
                                  154,
                                  193,
                                ),
                                minimumSize: Size(200, 50),
                              ),
                              child: Text(
                                ' SUBMIT',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20,),
                      Padding(
                        padding: EdgeInsets.only(right: 280.0, top: 30),
                        child: Text(
                          'Reply:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: 40,),
                      // Display complaints list
                      replayList.isEmpty
                          ? const Center(
                              child: Text(
                                "No complaints yet",
                                style: TextStyle(color: Colors.white),
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: replayList.length,
                              itemBuilder: (context, index) {
                                final item = replayList[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  elevation: 3,
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Complaint: ${item['Complaint'] ?? 'N/A'}",
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          "Date: ${item['Date'] ?? 'Unknown'}",
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          "Reply: ${item['Reply'] ?? 'No reply yet'}",
                                          style: TextStyle(
                                            color: item['Reply'] == null
                                                ? Colors.grey
                                                : Colors.green[700],
                                          ),
                                        ),
                                      ],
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
        ),
      ),
    );
  }
}
