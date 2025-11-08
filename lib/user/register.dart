import 'package:developer_collab/user/login.dart';
import 'package:flutter/material.dart';

import 'package:dio/dio.dart';

class Registerpage extends StatefulWidget {
  const Registerpage({super.key});

  @override
  State<Registerpage> createState() => _RegisterpageState();
}

final baseurl = 'http://192.168.1.48:5000';
Dio dio = Dio();

class _RegisterpageState extends State<Registerpage> {
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController phno = TextEditingController();
  TextEditingController pass = TextEditingController();
  final formkey = GlobalKey<FormState>();

  Future<void> post_reg(context) async {
    try {
      final response = await dio.post(
        '$baseurl/User_API/',
        data: {
          'Username': email.text,
          'Password': pass.text,
          'Name': name.text,
          'Phone': phno.text,
          'Email': email.text,
        },
      );

      print(response.data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Loginpage()),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful')),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Registration failed')));
      }
    } catch (e) {
      print("❌ Registration error: $e");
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
          child: SafeArea(
            child: SingleChildScrollView(
              child: Form(
                key: formkey,
                child: Column(
                  children: [
                    SizedBox(height: 40),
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
                    SizedBox(height: 40),
                    Text(
                      'Create Account',
                      style: TextStyle(
                        color: const Color.fromARGB(255, 247, 253, 253),
                        fontWeight: FontWeight.bold,
                        fontSize: 34,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Join the Hub',
                      style: TextStyle(
                        color: const Color.fromARGB(169, 255, 255, 255),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 30),
                    Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: name,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Enter your name';
                              }
                              return null;
                            },
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              label: Text(
                                'Name',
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
                          SizedBox(height: 30),
                          TextFormField(
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Enter your phone No';
                              }
                              return null;
                            },
                            controller: phno,
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              label: Text(
                                'Phone No',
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
                          SizedBox(height: 30),
                          TextFormField(
                            controller: email,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Enter your email';
                              }
                              return null;
                            },
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              label: Text(
                                'Email',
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
                          SizedBox(height: 30),
                          TextFormField(
                            controller: pass,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Enter your password';
                              }
                              return null;
                            },
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              label: Text(
                                'Password',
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
                          SizedBox(height: 30),
                          ElevatedButton(
                            onPressed: () {
                              if (formkey.currentState!.validate()) {
                                post_reg(context);
                              }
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
                              ' REGISTER',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
