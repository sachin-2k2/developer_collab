import 'package:developer_collab/user/home.dart';
import 'package:developer_collab/user/register.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Loginpage extends StatefulWidget {
  const Loginpage({super.key});

  @override
  State<Loginpage> createState() => _LoginpageState();
}

int? loginid;

class _LoginpageState extends State<Loginpage> {
  TextEditingController usrname = TextEditingController();
  TextEditingController pass = TextEditingController();
  final fromkey = GlobalKey<FormState>();

  Future<void> login_splash(context) async {
    SharedPreferences log_in = await SharedPreferences.getInstance();
    await log_in.setBool('logged', true);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => Homepage()),
    );
  }

  Future<void> post_login(context) async {
    try {
      final response = await dio.post(
        '$baseurl/Login_API/',
        data: {'Username': usrname.text, 'Password': pass.text},
      );
      print(response.data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        loginid = response.data['login_id'];
        SharedPreferences prefs = await SharedPreferences.getInstance();
        
        // ✅ STORE BOTH LOGIN ID AND USERNAME
        prefs.setInt('login_id', loginid!);
        prefs.setString('username', usrname.text); // Store the username
        
        print('Login ID: $loginid');
        print('Username: ${usrname.text}');
        
        login_splash(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Login successful')));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Login failed')));
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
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
              child: SingleChildScrollView(
                child: Form(
                  key: fromkey,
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
                        'Welcome Back!',
                        style: TextStyle(
                          color: const Color.fromARGB(255, 36, 194, 209),
                          fontWeight: FontWeight.bold,
                          fontSize: 34,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Log in to continue ',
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
                              controller: usrname,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter your username';
                                }
                                return null;
                              },
                              style: TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                label: Text(
                                  'Username',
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
                              controller: pass,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter your password';
                                }
                                return null;
                              },
                              obscureText: true, // Added for security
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
                            SizedBox(height: 40),
                            ElevatedButton(
                              onPressed: () {
                                if (fromkey.currentState!.validate()) {
                                  post_login(context);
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
                                ' LOG IN',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(height: 100),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Don't Have An Account?",
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      245,
                                      244,
                                      244,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Registerpage(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'Register',
                                    style: TextStyle(
                                      color: const Color.fromARGB(
                                        255,
                                        56,
                                        185,
                                        221,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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