// ARYS Rx - Updated Version with Improvements
// PART 1 OF 4: Main app setup, authentication, and medication setup
import 'package:flutter/material.dart';
import 'dart:math' as math;

// Global state
Map<String, Map<String, String>> globalDoseLog = {};
List<Map<String, dynamic>> globalMedications = [];
List<int> globalReminderMinutes = [0];
Map<String, Map<String, String>> globalUserAccounts = {};
Map<String, String>? currentUserProfile;
Set<String> usersCompletedOnboarding = {}; // Track who has seen onboarding
Map<String, DateTime> userSignupDates = {};

void main() {
  // Suppress keyboard event warnings (known Flutter bug)
  FlutterError.onError = (FlutterErrorDetails details) {
    if (details.exception.toString().contains('KeyUpEvent') ||
        details.exception.toString().contains('_pressedKeys.containsKey')) {
      // Ignore keyboard event bugs
      return;
    }
    FlutterError.presentError(details);
  };
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ARYS Rx',
      theme: ThemeData(useMaterial3: true),
      home: const AuthPage(),
    );
  }
}

// Auth Page
// Updated Auth Page with Blue Wave and Forgot Password
// Replace your existing AuthPage class with this version
//STOP HERE!!!!!
// COMPLETE CODE - COPY FROM HERE
// Replace everything from AuthPage onwards

// Auth Page
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  final medicalId = TextEditingController();
  final insurer = TextEditingController();
  final phone = TextEditingController();
  String? emailError;

  bool _isValidEmail(String emailText) {
    final regex = RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$');
    return regex.hasMatch(emailText);
  }

  void submit() {
    setState(() {
      emailError = null;
    });

    if (!_isValidEmail(email.text.trim())) {
      setState(() {
        emailError = "Please enter a valid email address";
      });
      return;
    }

    if (password.text.isEmpty) {
      _showError("Please enter a password");
      return;
    }

    if (!isLogin) {
      if (name.text.trim().isEmpty) {
        _showError("Please enter your full name");
        return;
      }
      if (phone.text.trim().isEmpty) {
        _showError("Please enter your phone number");
        return;
      }
      if (medicalId.text.trim().isEmpty) {
        _showError("Please enter your medical ID");
        return;
      }
      if (insurer.text.trim().isEmpty) {
        _showError("Please enter your insurer");
        return;
      }
      
      if (globalUserAccounts.containsKey(email.text.trim().toLowerCase())) {
        _showError("An account with this email already exists. Please log in.");
        return;
      }
      
      globalUserAccounts[email.text.trim().toLowerCase()] = {
        'password': password.text,
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'medicalId': medicalId.text.trim(),
        'insurer': insurer.text.trim(),
      };
      
      // FIXED: Track signup date
      userSignupDates[email.text.trim().toLowerCase()] = DateTime.now();
      
      currentUserProfile = globalUserAccounts[email.text.trim().toLowerCase()];
      
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Success"),
          content: const Text("Account created successfully!"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                globalDoseLog.clear();
                globalMedications.clear();
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicationSetupPage()));
              },
              child: const Text("Continue"),
            ),
          ],
        ),
      );
    } else {
      final emailKey = email.text.trim().toLowerCase();
      if (!globalUserAccounts.containsKey(emailKey)) {
        _showError("No account found with this email. Please sign up.");
        return;
      }
      
      if (globalUserAccounts[emailKey]!['password'] != password.text) {
        _showError("Incorrect password. Please try again.");
        return;
      }
      
      currentUserProfile = globalUserAccounts[emailKey];
      
      // Check if user has completed onboarding
      final needsOnboarding = !usersCompletedOnboarding.contains(emailKey);
      
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Success"),
          content: const Text("Login successful!"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                if (needsOnboarding) {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OnboardingDemoPage(userEmail: emailKey)));
                } else {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainHomeShell(isNewUser: false)));
                }
              },
              child: const Text("Continue"),
            ),
          ],
        ),
      );
    }
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
      ),
    );
  }

  void _showForgotPassword() {
    final resetEmail = TextEditingController();
    String? resetEmailError;
    
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text("Reset Password"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Enter your email address and we'll send you a link to reset your password."),
                const SizedBox(height: 16),
                TextField(
                  controller: resetEmail,
                  decoration: InputDecoration(
                    labelText: "Email",
                    hintText: "you@example.com",
                    errorText: resetEmailError,
                    prefixIcon: const Icon(Icons.email),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  if (!_isValidEmail(resetEmail.text.trim())) {
                    setDialogState(() {
                      resetEmailError = "Please enter a valid email address";
                    });
                    return;
                  }
                  
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Email Sent"),
                      content: Text(
                        "If an account exists for ${resetEmail.text.trim()}, you will receive a password reset link shortly. Please check your email.",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("OK"),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text("Send Reset Link"),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Background(),
          const WaveHeader(),
          Center(
            child: SingleChildScrollView(
              child: Container(
                width: 360,
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(top: 40),
                decoration: glowBox(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Welcome!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    if (!isLogin) TextField(controller: name, decoration: const InputDecoration(labelText: "Full Name", hintText: "Jane Doe")),
                    if (!isLogin) TextField(controller: phone, decoration: const InputDecoration(labelText: "Phone Number", hintText: "(555) 123-4567")),
                    if (!isLogin) TextField(controller: medicalId, decoration: const InputDecoration(labelText: "Medical ID", hintText: "ABC123456")),
                    if (!isLogin) TextField(controller: insurer, decoration: const InputDecoration(labelText: "Insurer", hintText: "Blue Cross Blue Shield")),
                    TextField(controller: email, decoration: InputDecoration(labelText: "Email", hintText: "you@example.com", errorText: emailError)),
                    TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: "Password")),
                    const SizedBox(height: 8),
                    if (isLogin)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _showForgotPassword,
                          child: const Text("Forgot Password?", style: TextStyle(fontSize: 13)),
                        ),
                      ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: submit, 
                      style: primaryButtonStyle(), 
                      child: Text(
                        isLogin ? "Login" : "Create Account", 
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => isLogin = !isLogin), 
                      child: Text(
                        isLogin ? "Don't have an account? Sign up" : "Already have an account? Login",
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// Blue Wave Header Widget
class WaveHeader extends StatefulWidget {
  const WaveHeader({super.key});

  @override
  State<WaveHeader> createState() => _WaveHeaderState();
}

class _WaveHeaderState extends State<WaveHeader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SizedBox(
        height: 180,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: WavePainter(_controller.value),
              size: const Size(double.infinity, 180),
            );
          },
        ),
      ),
    );
  }
}

// Wave Painter for the animated wave effect
class WavePainter extends CustomPainter {
  final double animationValue;

  WavePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.blueAccent.withOpacity(0.3),
          Colors.cyanAccent.withOpacity(0.1),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();
    
    path.moveTo(0, 0);
    path.lineTo(0, size.height * 0.5);
    
    final waveHeight = 15.0;
    final waveLength = size.width / 2;
    
    for (double i = 0; i <= size.width; i++) {
      final x = i;
      final y = size.height * 0.5 + 
                math.sin((i / waveLength * 2 * math.pi) + (animationValue * 2 * math.pi)) * waveHeight +
                math.sin((i / (waveLength * 1.5) * 2 * math.pi) - (animationValue * 1.5 * math.pi)) * (waveHeight * 0.5);
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

// Onboarding Demo Page
class OnboardingDemoPage extends StatefulWidget {
  final String userEmail;
  const OnboardingDemoPage({super.key, required this.userEmail});

  @override
  State<OnboardingDemoPage> createState() => _OnboardingDemoPageState();
}

class _OnboardingDemoPageState extends State<OnboardingDemoPage> {
  int currentStep = 0;
  
  final List<Map<String, dynamic>> steps = [
    {
      'icon': Icons.videocam,
      'title': 'Welcome to Video Verification',
      'description': 'ARYS Rx helps you stay on track by recording your medication doses. Let\'s walk through how to take a perfect video.',
    },
    {
      'icon': Icons.lightbulb_outline,
      'title': 'Good Lighting is Key',
      'description': 'Find a well-lit area. Natural light works best, but any bright room will do. Avoid backlighting or shadows on your face.',
    },
    {
      'icon': Icons.medication,
      'title': 'Show Your Medication',
      'description': 'Before taking your dose, hold up your medication to the camera. Make sure the label is clearly visible for a few seconds.',
    },
    {
      'icon': Icons.face,
      'title': 'Position Yourself',
      'description': 'Position your phone so your face is clearly visible. Hold the camera at eye level, about arm\'s length away.',
    },
    {
      'icon': Icons.record_voice_over,
      'title': 'Take Your Dose on Camera',
      'description': 'While recording, take your medication as normal. Make sure the camera captures you placing the medication in your mouth and swallowing.',
    },
    {
      'icon': Icons.check_circle_outline,
      'title': 'Review Before Submitting',
      'description': 'After recording, you can review your video. If it\'s clear and shows you taking your medication, submit it. Otherwise, retake it.',
    },
    {
      'icon': Icons.schedule,
      'title': 'Recording Window',
      'description': 'You can record your dose starting 1 hour before your scheduled time. You have 2 attempts per dose in case you need to retake the video.',
    },
    {
      'icon': Icons.celebration,
      'title': 'You\'re All Set!',
      'description': 'You\'re ready to start! Remember: clear lighting, show medication, record yourself taking it. Let\'s get started!',
    },
  ];

  void _nextStep() {
    if (currentStep < steps.length - 1) {
      setState(() {
        currentStep++;
      });
    } else {
      usersCompletedOnboarding.add(widget.userEmail);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainHomeShell(isNewUser: true)),
      );
    }
  }

  void _previousStep() {
    if (currentStep > 0) {
      setState(() {
        currentStep--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = steps[currentStep];
    
    return Scaffold(
      body: Stack(
        children: [
          const Background(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Container(
                  width: 380,
                  padding: const EdgeInsets.all(24),
                  decoration: glowBox(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(steps.length, (index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: index == currentStep ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: index == currentStep 
                                  ? Colors.blueAccent 
                                  : (index < currentStep ? Colors.blue.shade300 : Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          step['icon'] as IconData,
                          size: 64,
                          color: Colors.blueAccent,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        step['title'] as String,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        step['description'] as String,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          if (currentStep > 0)
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _previousStep,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  side: const BorderSide(color: Colors.blueAccent),
                                ),
                                child: const Text("Back"),
                              ),
                            ),
                          if (currentStep > 0) const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _nextStep,
                              style: primaryButtonStyle(),
                              child: Text(
                                currentStep < steps.length - 1 ? "Next" : "Get Started",
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Step ${currentStep + 1} of ${steps.length}",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Medication Setup Page
// UPDATED MedicationSetupPage with validation and grayed-out button
// Replace your MedicationSetupPage class with this version

class MedicationSetupPage extends StatefulWidget {
  final bool isAddingNew;
  final Map<String, dynamic>? existingMedication;
  final int? medicationIndex;
  
  const MedicationSetupPage({super.key, this.isAddingNew = false, this.existingMedication, this.medicationIndex});

  @override
  State<MedicationSetupPage> createState() => _MedicationSetupPageState();
}

class _MedicationSetupPageState extends State<MedicationSetupPage> {
  bool hipaa = false, hitech = false, privacy = false;
  final medicationName = TextEditingController();
  final dosage = TextEditingController();
  final form = TextEditingController();
  final dosesPerDay = TextEditingController();
  final everyDays = TextEditingController();
  final startDate = TextEditingController();
  List<TextEditingController> timeControllers = [TextEditingController()];

  @override
  void initState() {
    super.initState();
    if (widget.existingMedication != null) {
      medicationName.text = widget.existingMedication!['name'];
      dosage.text = widget.existingMedication!['dosage'];
      form.text = widget.existingMedication!['form'];
      dosesPerDay.text = widget.existingMedication!['dosesPerDay'];
      everyDays.text = widget.existingMedication!['everyDays'];
      startDate.text = widget.existingMedication!['startDate'];
      
      final times = widget.existingMedication!['times'] as List<String>;
      timeControllers = times.map((t) => TextEditingController(text: t)).toList();
    }
    
    // Add listeners to update button state
    medicationName.addListener(() => setState(() {}));
    dosage.addListener(() => setState(() {}));
    form.addListener(() => setState(() {}));
    dosesPerDay.addListener(() => setState(() {}));
    everyDays.addListener(() => setState(() {}));
    startDate.addListener(() => setState(() {}));
    for (var controller in timeControllers) {
      controller.addListener(() => setState(() {}));
    }
  }

  void _showError(String message) {
    showDialog(context: context, builder: (_) => AlertDialog(title: const Text("Error"), content: Text(message), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))]));
  }

  void _updateDoseFields() {
    final numDoses = int.tryParse(dosesPerDay.text) ?? 1;
    setState(() {
      if (numDoses > timeControllers.length) {
        for (int i = timeControllers.length; i < numDoses; i++) {
          final newController = TextEditingController();
          newController.addListener(() => setState(() {}));
          timeControllers.add(newController);
        }
      } else if (numDoses < timeControllers.length) {
        timeControllers = timeControllers.sublist(0, numDoses);
      }
    });
  }

  // FIXED: Check if all required fields are filled AND checkboxes are checked
  bool _canCompleteSetup() {
    // Check all required text fields
    if (medicationName.text.trim().isEmpty) return false;
    if (dosage.text.trim().isEmpty) return false;
    if (form.text.trim().isEmpty) return false;
    if (dosesPerDay.text.trim().isEmpty) return false;
    if (everyDays.text.trim().isEmpty) return false;
    if (startDate.text.trim().isEmpty) return false;
    
    // Check all dose times are filled
    for (var controller in timeControllers) {
      if (controller.text.trim().isEmpty) return false;
    }
    
    // FIXED: For new users (not adding/editing), require checkboxes
    if (!widget.isAddingNew && widget.existingMedication == null) {
      if (!hipaa || !hitech || !privacy) return false;
    }
    
    return true;
  }

  void _completeSetup() {
    if (medicationName.text.trim().isEmpty) return _showError("Please enter medication name");
    if (dosage.text.trim().isEmpty) return _showError("Please enter dosage");
    if (form.text.trim().isEmpty) return _showError("Please enter medication form");
    if (dosesPerDay.text.trim().isEmpty) return _showError("Please enter doses per day");
    if (everyDays.text.trim().isEmpty) return _showError("Please enter frequency");
    if (startDate.text.trim().isEmpty) return _showError("Please enter start date");
    
    for (var controller in timeControllers) {
      if (controller.text.trim().isEmpty) {
        return _showError("Please enter all dose times");
      }
    }
    
    if (!widget.isAddingNew && widget.existingMedication == null && (!hipaa || !hitech || !privacy)) {
      return _showError("Please accept all required agreements");
    }

    final medication = {
      'name': medicationName.text.trim(),
      'dosage': dosage.text.trim(),
      'form': form.text.trim(),
      'dosesPerDay': dosesPerDay.text.trim(),
      'everyDays': everyDays.text.trim(),
      'times': timeControllers.map((c) => c.text.trim()).toList(),
      'startDate': startDate.text.trim(),
    };

    if (widget.existingMedication != null && widget.medicationIndex != null) {
      globalMedications[widget.medicationIndex!] = medication;
    } else {
      globalMedications.add(medication);
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Success"),
        content: Text(widget.existingMedication != null 
            ? "Medication updated successfully!" 
            : (widget.isAddingNew ? "Medication added successfully!" : "Your medication setup is complete!")),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (widget.isAddingNew || widget.existingMedication != null) {
                Navigator.pop(context);
              } else {
                final userEmail = globalUserAccounts.keys.firstWhere(
                  (key) => globalUserAccounts[key] == currentUserProfile,
                  orElse: () => '',
                );
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => OnboardingDemoPage(userEmail: userEmail)),
                );
              }
            },
            child: const Text("Continue"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canComplete = _canCompleteSetup();
    
    return Scaffold(
      appBar: (widget.isAddingNew || widget.existingMedication != null) 
          ? AppBar(
              title: Text(widget.existingMedication != null ? "Edit Medication" : "Add Medication"), 
              backgroundColor: Colors.blueAccent, 
              foregroundColor: Colors.white,
            ) 
          : null,
      body: Stack(
        children: [
          const Background(),
          Center(
            child: SingleChildScrollView(
              child: Container(
                width: 380,
                padding: const EdgeInsets.all(20),
                decoration: glowBox(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.existingMedication != null 
                          ? "Edit Medication" 
                          : (widget.isAddingNew ? "Add New Medication" : "Set Up Your Medication"), 
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(controller: medicationName, decoration: const InputDecoration(labelText: "Medication Name *", hintText: "Rifampin")),
                    TextField(controller: dosage, decoration: const InputDecoration(labelText: "Dosage *", hintText: "600mg")),
                    TextField(controller: form, decoration: const InputDecoration(labelText: "Form *", hintText: "Pill / Tablet")),
                    const SizedBox(height: 12),
                    TextField(
                      controller: dosesPerDay, 
                      decoration: const InputDecoration(labelText: "How many doses per day? *", hintText: "1"),
                      onChanged: (_) => _updateDoseFields(),
                    ),
                    TextField(controller: everyDays, decoration: const InputDecoration(labelText: "Every how many days? *", hintText: "1")),
                    const SizedBox(height: 12),
                    ...List.generate(timeControllers.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TextField(
                          controller: timeControllers[index],
                          decoration: InputDecoration(
                            labelText: timeControllers.length > 1 ? "Dose ${index + 1} Time *" : "Dose Time *",
                            hintText: "08:00 AM",
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    TextField(controller: startDate, decoration: const InputDecoration(labelText: "Start Date *", hintText: "01/10/2026")),
                    const TextField(decoration: InputDecoration(labelText: "End Date (Optional)", hintText: "mm/dd/yyyy")),
                    const TextField(maxLength: 500, decoration: InputDecoration(labelText: "Special Instructions (Optional)", hintText: "Take on an empty stomach, 1 hour before meals")),
                    if (!widget.isAddingNew && widget.existingMedication == null) ...[
                      const SizedBox(height: 20),
                      const Text("Required Agreements", style: TextStyle(fontWeight: FontWeight.bold)),
                      CheckboxListTile(
                        value: hipaa, 
                        onChanged: (v) => setState(() => hipaa = v!), 
                        title: const Text("HIPAA Compliance Agreement"), 
                        subtitle: const Text("I understand my health information is protected under HIPAA."),
                      ),
                      CheckboxListTile(
                        value: hitech, 
                        onChanged: (v) => setState(() => hitech = v!), 
                        title: const Text("HITECH Act Agreement"), 
                        subtitle: const Text("Electronic health records are protected under HITECH."),
                      ),
                      CheckboxListTile(
                        value: privacy, 
                        onChanged: (v) => setState(() => privacy = v!), 
                        title: const Text("Privacy Policy & Terms of Service"), 
                        subtitle: const Text("I agree to the privacy policy and terms of service."),
                      ),
                    ],
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: canComplete ? _completeSetup : null, 
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        backgroundColor: canComplete ? Colors.blueAccent : Colors.grey,
                        disabledBackgroundColor: Colors.grey.shade300,
                      ), 
                      child: Text(
                        widget.existingMedication != null 
                            ? "Update Medication" 
                            : (widget.isAddingNew ? "Add Medication" : "Complete Setup"), 
                        style: TextStyle(color: canComplete ? Colors.white : Colors.grey.shade600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// Shared UI Components
BoxDecoration glowBox() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(22),
    boxShadow: [
      BoxShadow(color: Colors.cyanAccent.withOpacity(0.45), blurRadius: 40, spreadRadius: 4),
      BoxShadow(color: Colors.blueAccent.withOpacity(0.25), blurRadius: 20, spreadRadius: 1),
    ],
  );
}

ButtonStyle primaryButtonStyle() {
  return ElevatedButton.styleFrom(
    minimumSize: const Size(double.infinity, 48),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    backgroundColor: Colors.blueAccent,
  );
}

class Background extends StatelessWidget {
  const Background({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)], 
          begin: Alignment.topLeft, 
          end: Alignment.bottomRight,
        ),
      ),
      child: const Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: 80),
          child: Text(
            "ARYS Rx", 
            style: TextStyle(
              fontSize: 42, 
              fontWeight: FontWeight.bold, 
              color: Colors.white, 
              letterSpacing: 1.5,
              shadows: [
                Shadow(
                  blurRadius: 10,
                  color: Colors.black26,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Main Home Shell - Navigation
// Add this to MainHomeShell - Updated version with wave

class MainHomeShell extends StatefulWidget {
  final bool isNewUser;
  const MainHomeShell({super.key, this.isNewUser = false});

  @override
  State<MainHomeShell> createState() => _MainHomeShellState();
}

class _MainHomeShellState extends State<MainHomeShell> {
  int index = 0;
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [HomePage(isNewUser: widget.isNewUser, key: UniqueKey()), const HistoryPage(), const UploadQueuePage(), const SettingsPage()];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Background(),
          // Add wave to home page only
          if (index == 0) const HomeWaveHeader(),
          SafeArea(child: pages[index]),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() {
          index = i;
          pages[0] = HomePage(isNewUser: widget.isNewUser, key: UniqueKey());
        }),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "History"),
          BottomNavigationBarItem(icon: Icon(Icons.upload), label: "Uploads"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }
}

// Home Wave Header Widget (smaller and more subtle than login wave)
class HomeWaveHeader extends StatefulWidget {
  const HomeWaveHeader({super.key});

  @override
  State<HomeWaveHeader> createState() => _HomeWaveHeaderState();
}

class _HomeWaveHeaderState extends State<HomeWaveHeader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SizedBox(
        height: 120, // Smaller than login wave
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: HomeWavePainter(_controller.value),
              size: const Size(double.infinity, 120),
            );
          },
        ),
      ),
    );
  }
}

// Home Wave Painter (more subtle than login wave)
class HomeWavePainter extends CustomPainter {
  final double animationValue;

  HomeWavePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.blueAccent.withOpacity(0.15), // More subtle
          Colors.cyanAccent.withOpacity(0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();
    
    path.moveTo(0, 0);
    path.lineTo(0, size.height * 0.4);
    
    final waveHeight = 10.0; // Smaller waves
    final waveLength = size.width / 2;
    
    for (double i = 0; i <= size.width; i++) {
      final x = i;
      final y = size.height * 0.4 + 
                math.sin((i / waveLength * 2 * math.pi) + (animationValue * 2 * math.pi)) * waveHeight +
                math.sin((i / (waveLength * 1.3) * 2 * math.pi) - (animationValue * 1.3 * math.pi)) * (waveHeight * 0.6);
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(HomeWavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

class HomePage extends StatefulWidget {
  final bool isNewUser;
  const HomePage({super.key, this.isNewUser = false});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String userName = currentUserProfile?['name']?.split(' ')[0] ?? "User";

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 0 && hour < 12) {
      return "Good morning, $userName";
    } else if (hour >= 12 && hour < 17) {
      return "Good afternoon, $userName";
    } else {
      return "Good evening, $userName";
    }
  }

  DateTime? _parseTimeToDateTime(String timeStr, DateTime date) {
    final parts = timeStr.trim().split(' ');
    if (parts.isEmpty) return null;
    
    final timeParts = parts[0].split(':');
    if (timeParts.length != 2) return null;
    
    int hour = int.tryParse(timeParts[0]) ?? 0;
    final minute = int.tryParse(timeParts[1]) ?? 0;
    
    if (parts.length > 1) {
      final period = parts[1].toUpperCase();
      if (period == 'PM' && hour != 12) {
        hour += 12;
      } else if (period == 'AM' && hour == 12) {
        hour = 0;
      }
    }
    
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  bool _isMedicationDueToday(Map<String, dynamic> medication) {
    final everyDaysStr = medication['everyDays'] ?? '1';
    final everyDays = int.tryParse(everyDaysStr) ?? 1;
    
    if (everyDays <= 1) return true;
    
    final startDateStr = medication['startDate'] ?? '';
    if (startDateStr.isEmpty) return true;
    
    try {
      final dateParts = startDateStr.split('/');
      if (dateParts.length != 3) return true;
      
      final month = int.tryParse(dateParts[0]) ?? 1;
      final day = int.tryParse(dateParts[1]) ?? 1;
      final year = int.tryParse(dateParts[2]) ?? DateTime.now().year;
      
      final startDate = DateTime(year, month, day);
      final today = DateTime.now();
      final todayMidnight = DateTime(today.year, today.month, today.day);
      
      final daysSinceStart = todayMidnight.difference(startDate).inDays;
      
      return daysSinceStart >= 0 && daysSinceStart % everyDays == 0;
    } catch (e) {
      return true;
    }
  }

  Map<String, dynamic>? _getNextDoseForMedication(Map<String, dynamic> medication) {
    if (!_isMedicationDueToday(medication)) {
      return null;
    }
    
    final now = DateTime.now();
    final times = medication['times'] as List<String>;
    final today = DateTime.now();
    final dateKey = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
    final dayDoses = globalDoseLog[dateKey] ?? {};
    
    for (int i = 0; i < times.length; i++) {
      final timeStr = times[i];
      
      final doseTime = _parseTimeToDateTime(timeStr, now);
      if (doseTime == null) continue;
      
      final baseDoseKey = "${medication['name']}_dose${i + 1}";
      bool doseCompleted = false;
      
      for (var key in dayDoses.keys) {
        if (key.startsWith(baseDoseKey) && dayDoses[key]!.startsWith('completed:')) {
          doseCompleted = true;
          break;
        }
      }
      
      final recordingWindowStart = doseTime.subtract(const Duration(hours: 1));
      
      if (!doseCompleted && now.isBefore(doseTime) && now.isAfter(recordingWindowStart.subtract(const Duration(hours: 24)))) {
        return {
          'medication': medication,
          'doseIndex': i,
          'time': doseTime,
        };
      }
    }
    
    return null;
  }

  String _getNextDoseTime(Map<String, dynamic>? nextDose) {
    if (nextDose == null) return "All done for today";
    
    final now = DateTime.now();
    final doseTime = nextDose['time'] as DateTime;
    final diff = doseTime.difference(now);
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    return "${hours}h ${minutes}m";
  }

  String _getTimeUntilRecordingAvailable(Map<String, dynamic>? nextDose) {
    if (nextDose == null) return "";
    
    final now = DateTime.now();
    final doseTime = nextDose['time'] as DateTime;
    final recordingWindowOpens = doseTime.subtract(const Duration(hours: 1));
    
    if (now.isAfter(recordingWindowOpens)) {
      return "";
    }
    
    final diff = recordingWindowOpens.difference(now);
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    return "${hours}h ${minutes}m";
  }

  bool _canRecordDose(Map<String, dynamic>? nextDose) {
    if (nextDose == null) return false;
    
    final now = DateTime.now();
    final doseTime = nextDose['time'] as DateTime;
    final oneHourBefore = doseTime.subtract(const Duration(hours: 1));
    
    // FIXED: Can record from 1 hour before until dose time (and a bit after for grace period)
    final graceWindow = doseTime.add(const Duration(minutes: 15));
    return now.isAfter(oneHourBefore) && now.isBefore(graceWindow);
  }

  int _getAttemptsRemaining(Map<String, dynamic>? nextDose) {
    if (nextDose == null) return 0;
    
    final today = DateTime.now();
    final dateKey = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
    final dayDoses = globalDoseLog[dateKey] ?? {};
    
    final medicationName = nextDose['medication']['name'];
    final doseIndex = nextDose['doseIndex'];
    final baseDoseKey = "${medicationName}_dose${doseIndex + 1}";
    
    int attempts = 0;
    for (var key in dayDoses.keys) {
      if (key.startsWith(baseDoseKey) && !dayDoses[key]!.startsWith('completed:')) {
        attempts++;
      }
    }
    
    return 2 - attempts;
  }

  int _getDosesCompletedToday() {
    final today = DateTime.now();
    final dateKey = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
    final dayDoses = globalDoseLog[dateKey] ?? {};
    
    Set<String> completedDoses = {};
    for (var entry in dayDoses.entries) {
      if (entry.value.startsWith('completed:')) {
        final baseKey = entry.key.replaceAll(RegExp(r'_attempt\d+$'), '');
        completedDoses.add(baseKey);
      }
    }
    
    return completedDoses.length;
  }

  int _getTotalDosesForToday() {
    final now = DateTime.now();
    int totalExpectedToday = 0;
    
    for (var medication in globalMedications) {
      if (!_isMedicationDueToday(medication)) {
        continue;
      }
      
      final times = medication['times'] as List<String>;
      
      for (int i = 0; i < times.length; i++) {
        final doseTime = _parseTimeToDateTime(times[i], now);
        if (doseTime != null) {
          totalExpectedToday++;
        }
      }
    }
    
    return totalExpectedToday;
  }

  bool _areAllDosesCompleteForToday() {
    final now = DateTime.now();
    final today = DateTime.now();
    final dateKey = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
    final dayDoses = globalDoseLog[dateKey] ?? {};
    
    Set<String> completedDoses = {};
    for (var entry in dayDoses.entries) {
      if (entry.value.startsWith('completed:')) {
        final baseKey = entry.key.replaceAll(RegExp(r'_attempt\d+$'), '');
        completedDoses.add(baseKey);
      }
    }
    
    // FIXED: If no doses completed, return false
    if (completedDoses.isEmpty) return false;
    
    for (var medication in globalMedications) {
      if (!_isMedicationDueToday(medication)) {
        continue;
      }
      
      final times = medication['times'] as List<String>;
      
      for (int i = 0; i < times.length; i++) {
        final doseTime = _parseTimeToDateTime(times[i], now);
        if (doseTime == null) continue;
        
        if (doseTime.isBefore(now)) {
          final baseDoseKey = "${medication['name']}_dose${i + 1}";
          if (!completedDoses.contains(baseDoseKey)) {
            return false;
          }
        }
      }
    }
    
    return true;
  }

  void recordDose(Map<String, dynamic> medication, int doseIndex) {
    final today = DateTime.now();
    final dateKey = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
    final timeStr = "${today.hour.toString().padLeft(2, '0')}:${today.minute.toString().padLeft(2, '0')}";
    
    if (!globalDoseLog.containsKey(dateKey)) {
      globalDoseLog[dateKey] = {};
    }
    
    final medicationName = medication['name'];
    final baseDoseKey = "${medicationName}_dose${doseIndex + 1}";
    
    int attemptNumber = 1;
    for (var key in globalDoseLog[dateKey]!.keys) {
      if (key.startsWith(baseDoseKey)) {
        attemptNumber++;
      }
    }
    
    final doseKey = attemptNumber > 1 
        ? "${baseDoseKey}_attempt$attemptNumber" 
        : baseDoseKey;
    
    globalDoseLog[dateKey]![doseKey] = "submitted:$timeStr";
    
    _showVideoSubmissionDialog(medication, doseIndex, doseKey, dateKey, attemptNumber);
  }

  void _showVideoSubmissionDialog(Map<String, dynamic> medication, int doseIndex, String doseKey, String dateKey, int attemptNumber) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Video Submitted"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Your dose video has been submitted successfully!"),
            const SizedBox(height: 16),
            if (attemptNumber == 1)
              const Text(
                "Would you like to submit another video for this dose, or is this one sufficient?",
                style: TextStyle(fontWeight: FontWeight.w500),
              )
            else
              const Text(
                "This is your second attempt. You can choose which video to keep.",
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
          ],
        ),
        actions: [
          if (attemptNumber == 1 && _getAttemptsRemaining({'medication': medication, 'doseIndex': doseIndex}) > 0)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {});
              },
              child: const Text("Submit Another Video"),
            ),
          TextButton(
            onPressed: () {
              globalDoseLog[dateKey]![doseKey] = globalDoseLog[dateKey]![doseKey]!.replaceFirst('submitted:', 'completed:');
              
              if (attemptNumber > 1) {
                final previousKey = attemptNumber == 2 
                    ? doseKey.replaceAll('_attempt2', '')
                    : "${doseKey.replaceAll(RegExp(r'_attempt\d+$'), '')}_attempt${attemptNumber - 1}";
                globalDoseLog[dateKey]!.remove(previousKey);
              }
              
              Navigator.pop(context);
              _showConfettiDialog();
            },
            child: const Text("This Video is Good"),
          ),
        ],
      ),
    );
  }

  void _showConfettiDialog() {
    showDialog(
      context: context,
      builder: (_) => ConfettiDialog(
        onComplete: () {
          Navigator.pop(context);
          setState(() {});
        },
      ),
    );
  }

  void _showReportErrorDialog() {
    final messageController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Report Recording Issue"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Describe the issue you're experiencing:"),
            const SizedBox(height: 12),
            TextField(
              controller: messageController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: "e.g., I accidentally recorded the wrong dose, need to submit another video...",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Issue reported. Support will contact you within 24 hours.")),
              );
            },
            child: const Text("Submit"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dosesCompleted = _getDosesCompletedToday();
    final totalDoses = _getTotalDosesForToday();
    final allDosesComplete = _areAllDosesCompleteForToday();
    
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: 380,
              padding: const EdgeInsets.all(20),
              decoration: glowBox(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                  ),
                  const SizedBox(height: 8),
                  const Text("Patient ID: ARYS-23941", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 16),
                  if (allDosesComplete)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.green.shade100, Colors.green.shade50],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.celebration, color: Colors.green, size: 32),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "All doses completed today!",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                                ),
                                Text(
                                  "$dosesCompleted of $totalDoses doses completed",
                                  style: const TextStyle(color: Colors.green),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (totalDoses > 0)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade100, Colors.blue.shade50],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blueAccent),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.medication, color: Colors.blueAccent, size: 32),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${totalDoses - dosesCompleted} dose${totalDoses - dosesCompleted == 1 ? '' : 's'} remaining today",
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                                ),
                                Text(
                                  "$dosesCompleted of $totalDoses completed",
                                  style: const TextStyle(color: Colors.blueAccent),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.grey.shade100, Colors.grey.shade50],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.event_busy, color: Colors.grey, size: 32),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "No doses scheduled for today",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...globalMedications.map((medication) {
              if (!_isMedicationDueToday(medication)) {
                return const SizedBox.shrink();
              }
              
              final nextDose = _getNextDoseForMedication(medication);
              final timeRemaining = _getNextDoseTime(nextDose);
              final canRecord = _canRecordDose(nextDose);
              final attemptsRemaining = _getAttemptsRemaining(nextDose);
              final timeUntilAvailable = _getTimeUntilRecordingAvailable(nextDose);
              
              return Container(
                width: 380,
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.white, Colors.blue.shade50],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blueAccent.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: Colors.blueAccent.withOpacity(0.2), width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blueAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.medication, color: Colors.blueAccent, size: 32),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                medication['name'],
                                style: const TextStyle(
                                  fontSize: 20, 
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueAccent,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${medication['dosage']} • ${medication['form']}",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (nextDose != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blueAccent.withOpacity(0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Next Dose",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "$timeRemaining remaining",
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.info_outline, size: 16, color: Colors.orange),
                                const SizedBox(width: 6),
                                Text(
                                  "$attemptsRemaining attempt${attemptsRemaining == 1 ? '' : 's'} remaining",
                                  style: const TextStyle(fontSize: 14, color: Colors.orange, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: canRecord && attemptsRemaining > 0 
                            ? () => recordDose(medication, nextDose['doseIndex']) 
                            : null,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          backgroundColor: canRecord && attemptsRemaining > 0 ? Colors.blueAccent : Colors.grey,
                          disabledBackgroundColor: Colors.grey.shade300,
                        ),
                        child: Text(
                          attemptsRemaining == 0 
                              ? "No Attempts Remaining" 
                              : (canRecord ? "Record Dose Now" : "Available in $timeUntilAvailable"),
                          style: TextStyle(
                            color: canRecord && attemptsRemaining > 0 ? Colors.white : Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (!canRecord && attemptsRemaining > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            "Recording available 1 hour before dose time",
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.check_circle, color: Colors.green, size: 24),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "All doses completed for today!",
                                style: TextStyle(color: Colors.green, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
            if (globalMedications.isNotEmpty) ...[
              Container(
                width: 380,
                padding: const EdgeInsets.all(16),
                decoration: glowBox(),
                child: Column(
                  children: [
                    TextButton.icon(
                      onPressed: _showReportErrorDialog,
                      icon: const Icon(Icons.report_problem, size: 18),
                      label: const Text("Report an issue with recording"),
                      style: TextButton.styleFrom(foregroundColor: Colors.orange),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Container(
              width: 380,
              padding: const EdgeInsets.all(20),
              decoration: glowBox(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Overall Progress", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: calculateProgress(),
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(height: 6),
                  Text("${calculateTotalDoses()} of ${calculateExpectedDoses()} doses recorded"),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  int calculateTotalDoses() {
    int total = 0;
    for (var dayDoses in globalDoseLog.values) {
      Set<String> completedDoses = {};
      for (var entry in dayDoses.entries) {
        if (entry.value.startsWith('completed:')) {
          final baseKey = entry.key.replaceAll(RegExp(r'_attempt\d+$'), '');
          completedDoses.add(baseKey);
        }
      }
      total += completedDoses.length;
    }
    return total;
  }

  int calculateExpectedDoses() {
    if (globalMedications.isEmpty) return 30;
    int dosesPerDay = 0;
    for (var medication in globalMedications) {
      dosesPerDay += int.tryParse(medication['dosesPerDay']) ?? 1;
    }
    return 30 * dosesPerDay;
  }

  double calculateProgress() {
    final expected = calculateExpectedDoses();
    if (expected == 0) return 0;
    return calculateTotalDoses() / expected;
  }
}


// Confetti Dialog
class ConfettiDialog extends StatefulWidget {
  final VoidCallback onComplete;
  
  const ConfettiDialog({super.key, required this.onComplete});

  @override
  State<ConfettiDialog> createState() => _ConfettiDialogState();
}

class _ConfettiDialogState extends State<ConfettiDialog> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<ConfettiParticle> particles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    final random = math.Random();
    for (int i = 0; i < 50; i++) {
      particles.add(ConfettiParticle(
        x: random.nextDouble() * 300,
        y: -20 - random.nextDouble() * 50,
        color: [Colors.red, Colors.blue, Colors.green, Colors.yellow, Colors.purple, Colors.orange][random.nextInt(6)],
        size: 6 + random.nextDouble() * 6,
        velocityX: (random.nextDouble() - 0.5) * 4,
        velocityY: random.nextDouble() * 3 + 2,
        rotation: random.nextDouble() * 2 * math.pi,
      ));
    }
    
    _controller.forward();
    
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return SizedBox(
            width: 300,
            height: 300,
            child: Stack(
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.check_circle, color: Colors.green, size: 64),
                        SizedBox(height: 16),
                        Text(
                          "Dose Recorded!",
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8),
                        Text("Great job staying on track!"),
                      ],
                    ),
                  ),
                ),
                ...particles.map((p) {
                  final progress = _controller.value;
                  final x = p.x + p.velocityX * progress * 100;
                  final y = p.y + p.velocityY * progress * 150;
                  
                  return Positioned(
                    left: x,
                    top: y,
                    child: Transform.rotate(
                      angle: p.rotation + progress * 4 * math.pi,
                      child: Container(
                        width: p.size,
                        height: p.size,
                        decoration: BoxDecoration(
                          color: p.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ConfettiParticle {
  final double x;
  final double y;
  final Color color;
  final double size;
  final double velocityX;
  final double velocityY;
  final double rotation;

  ConfettiParticle({
    required this.x,
    required this.y,
    required this.color,
    required this.size,
    required this.velocityX,
    required this.velocityY,
    required this.rotation,
  });
}

// END OF COPY - Continue with HistoryPage, UploadQueuePage, and SettingsPage from your original code

/// UPDATED HistoryPage - No false "no submission" and pending status explanation
// Replace your HistoryPage class with this version

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? expandedDay;

  Icon iconForStatus(String status) {
    if (status == "approved") {
      return const Icon(Icons.check_circle, color: Colors.green, size: 16);
    } else if (status == "pending") {
      return const Icon(Icons.hourglass_bottom, color: Colors.orange, size: 16);
    } else if (status == "nosubmission") {
      return const Icon(Icons.cancel, color: Colors.red, size: 16);
    }
    return const Icon(Icons.circle_outlined, color: Colors.grey, size: 16);
  }

  bool _isAnyMedicationDueOnDate(DateTime date) {
    for (var medication in globalMedications) {
      if (_isMedicationDueOnDate(medication, date)) {
        return true;
      }
    }
    return false;
  }

  bool _isMedicationDueOnDate(Map<String, dynamic> medication, DateTime date) {
    final everyDaysStr = medication['everyDays'] ?? '1';
    final everyDays = int.tryParse(everyDaysStr) ?? 1;
    
    if (everyDays <= 1) return true;
    
    final startDateStr = medication['startDate'] ?? '';
    if (startDateStr.isEmpty) return true;
    
    try {
      final dateParts = startDateStr.split('/');
      if (dateParts.length != 3) return true;
      
      final month = int.tryParse(dateParts[0]) ?? 1;
      final day = int.tryParse(dateParts[1]) ?? 1;
      final year = int.tryParse(dateParts[2]) ?? DateTime.now().year;
      
      final startDate = DateTime(year, month, day);
      final checkDate = DateTime(date.year, date.month, date.day);
      
      final daysSinceStart = checkDate.difference(startDate).inDays;
      
      return daysSinceStart >= 0 && daysSinceStart % everyDays == 0;
    } catch (e) {
      return true;
    }
  }

  DateTime? _getEarliestStartDate() {
    if (globalMedications.isEmpty) return null;
    
    DateTime? earliest;
    
    for (var medication in globalMedications) {
      final startDateStr = medication['startDate'] ?? '';
      if (startDateStr.isEmpty) continue;
      
      try {
        final dateParts = startDateStr.split('/');
        if (dateParts.length != 3) continue;
        
        final month = int.tryParse(dateParts[0]) ?? 1;
        final day = int.tryParse(dateParts[1]) ?? 1;
        final year = int.tryParse(dateParts[2]) ?? DateTime.now().year;
        
        final startDate = DateTime(year, month, day);
        
        if (earliest == null || startDate.isBefore(earliest)) {
          earliest = startDate;
        }
      } catch (e) {
        continue;
      }
    }
    
    return earliest;
  }

  String _getDayStatus(String dateKey) {
    final parts = dateKey.split('-');
    if (parts.length != 3) return "none";
    
    final year = int.tryParse(parts[0]) ?? DateTime.now().year;
    final month = int.tryParse(parts[1]) ?? DateTime.now().month;
    final day = int.tryParse(parts[2]) ?? DateTime.now().day;
    final date = DateTime(year, month, day);
    
    // FIXED: Don't show anything before medication starts OR before user signed up
    final earliestStart = _getEarliestStartDate();
    
    // Get user's signup date
    final userEmail = globalUserAccounts.keys.firstWhere(
      (key) => globalUserAccounts[key] == currentUserProfile,
      orElse: () => '',
    );
    final signupDate = userSignupDates[userEmail];
    
    // Check against both medication start date AND signup date
    if (earliestStart != null && date.isBefore(earliestStart)) {
      return "none";
    }
    if (signupDate != null) {
      final signupDateOnly = DateTime(signupDate.year, signupDate.month, signupDate.day);
      if (date.isBefore(signupDateOnly)) {
        return "none"; // Before user signed up
      }
    }
    
    // Check if any medication was due on this date
    if (!_isAnyMedicationDueOnDate(date)) {
      return "none"; // No medication scheduled
    }
    
    // Now check completion status
    if (!globalDoseLog.containsKey(dateKey) || globalDoseLog[dateKey]!.isEmpty) {
      // FIXED: Only show "nosubmission" if date has passed
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      if (date.isBefore(today)) {
        return "nosubmission"; // Past date, medication was due, no submission
      }
      return "none"; // Future date or today but not yet submitted
    }
    
    // Calculate expected doses only for medications due on this date
    int expectedDoses = 0;
    for (var medication in globalMedications) {
      if (_isMedicationDueOnDate(medication, date)) {
        expectedDoses += int.tryParse(medication['dosesPerDay']) ?? 1;
      }
    }
    
    if (expectedDoses == 0) return "none";
    
    // Count only completed doses
    Set<String> completedDoses = {};
    for (var entry in globalDoseLog[dateKey]!.entries) {
      if (entry.value.startsWith('completed:')) {
        final baseKey = entry.key.replaceAll(RegExp(r'_attempt\d+$'), '');
        completedDoses.add(baseKey);
      }
    }
    
    final recordedDoses = completedDoses.length;
    
    if (recordedDoses >= expectedDoses) {
      return "approved";
    } else if (recordedDoses > 0) {
      return "pending";
    } else {
      return "nosubmission";
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + delta);
      expandedDay = null;
    });
  }

  Widget _buildCalendar() {
    final firstDay = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final lastDay = DateTime(selectedMonth.year, selectedMonth.month + 1, 0);
    final daysInMonth = lastDay.day;
    final startWeekday = firstDay.weekday % 7;

    final List<Widget> dayWidgets = [];

    for (int i = 0; i < startWeekday; i++) {
      dayWidgets.add(Container());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final currentDate = DateTime(selectedMonth.year, selectedMonth.month, day);
      final dateKey = "${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}";
      final status = _getDayStatus(dateKey);
      
      final isExpanded = expandedDay != null && 
          expandedDay!.year == currentDate.year &&
          expandedDay!.month == currentDate.month &&
          expandedDay!.day == currentDate.day;

      dayWidgets.add(
        GestureDetector(
          onTap: () {
            setState(() {
              if (isExpanded) {
                expandedDay = null;
              } else {
                expandedDay = currentDate;
              }
            });
          },
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              border: Border.all(
                color: isExpanded ? Colors.blueAccent : Colors.grey.shade300,
                width: isExpanded ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
              color: status != "none" ? Colors.blue.shade50 : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isExpanded ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
                if (status != "none") const SizedBox(height: 2),
                if (status != "none") iconForStatus(status),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => _changeMonth(-1),
            ),
            Text(
              "${_monthName(selectedMonth.month)} ${selectedMonth.year}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => _changeMonth(1),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
              .map((d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 300,
          child: GridView.count(
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 7,
            children: dayWidgets,
          ),
        ),
        if (expandedDay != null) _buildExpandedDayInfo(),
      ],
    );
  }

  Widget _buildExpandedDayInfo() {
    final dateKey = "${expandedDay!.year}-${expandedDay!.month.toString().padLeft(2, '0')}-${expandedDay!.day.toString().padLeft(2, '0')}";
    final dayDoses = globalDoseLog[dateKey] ?? {};
    
    final wasMedicationDue = _isAnyMedicationDueOnDate(expandedDay!);
    
    Map<String, Map<String, String>> completedDoses = {};
    for (var entry in dayDoses.entries) {
      if (entry.value.startsWith('completed:')) {
        final baseKey = entry.key.replaceAll(RegExp(r'_attempt\d+$'), '');
        completedDoses[baseKey] = {
          'status': entry.value,
          'displayKey': entry.key,
        };
      }
    }
    
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blueAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${_monthName(expandedDay!.month)} ${expandedDay!.day}, ${expandedDay!.year}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (!wasMedicationDue)
            const Text("No medication scheduled for this day")
          else if (completedDoses.isEmpty)
            const Text("No doses completed for this day")
          else
            ...completedDoses.entries.map((entry) {
              final parts = entry.value['status']!.split(":");
              String timeText = "No time";
              
              String displayKey = entry.key;
              if (entry.key.contains('_')) {
                final keyParts = entry.key.split('_');
                final medName = keyParts[0];
                final doseNum = keyParts.length > 1 ? keyParts[1].toUpperCase() : 'DOSE';
                displayKey = "$medName - $doseNum";
              }
              
              if (parts.length >= 3) {
                timeText = "Completed at ${parts[1]}:${parts[2]}";
              }
              
              final wasRetake = entry.value['displayKey']!.contains('_attempt');
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.medication, size: 16, color: Colors.blueAccent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            displayKey,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.check_circle, size: 16, color: Colors.green),
                        const SizedBox(width: 8),
                        Text("Status: Completed${wasRetake ? ' (retake)' : ''}"),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 16, color: Colors.blueAccent),
                        const SizedBox(width: 8),
                        Text(timeText),
                      ],
                    ),
                    if (entry != completedDoses.entries.last) const Divider(height: 16),
                  ],
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month];
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.15),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.blueAccent, size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalDoses = 0;
    for (var dayDoses in globalDoseLog.values) {
      Set<String> completedDoses = {};
      for (var entry in dayDoses.entries) {
        if (entry.value.startsWith('completed:')) {
          final baseKey = entry.key.replaceAll(RegExp(r'_attempt\d+$'), '');
          completedDoses.add(baseKey);
        }
      }
      totalDoses += completedDoses.length;
    }
    
    return Center(
      child: SingleChildScrollView(
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(20),
          decoration: glowBox(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Dose History",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildCalendar(),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              const Text(
                "Legend",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.check_circle, color: Colors.green, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text("Approved - Dose verified by your insurer"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: const [
                      Icon(Icons.hourglass_bottom, color: Colors.orange, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text("Pending - Video submitted, awaiting insurer review"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: const [
                      Icon(Icons.cancel, color: Colors.red, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text("Missed - No video submitted for this dose"),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const Text(
                "Monthly Statistics",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade100, Colors.cyan.shade100],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCard("Doses Taken", "$totalDoses", Icons.medication),
                        _buildStatCard("Adherence", "${totalDoses == 0 ? 0 : (totalDoses * 100 / 30).round()}%", Icons.trending_up),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildStatCard("Current Streak", "0 days", Icons.local_fire_department),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// Upload Queue Page - FIXED VERSION
class UploadQueuePage extends StatelessWidget {
  const UploadQueuePage({super.key});

  String _getTimeUntil(DateTime doseTime) {
    final now = DateTime.now();
    final diff = doseTime.difference(now);
    if (diff.inHours > 0) {
      return "in ${diff.inHours}h ${diff.inMinutes % 60}m";
    } else {
      return "in ${diff.inMinutes}m";
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todayKey = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
    
    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayKey = "${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}";
    
    final dayDoses = globalDoseLog[todayKey] ?? {};
    final yesterdayDoses = globalDoseLog[yesterdayKey] ?? {};
    
    // Count completed doses
    Set<String> completedToday = {};
    for (var entry in dayDoses.entries) {
      if (entry.value.startsWith('completed:')) {
        final baseKey = entry.key.replaceAll(RegExp(r'_attempt\d+$'), '');
        completedToday.add(baseKey);
      }
    }
    
    int expectedToday = 0;
    for (var medication in globalMedications) {
      expectedToday += int.tryParse(medication['dosesPerDay']) ?? 1;
    }
    
    final now = DateTime.now();
    List<Map<String, dynamic>> upcomingDoses = [];
    
    for (var medication in globalMedications) {
      final times = medication['times'] as List<String>;
      for (int i = 0; i < times.length; i++) {
        final timeStr = times[i];
        final parts = timeStr.split(' ');
        if (parts.length >= 2) {
          final timeParts = parts[0].split(':');
          if (timeParts.length == 2) {
            int hour = int.tryParse(timeParts[0]) ?? 0;
            final minute = int.tryParse(timeParts[1]) ?? 0;
            
            if (parts[1].toUpperCase() == 'PM' && hour != 12) hour += 12;
            if (parts[1].toUpperCase() == 'AM' && hour == 12) hour = 0;
            
            final doseTime = DateTime(now.year, now.month, now.day, hour, minute);
            
            // Check if already completed
            final baseDoseKey = "${medication['name']}_dose${i + 1}";
            bool isCompleted = completedToday.contains(baseDoseKey);
            
            if (doseTime.isAfter(now) && !isCompleted) {
              upcomingDoses.add({
                'medication': medication,
                'time': timeStr,
                'doseTime': doseTime,
              });
            }
          }
        }
      }
    }
    
    upcomingDoses.sort((a, b) => (a['doseTime'] as DateTime).compareTo(b['doseTime'] as DateTime));
    
    return Center(
      child: SingleChildScrollView(
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(20),
          decoration: glowBox(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Upload Queue", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: completedToday.length >= expectedToday ? Colors.green.shade50 : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: completedToday.length >= expectedToday ? Colors.green : Colors.blueAccent,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          completedToday.length >= expectedToday ? Icons.check_circle : Icons.pending,
                          color: completedToday.length >= expectedToday ? Colors.green : Colors.blueAccent,
                        ),
                        const SizedBox(width: 8),
                        const Text("Today's Progress", style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text("${completedToday.length} of $expectedToday doses submitted"),
                    if (completedToday.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...completedToday.map((doseKey) {
                        String displayName = doseKey;
                        if (doseKey.contains('_')) {
                          final parts = doseKey.split('_');
                          displayName = "${parts[0]} - ${parts[1].toUpperCase()}";
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.check, size: 16, color: Colors.green),
                              const SizedBox(width: 4),
                              Text(displayName, style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              
              ListTile(
                leading: Icon(
                  yesterdayDoses.isNotEmpty ? Icons.check_circle : Icons.video_file,
                  color: yesterdayDoses.isNotEmpty ? Colors.green : Colors.grey,
                ),
                title: const Text("Yesterday's Doses"),
                subtitle: Text(yesterdayDoses.isNotEmpty ? "All doses uploaded" : "No doses submitted"),
              ),
              
              if (upcomingDoses.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                const Text("Upcoming Doses Today", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                ...upcomingDoses.map((dose) {
                  return ListTile(
                    leading: const Icon(Icons.schedule, color: Colors.blueAccent),
                    title: Text(dose['medication']['name']),
                    subtitle: Text("${dose['medication']['dosage']} at ${dose['time']}"),
                    trailing: Text(
                      _getTimeUntil(dose['doseTime']),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  );
                }).toList(),
              ],
              
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              const Text("Submission Tips", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(Icons.schedule, color: Colors.blueAccent, size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Record your dose within 1 hour before scheduled time",
                            style: TextStyle(fontSize: 14, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(Icons.lightbulb_outline, color: Colors.blueAccent, size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Ensure good lighting for clear video",
                            style: TextStyle(fontSize: 14, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(Icons.visibility, color: Colors.blueAccent, size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Show medication clearly before taking",
                            style: TextStyle(fontSize: 14, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(Icons.cloud_upload, color: Colors.blueAccent, size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Videos upload automatically when recorded",
                            style: TextStyle(fontSize: 14, height: 1.5),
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
    );
  }
}

// PART 4: Settings and Related Pages (unchanged from original, just copied)

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notificationsEnabled = true;

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Log Out"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const AuthPage()),
                (route) => false,
              );
            },
            child: const Text("Log Out", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(20),
          decoration: glowBox(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Settings", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.person, color: Colors.blueAccent),
                title: const Text("Edit Profile"),
                subtitle: const Text("Update your personal information"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfilePage())),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.medication, color: Colors.blueAccent),
                title: const Text("Medication Schedule"),
                subtitle: const Text("Manage your medications"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicationSchedulePage())),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.alarm, color: Colors.blueAccent),
                title: const Text("Reminder Settings"),
                subtitle: const Text("Customize reminder times"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReminderSettingsPage())),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.notifications, color: Colors.blueAccent),
                title: const Text("Dose Reminders"),
                subtitle: const Text("Enable or disable notifications"),
                trailing: Switch(
                  value: notificationsEnabled,
                  onChanged: (v) => setState(() => notificationsEnabled = v),
                  activeColor: Colors.blueAccent,
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.privacy_tip, color: Colors.blueAccent),
                title: const Text("Privacy Policy"),
                subtitle: const Text("View our privacy practices"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyPage())),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.support_agent, color: Colors.blueAccent),
                title: const Text("Contact Support"),
                subtitle: const Text("Get help from our team"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactSupportPage())),
              ),
              const Divider(),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => _logout(context),
                  child: const Text("Log Out", style: TextStyle(color: Colors.red, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// (Continue with all remaining pages from original code: ReminderSettingsPage, EditProfilePage, 
// MedicationSchedulePage, PrivacyPolicyPage, ContactSupportPage)
// These remain unchanged from the original implementation
class ReminderSettingsPage extends StatefulWidget {
  const ReminderSettingsPage({super.key});

  @override
  State<ReminderSettingsPage> createState() => _ReminderSettingsPageState();
}

class _ReminderSettingsPageState extends State<ReminderSettingsPage> {
  final Map<int, bool> selectedReminders = {
    0: true,
    5: false,
    15: false,
    30: false,
    60: false,
  };

  @override
  void initState() {
    super.initState();
    for (var minute in globalReminderMinutes) {
      if (selectedReminders.containsKey(minute)) {
        selectedReminders[minute] = true;
      }
    }
  }

  void _saveReminders() {
    globalReminderMinutes = selectedReminders.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Success"),
        content: const Text("Reminder settings updated!"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  String _getReminderText(int minutes) {
    if (minutes == 0) return "At dose time";
    if (minutes == 60) return "1 hour before";
    return "$minutes minutes before";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reminder Settings"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          const Background(),
          Center(
            child: SingleChildScrollView(
              child: Container(
                width: 380,
                padding: const EdgeInsets.all(20),
                decoration: glowBox(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Choose Reminder Times",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Select when you'd like to be reminded about upcoming doses. You can choose multiple times.",
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    ...selectedReminders.entries.map((entry) {
                      return CheckboxListTile(
                        value: entry.value,
                        onChanged: (val) {
                          setState(() {
                            selectedReminders[entry.key] = val!;
                          });
                        },
                        title: Text(_getReminderText(entry.key)),
                        activeColor: Colors.blueAccent,
                      );
                    }).toList(),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _saveReminders,
                      style: primaryButtonStyle(),
                      child: const Text(
                        "Save Reminder Settings",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final name = TextEditingController(text: currentUserProfile?['name'] ?? "");
  late final email = TextEditingController(text: "");
  late final phone = TextEditingController(text: currentUserProfile?['phone'] ?? "");
  late final medicalId = TextEditingController(text: currentUserProfile?['medicalId'] ?? "");
  late final insurer = TextEditingController(text: currentUserProfile?['insurer'] ?? "");

  void _saveProfile() {
    if (currentUserProfile != null) {
      currentUserProfile!['name'] = name.text.trim();
      currentUserProfile!['phone'] = phone.text.trim();
      currentUserProfile!['medicalId'] = medicalId.text.trim();
      currentUserProfile!['insurer'] = insurer.text.trim();
    }
    
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Success"),
        content: const Text("Profile updated successfully!"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          const Background(),
          Center(
            child: SingleChildScrollView(
              child: Container(
                width: 380,
                padding: const EdgeInsets.all(20),
                decoration: glowBox(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Personal Information",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: "Full Name",
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: email,
                      enabled: false,
                      decoration: const InputDecoration(
                        labelText: "Email (cannot be changed)",
                        prefixIcon: Icon(Icons.email),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phone,
                      decoration: const InputDecoration(
                        labelText: "Phone Number",
                        prefixIcon: Icon(Icons.phone),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: medicalId,
                      decoration: const InputDecoration(
                        labelText: "Medical ID",
                        prefixIcon: Icon(Icons.badge),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: insurer,
                      decoration: const InputDecoration(
                        labelText: "Insurance Provider",
                        prefixIcon: Icon(Icons.health_and_safety),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saveProfile,
                      style: primaryButtonStyle(),
                      child: const Text(
                        "Save Changes",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MedicationSchedulePage extends StatefulWidget {
  const MedicationSchedulePage({super.key});

  @override
  State<MedicationSchedulePage> createState() => _MedicationSchedulePageState();
}

class _MedicationSchedulePageState extends State<MedicationSchedulePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Medication Schedule"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          const Background(),
          Center(
            child: SingleChildScrollView(
              child: Container(
                width: 380,
                padding: const EdgeInsets.all(20),
                decoration: glowBox(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Current Medications",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    if (globalMedications.isEmpty)
                      const Text("No medications added yet")
                    else
                      ...List.generate(globalMedications.length, (index) {
                        final med = globalMedications[index];
                        final times = med['times'] as List<String>;
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: const Icon(Icons.medication, color: Colors.blueAccent),
                            title: Text(med['name']),
                            subtitle: Text(
                              "${med['dosage']} • ${med['form']} • ${times.join(', ')}",
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blueAccent),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MedicationSetupPage(
                                      existingMedication: med,
                                      medicationIndex: index,
                                    ),
                                  ),
                                ).then((_) => setState(() {}));
                              },
                            ),
                          ),
                        );
                      }),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MedicationSetupPage(isAddingNew: true),
                          ),
                        ).then((_) => setState(() {}));
                      },
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text(
                        "Add New Medication",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: primaryButtonStyle(),
                    ),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 12),
                    const Text(
                      "Dose Reminders",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text("You'll receive notifications:"),
                    const SizedBox(height: 8),
                    ...globalReminderMinutes.map((minutes) {
                      String timeText;
                      if (minutes == 0) {
                        timeText = "At dose time";
                      } else if (minutes == 60) {
                        timeText = "1 hour before dose";
                      } else {
                        timeText = "$minutes minutes before dose";
                      }
                      return ListTile(
                        leading: const Icon(Icons.alarm, color: Colors.blueAccent),
                        title: Text(timeText),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Privacy Policy"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          const Background(),
          Center(
            child: SingleChildScrollView(
              child: Container(
                width: 380,
                padding: const EdgeInsets.all(20),
                decoration: glowBox(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Privacy Policy",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Last Updated: January 11, 2026",
                      style: TextStyle(color: Colors.grey),
                    ),
                    SizedBox(height: 20),
                    Text(
                      "Your Privacy Matters",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "At ARYS Rx, we take your privacy seriously. This policy explains how we collect, use, and protect your health information in compliance with applicable laws and regulations.",
                    ),
                    SizedBox(height: 16),
                    Text(
                      "HIPAA Compliance",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "We are fully compliant with the Health Insurance Portability and Accountability Act (HIPAA) and the HITECH Act. Your protected health information (PHI) is encrypted, securely stored, and will never be shared without your explicit written consent or as required by law.",
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Data Collection",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "We collect:\n"
                      "• Medication adherence data including dose times and frequency\n"
                      "• Video recordings of dose administration for verification\n"
                      "• Personal health information you voluntarily provide\n"
                      "• Device and usage data to improve our service\n"
                      "• Communication records with our support team",
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Data Security",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "All data is encrypted using industry-standard AES-256 encryption in transit (TLS 1.3) and at rest. Videos are stored on HIPAA-compliant servers and are only accessible by you, your designated care team members, and authorized medical professionals. We implement multi-factor authentication, regular security audits, and intrusion detection systems.",
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Data Retention",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "We retain your health data for 7 years as required by federal regulations, or longer if required by state law or active legal proceedings. Video recordings are automatically deleted 90 days after dose approval unless flagged for review or legal hold.",
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Your Rights",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Under HIPAA and applicable privacy laws, you have the right to:\n"
                      "• Access and obtain a copy of your health information\n"
                      "• Request corrections to inaccurate information\n"
                      "• Receive an accounting of disclosures\n"
                      "• Request restrictions on use and disclosure\n"
                      "• Request confidential communications\n"
                      "• File a complaint if you believe your rights have been violated\n"
                      "• Request deletion of your data (subject to legal requirements)",
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Third-Party Sharing",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "We do not sell your personal information. We may share data with:\n"
                      "• Your healthcare providers (with your authorization)\n"
                      "• Insurance companies for treatment verification\n"
                      "• HIPAA-compliant service providers under Business Associate Agreements\n"
                      "• Law enforcement or regulatory agencies when legally required",
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Changes to This Policy",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "We may update this policy to reflect changes in legal requirements or our practices. Material changes will be communicated via email and in-app notifications at least 30 days before taking effect.",
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Contact Us",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Privacy Officer: privacy@arysrx.com\n"
                      "Phone: 1-800-ARYS-RX1\n"
                      "Mail: ARYS Rx Privacy Office, 123 Healthcare Blvd, Suite 100, Medical City, MC 12345\n\n"
                      "To file a HIPAA complaint, contact:\n"
                      "U.S. Department of Health and Human Services\n"
                      "Office for Civil Rights\n"
                      "www.hhs.gov/ocr/privacy",
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ContactSupportPage extends StatefulWidget {
  const ContactSupportPage({super.key});

  @override
  State<ContactSupportPage> createState() => _ContactSupportPageState();
}

class _ContactSupportPageState extends State<ContactSupportPage> {
  final subject = TextEditingController();
  final message = TextEditingController();

  void _sendMessage() {
    if (subject.text.trim().isEmpty || message.text.trim().isEmpty) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Error"),
          content: const Text("Please fill out all fields"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Success"),
        content: const Text(
          "Your message has been sent! Our team will respond within 24 hours.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contact Support"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          const Background(),
          Center(
            child: SingleChildScrollView(
              child: Container(
                width: 380,
                padding: const EdgeInsets.all(20),
                decoration: glowBox(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Get Help",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Our support team is here to help you. We typically respond within 24 hours.",
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: subject,
                      decoration: const InputDecoration(
                        labelText: "Subject",
                        hintText: "What do you need help with?",
                        prefixIcon: Icon(Icons.subject),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: message,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: "Message",
                        hintText: "Describe your issue or question...",
                        prefixIcon: Icon(Icons.message),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _sendMessage,
                      icon: const Icon(Icons.send, color: Colors.white),
                      label: const Text(
                        "Send Message",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: primaryButtonStyle(),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 12),
                    const Text(
                      "Other Ways to Reach Us",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const ListTile(
                      leading: Icon(Icons.email, color: Colors.blueAccent),
                      title: Text("Email"),
                      subtitle: Text("support@arysrx.com"),
                    ),
                    const ListTile(
                      leading: Icon(Icons.phone, color: Colors.blueAccent),
                      title: Text("Phone"),
                      subtitle: Text("1-800-ARYS-RX1"),
                    ),
                    const ListTile(
                      leading: Icon(Icons.access_time, color: Colors.blueAccent),
                      title: Text("Hours"),
                      subtitle: Text("Mon-Fri: 8am-8pm EST\nSat-Sun: 9am-5pm EST"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// END OF PART 4
// This completes the ARYS Rx application!
// To use: Combine all 4 parts into a single main.dart file in order (Part 1, 2, 3, 4)