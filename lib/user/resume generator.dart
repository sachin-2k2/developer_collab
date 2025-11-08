import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';

class ResumeGenerator extends StatefulWidget {
  const ResumeGenerator({super.key});

  @override
  State<ResumeGenerator> createState() => _ResumeGeneratorState();
}

class _ResumeGeneratorState extends State<ResumeGenerator> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController roleController = TextEditingController();
  final TextEditingController skillsController = TextEditingController();
  final TextEditingController projectsController = TextEditingController();
  final TextEditingController educationController = TextEditingController();

  // New: Contact Info
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController linkedinController = TextEditingController();

  String generatedResume = "";
  bool isLoading = false; 

  final String apiKey = "AIzaSyCUigugkocmYWnNjC__XPzjH2f_SLtIZYc"; // ⚠️ replace with valid Gemini key

  // ---------------- AI Resume Generation ----------------
  Future<void> generateResume() async {
    if (skillsController.text.isEmpty ||
        nameController.text.isEmpty ||
        roleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    setState(() {
      isLoading = true;
      generatedResume = "";
    });

    try {
      final model = GenerativeModel(model: 'gemini-2.0-flash', apiKey: apiKey);

      final prompt = """
Generate a clean, ATS-friendly professional resume with the following details:

Name: ${nameController.text}
Role: ${roleController.text}
Email: ${emailController.text}
Phone: ${phoneController.text}
LinkedIn: ${linkedinController.text}
Skills: ${skillsController.text}
Projects: ${projectsController.text}
Education: ${educationController.text}

Strictly use this format (plain text only, no markdown or emojis):

SUMMARY
(2-6 lines professional summary)

SKILLS
(Bullet-style comma-separated list)

PROJECTS
(2-6 brief project descriptions)

EDUCATION
(Highest degree first, then others)

CONTACT
Email: ${emailController.text}
Phone: ${phoneController.text}
LinkedIn: ${linkedinController.text}
""";

      final response = await model.generateContent([Content.text(prompt)]);
      String cleanText = response.text ?? "";

      // Sanitize unwanted symbols or markdown
      cleanText = cleanText
          .replaceAll("*", "")
          .replaceAll("#", "")
          .replaceAll("**", "")
          .replaceAll("•", "-")
          .replaceAll(RegExp(r'\d️⃣'), "")
          .trim();

      setState(() {
        generatedResume = cleanText.isNotEmpty
            ? cleanText
            : "⚠️ No valid response from Gemini.";
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        generatedResume = "⚠️ Error generating resume: $e";
      });
    }
  }

  // ---------------- PDF Download Function ----------------
  Future<void> downloadResumeAsPdf() async {
    if (generatedResume.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please generate the resume first")),
      );
      return;
    }

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          final lines = generatedResume.split('\n');
          return [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header section
                pw.Text(
                  nameController.text,
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.black,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  roleController.text,
                  style: pw.TextStyle(
                    fontSize: 14,
                    color: PdfColors.grey700,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  "${emailController.text} | ${phoneController.text} | ${linkedinController.text}",
                  style: pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey600,
                  ),
                ),
                pw.Divider(thickness: 1, color: PdfColors.grey400),
                pw.SizedBox(height: 10),

                // Body content (AI-generated)
                ...lines.map((line) {
                  // Bold section titles
                  if (line.trim().isNotEmpty &&
                      (line.trim().toUpperCase() == line.trim()) &&
                      line.trim().length < 20) {
                    return pw.Padding(
                      padding: const pw.EdgeInsets.only(top: 10, bottom: 4),
                      child: pw.Text(
                        line.trim(),
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue800,
                        ),
                      ),
                    );
                  } else {
                    return pw.Text(
                      line.trim(),
                      style: const pw.TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: PdfColors.black,
                      ),
                    );
                  }
                }),
              ],
            ),
          ];
        },
      ),
    );

    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File("${dir.path}/resume_${nameController.text}.pdf");
      await file.writeAsBytes(await pdf.save());

      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: "resume_${nameController.text}.pdf",
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ ATS-friendly PDF generated!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ Error creating PDF: $e")),
      );
    }
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/logo.png', height: 55),
                    const SizedBox(width: 10),
                    const Column(
                      children: [
                        Text(
                          "DEV_SYNC",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "Resume Generator",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // Text fields
                customTextField("Full Name", nameController),
                customTextField("Desired Role", roleController),
                customTextField("Email", emailController),
                customTextField("Phone Number", phoneController),
                customTextField("LinkedIn URL", linkedinController),
                customTextField("Skills (comma-separated)", skillsController),
                customTextField("Projects (optional)", projectsController),
                customTextField("Education (optional)", educationController),

                const SizedBox(height: 20),

                // Generate Button
                GestureDetector(
                  onTap: isLoading ? null : generateResume,
                  child: gradientButton(
                    isLoading ? "Generating..." : "Generate Resume",
                    isLoading,
                  ),
                ),
               const SizedBox(height: 30),

                if (generatedResume.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      generatedResume,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                if (generatedResume.isNotEmpty)
                  GestureDetector(
                    onTap: downloadResumeAsPdf,
                    child: gradientButton("Download as PDF", false),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // -------------- Reusable Widgets --------------
  Widget customTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.white70),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget gradientButton(String text, bool loading) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(
          colors: [
            Color.fromARGB(255, 79, 163, 232),
            Colors.blue,
          ],
        ),
      ),
      child: Center(
        child: loading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
      ),
    );
  }
}
