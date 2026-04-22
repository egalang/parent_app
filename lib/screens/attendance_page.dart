import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class AttendancePage extends StatefulWidget {
  final String? studentName;
  final String? logType;
  final String? time;
  final int? enrollmentId; // ✅ NEW (for filtering)

  const AttendancePage({
    super.key,
    this.studentName,
    this.logType,
    this.time,
    this.enrollmentId,
  });

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  List<Map<String, dynamic>> records = [];
  bool loading = true;
  bool loadingMore = false;
  int offset = 0;
  bool hasNext = true;

  @override
  void initState() {
    super.initState();
    loadAttendance(reset: true);
  }

  Future<void> loadAttendance({bool reset = false}) async {
    if (loadingMore) return;

    if (reset) {
      offset = 0;
      hasNext = true;
      records.clear();
      loading = true;
      setState(() {});
    }

    if (!hasNext) return;

    loadingMore = true;

    try {
      final data = await ApiService.getAttendance(
        limit: 20,
        offset: offset,
        enrollmentId: widget.enrollmentId, // ✅ NEW
      );

      final newRecords =
          List<Map<String, dynamic>>.from(data["data"] ?? []);

      setState(() {
        records.addAll(newRecords);
        offset = data["pagination"]?["next_offset"] ?? offset;
        hasNext = data["pagination"]?["has_next"] ?? false;
        loading = false;
      });
    } catch (e) {
      print("❌ Attendance error: $e");
      setState(() => loading = false);
    }

    loadingMore = false;
  }

  String formatDateTime(String? utc) {
    if (utc == null || utc.isEmpty) return "-";

    try {
      final dt = DateTime.parse("${utc}Z").toLocal();
      final now = DateTime.now();

      if (dt.year == now.year &&
          dt.month == now.month &&
          dt.day == now.day) {
        return "Today, ${DateFormat.jm().format(dt)}";
      }

      return DateFormat("MMM d, h:mm a").format(dt);
    } catch (_) {
      return utc;
    }
  }

  Widget buildCard(Map<String, dynamic> r) {
    final name = r["student_name"] ?? "Unknown";
    final section = r["section_name"] ?? "";
    final datetime = r["attendance_datetime"];
    final logType = r["log_type"] ?? "";

    final isIn = logType == "school_in";

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isIn ? Colors.green[100] : Colors.red[100],
          child: Icon(
            isIn ? Icons.login : Icons.logout,
            color: isIn ? Colors.green : Colors.red,
          ),
        ),
        title: Text(name),
        subtitle: Text(section),
        trailing: Text(
          formatDateTime(datetime),
          style: const TextStyle(fontSize: 12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 🔔 Notification mode
    if (widget.studentName != null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Attendance")),
        body: Center(
          child: buildCard({
            "student_name": widget.studentName,
            "log_type": widget.logType,
            "attendance_datetime": widget.time,
          }),
        ),
      );
    }

    if (loading && records.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!loading && records.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("No attendance records")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Attendance")),
      body: RefreshIndicator(
        onRefresh: () => loadAttendance(reset: true),
        child: ListView.builder(
          itemCount: records.length + (hasNext ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == records.length) {
              loadAttendance();
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            return buildCard(records[index]);
          },
        ),
      ),
    );
  }
}