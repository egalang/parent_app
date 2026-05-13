import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List students = [];
  Map summary = {};
  bool loading = true;

  int? selectedEnrollmentId;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {

    if (mounted) {
      setState(() {
        loading = true;
      });
    }

    try {
      print("🔄 LOADING DASHBOARD...");

      final data = await ApiService.getDashboard();

      print("✅ DASHBOARD DATA: $data");

      if (!mounted) return;

      setState(() {
        students = data["students"] ?? [];
        summary = data["summary"] ?? {};

        selectedEnrollmentId ??= students.isNotEmpty ? students[0]["id"] : null;
      });
    } catch (e) {
      print("❌ DASHBOARD ERROR: $e");

      if (!mounted) return;

      if (e.toString().contains("UNAUTHORIZED")) {
        print("🔐 SESSION EXPIRED → REDIRECT LOGIN");

        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);

        return;
      } else if (e.toString().contains("SERVER_ERROR")) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Server error. Please try again.")),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      print("🛑 STOP LOADING");

      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  String formatTime(String? utc) {
    if (utc == null) return "-";

    try {
      final dt = DateTime.parse("${utc}Z").toLocal();
      return DateFormat.jm().format(dt);
    } catch (_) {
      return utc;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final selectedStudent = students.firstWhere(
      (s) => s["id"] == selectedEnrollmentId, // ✅ FIX
      orElse: () => null,
    );

    return Scaffold(
      appBar: AppBar(title: const Text("My Children")),
      body: RefreshIndicator(
        onRefresh: loadDashboard,
        child: ListView(
          children: [
            _buildStudentTabs(),
            _buildSummary(),
            if (selectedStudent != null) _buildLatestCard(selectedStudent),
          ],
        ),
      ),
    );
  }

  // -----------------------------
  // STUDENT TABS
  // -----------------------------
  Widget _buildStudentTabs() {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: students.length,
        itemBuilder: (context, index) {
          final s = students[index];

          final selected = s["id"] == selectedEnrollmentId;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedEnrollmentId = s["id"]; // ✅ FIX
              });
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? Colors.blue : Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(
                s["name"] ?? "", // ✅ FIX
                style: TextStyle(color: selected ? Colors.white : Colors.black),
              ),
            ),
          );
        },
      ),
    );
  }

  // -----------------------------
  // SUMMARY
  // -----------------------------
  Widget _buildSummary() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _card(
            "In",
            summary["present_today"] ?? 0, // ✅ FIX
            Colors.green,
          ),
          _card(
            "Out",
            summary["absent_today"] ?? 0, // ✅ FIX
            Colors.red,
          ),
          _card(
            "Students",
            summary["total_students"] ?? 0, // ✅ FIX (better than fake "late")
            Colors.blue,
          ),
        ],
      ),
    );
  }

  Widget _card(String label, int count, Color color) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                "$count",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }

  // -----------------------------
  // LATEST ATTENDANCE CARD
  // -----------------------------
  Widget _buildLatestCard(Map s) {
    final latest = s["latest_attendance"];

    return Card(
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: const Icon(Icons.school),
        title: Text(s["name"] ?? ""), // ✅ FIX
        subtitle: Text(s["section"] ?? ""), // ✅ FIX
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              latest?["log_type"] == "school_in"
                  ? Icons.check_circle
                  : Icons.cancel,
              color: latest?["log_type"] == "school_in"
                  ? Colors.green
                  : Colors.red,
            ),
            Text(
              formatTime(latest?["attendance_datetime"]), // ✅ FIX
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
        onTap: () {
          Navigator.pushNamed(
            context,
            "/attendance",
            arguments: {
              "enrollmentId": s["id"], // ✅ FIX
            },
          );
        },
      ),
    );
  }
}
