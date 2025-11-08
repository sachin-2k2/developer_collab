import 'package:developer_collab/user/home.dart';
import 'package:developer_collab/user/login.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class splash_page extends StatefulWidget {
  const splash_page({super.key});

  @override
  State<splash_page> createState() => _splash_pasgeState();
}

class _splash_pasgeState extends State<splash_page> {
  Future<void> check_login() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    bool is_loged = pref.getBool('logged') ?? false;
    await Future.delayed(Duration(seconds: 1));
    if (is_loged) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Homepage()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Loginpage()),
      );
    }
  }

  @override
  void initState() {
    check_login();
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 18, 18, 18),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // CircleAvatar(
            //   backgroundColor: const Color.fromARGB(255, 251, 251, 251),
            //   radius: 100,
            //   backgroundImage: AssetImage('assets/images/icon.png'),
            // ),
            Container(
              height: 180,
              width: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
              ),
              child: Column(
                children: [
                  Image.asset('assets/images/logo.png'),
                  Text(
                    'Dev_Sync',
                    style: TextStyle(
                      color: const Color.fromARGB(255, 252, 251, 251),
                      fontWeight: FontWeight.bold,
                      fontSize: 30,
                    ),
                  ),
                  Text(
                    'Developer Collaboration Hub',
                    style: TextStyle(
                      fontSize: 8,
                      color: const Color.fromARGB(255, 252, 251, 251),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
