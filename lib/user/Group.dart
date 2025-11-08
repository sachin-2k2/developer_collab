import 'dart:io';

import 'package:developer_collab/user/register.dart';
import 'package:developer_collab/user/viewgroup.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

class CreateTeamPage extends StatefulWidget {
  const CreateTeamPage({super.key});

  @override
  State<CreateTeamPage> createState() => _CreateTeamPageState();
}

class _CreateTeamPageState extends State<CreateTeamPage> {
  TextEditingController gname = TextEditingController();
  TextEditingController desc = TextEditingController();
  final formkey = GlobalKey<FormState>();
  File? _groupImage;
  List<PlatformFile>? _pickedFiles;

  // 🔹 Pick group image from gallery
  Future<void> pickGroupImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedImage = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedImage != null) {
      setState(() {
        _groupImage = File(pickedImage.path);
      });
    }
  }

  // 🔹 Pick only PDF files
  Future<void> pickProjectFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf'], // ✅ Only PDFs allowed
    );

    if (result != null) {
      setState(() {
        _pickedFiles = result.files;
      });
    }
  }

  // ✅ Corrected API Method
  Future<void> post_group(BuildContext context) async {
    if (!formkey.currentState!.validate()) return;

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      int? loginid = prefs.getInt('login_id');

      if (loginid == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('User not logged in')));
        return;
      }

      if (_groupImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a group image')),
        );
        return;
      }

      if (_pickedFiles == null || _pickedFiles!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please upload at least one PDF file')),
        );
        return;
      }

      // 🔹 Prepare Multipart Data
      List<MultipartFile> pdfFiles = [];
      for (var file in _pickedFiles!) {
        pdfFiles.add(
          await MultipartFile.fromFile(file.path!, filename: file.name),
        );
      }

      final formData = FormData.fromMap({
        'GroupName': gname.text,
        'Description': desc.text,
        'Img': await MultipartFile.fromFile(
          _groupImage!.path,
          filename: _groupImage!.path.split('/').last,
        ),
        'Document': pdfFiles,
      });

      // 🔹 API Call
      final response = await dio.post(
        '$baseurl/Add_Group_API/$loginid',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => Suggestions()),
        // );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Group created successfully'),
            backgroundColor: Colors.green,
          ),
        );
        gname.clear();
        desc.clear();
        setState(() {
          _groupImage = null;
          _pickedFiles = [];
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: ${response.statusMessage}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      print("❌ Error in post_group: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0F16),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Form(
            key: formkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),

                // 🔹 Logo section
                Center(
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        height: 60,
                        width: 60,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'DEV_SYNC',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                        ),
                      ),
                      const Text(
                        'Developer Collaboration Hub',
                        style: TextStyle(
                          color: Color.fromARGB(179, 255, 255, 255),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                const Text(
                  "Create Your Team",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Build your collaboration hub",
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 25),

                // Group Name
                const Text(
                  "Group Name",
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: gname,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "e.g., Project Quantum Leap",
                    hintStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF1A1D25),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? "Enter group name" : null,
                ),

                const SizedBox(height: 20),

                // Group Description
                const Text(
                  "Group Description",
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: desc,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: "Tell your team about the project...",
                    hintStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF1A1D25),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? "Enter group description" : null,
                ),

                const SizedBox(height: 20),

                // 🔹 Circular Group Image Picker
                Center(
                  child: GestureDetector(
                    onTap: pickGroupImage,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: const Color(0xFF1A1D25),
                      backgroundImage: _groupImage != null
                          ? FileImage(_groupImage!)
                          : null,
                      child: _groupImage == null
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.camera_alt_outlined,
                                  color: Colors.white54,
                                  size: 30,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  "Upload Image",
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ],
                            )
                          : null,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Add PDF Project Files Button
                OutlinedButton.icon(
                  onPressed: pickProjectFiles,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: Color.fromARGB(255, 39, 142, 210),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(
                    Icons.picture_as_pdf,
                    color: Color.fromARGB(255, 39, 142, 210),
                  ),
                  label: const Text(
                    "Add PDF Files",
                    style: TextStyle(color: Color.fromARGB(255, 39, 142, 210)),
                  ),
                ),

                if (_pickedFiles != null && _pickedFiles!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  const Text(
                    "Selected PDF Files:",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  ..._pickedFiles!.map(
                    (file) => Text(
                      "- ${file.name}",
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 25),

                // Create Group Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => post_group(context),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color.fromARGB(255, 39, 142, 210),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Create Group",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => MyGroupsPage()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color.fromARGB(255, 39, 142, 210),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "View Groups",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
