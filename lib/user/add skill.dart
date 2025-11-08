import 'package:developer_collab/user/register.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Addskills extends StatefulWidget {
  const Addskills({super.key});

  @override
  State<Addskills> createState() => _AddskillsState();
}

class _AddskillsState extends State<Addskills> {
  TextEditingController Skill = TextEditingController();
  TextEditingController exp = TextEditingController();
  TextEditingController desc = TextEditingController();
  final formkey = GlobalKey<FormState>();

  Future<void> post_skill(context) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      int? loginid = prefs.getInt('login_id');

      final response = await dio.post(
        '$baseurl/Skill_API/$loginid',
        data: {
          'SkillName': Skill.text,
          'Description': desc.text,
          'Experience': exp.text,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('skill added successfully')),
        );
        Skill.clear();
        desc.clear();
        exp.clear();
        // Refresh
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to add skill')));
      }
    } catch (e) {
      print("Error in post_com: $e");
    }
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
              child: Form(
                key: formkey,
                child: SingleChildScrollView(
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
                      SizedBox(height: 80),
                      Text(
                        'ADD YOUR SKILL',
                        style: TextStyle(
                          color: const Color.fromARGB(255, 254, 255, 255),
                          fontWeight: FontWeight.bold,
                          fontSize: 34,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Tell Us What You Are Good At!',
                        style: TextStyle(
                          color: const Color.fromARGB(169, 255, 255, 255),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 30),
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: Skill,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter your skill';
                                }
                                return null;
                              },
                              style: TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                label: Text(
                                  'Add New Skill',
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
                            TextFormField(
                              maxLines: 4,
                              controller: desc,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter description';
                                }
                                return null;
                              },
                              style: TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                label: Text(
                                  'Description',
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
                            TextFormField(
                              controller: exp,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter your experience';
                                }
                                return null;
                              },
                              style: TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                label: Text(
                                  'Experience ',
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
                            SizedBox(height: 40),
                            ElevatedButton(
                              onPressed: () {
                                post_skill(context);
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
                                ' ADD SKILL',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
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
