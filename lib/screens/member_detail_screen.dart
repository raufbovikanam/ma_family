import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/model.dart';
import 'full_image_screen.dart';

class MemberDetailsScreen extends StatelessWidget {
  final Member member;

  const MemberDetailsScreen({super.key, required this.member});

  Future<List<Member>> fetchChildren(String parentId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('members')
        .where('parentId', isEqualTo: parentId)
        .get();

    List<Member> children = snapshot.docs
        .map((doc) => Member.fromMap({...doc.data(), "id": doc.id}))
        .toList();

    // ✅ DOB പ്രകാരം sort → വലിയവർ ആദ്യം
    children.sort((a, b) {
      if (a.dob == null || a.dob!.isEmpty) return 1;
      if (b.dob == null || b.dob!.isEmpty) return -1;
      try {
        final dobA = DateTime.parse(a.dob!);
        final dobB = DateTime.parse(b.dob!);
        return dobA.compareTo(dobB); // older (smaller date) first
      } catch (_) {
        return 0;
      }
    });

    return children;
  }

  Widget _buildAvatar(BuildContext context, String? photoBase64,
      {double radius = 50}) {
    final avatar = (photoBase64 != null && photoBase64.isNotEmpty)
        ? CircleAvatar(
            radius: radius,
            backgroundImage: MemoryImage(base64Decode(photoBase64)),
          )
        : CircleAvatar(
            radius: radius,
            child: const Icon(Icons.person, size: 40, color: Colors.yellowAccent),
          );

    return GestureDetector(
      onTap: () {
        if (photoBase64 != null && photoBase64.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FullImageScreen(photoBase64: photoBase64),
            ),
          );
        }
      },
      child: avatar,
    );
  }

  /// Tries multiple date formats and returns age in years, or null if DOB invalid/empty.
  int? _calculateAgeFromDob(String? dobString) {
    if (dobString == null || dobString.trim().isEmpty) return null;

    DateTime? dob;

    // Try ISO/parseable formats first (e.g., "yyyy-MM-dd" or full ISO)
    dob = DateTime.tryParse(dobString);

    // Fallbacks for common formats
    if (dob == null) {
      final formats = ['yyyy-MM-dd', 'dd/MM/yyyy', 'MM/dd/yyyy'];
      for (final fmt in formats) {
        try {
          dob = DateFormat(fmt).parseStrict(dobString);
          break;
        } catch (_) {
          // continue
        }
      }
    }

    if (dob == null) return null;

    final today = DateTime.now();
    int age = today.year - dob.year;
    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      age--;
    }
    return age >= 0 ? age : null;
  }

  @override
  Widget build(BuildContext context) {
    const Color textColor = Colors.yellowAccent;

    final age = _calculateAgeFromDob(member.dob);
    final dobDisplay = (member.dob == null || member.dob!.trim().isEmpty)
        ? '—'
        : member.dob!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(member.name, style: const TextStyle(color: textColor)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: textColor),
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          _buildAvatar(context, member.photoBase64, radius: 60),
          const SizedBox(height: 10),
          Text(
            member.name,
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 8),

          // DOB and Age row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('DOB: $dobDisplay',
                    style: const TextStyle(color: textColor)),
                const SizedBox(width: 16),
                if (age != null)
                  Text('Age: $age', style: const TextStyle(color: textColor))
                else
                  Text('Age: —', style: const TextStyle(color: textColor)),
              ],
            ),
          ),

          const Divider(height: 40, color: Colors.yellowAccent),
          const Text(
            'Children',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<Member>>(
              future: fetchChildren(member.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: Colors.yellowAccent));
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(color: textColor),
                  ));
                }
                final children = snapshot.data ?? [];
                if (children.isEmpty) {
                  return const Center(
                    child: Text(
                      'No children found',
                      style: TextStyle(fontSize: 16, color: textColor),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: children.length,
                  itemBuilder: (context, index) {
                    final child = children[index];
                    final childAge = _calculateAgeFromDob(child.dob);
                    final subtitle = (childAge != null)
                        ? 'Age: $childAge'
                        : (child.dob != null && child.dob!.isNotEmpty)
                            ? 'DOB: ${child.dob}'
                            : null;

                    return ListTile(
                      leading:
                          _buildAvatar(context, child.photoBase64, radius: 25),
                      title: Text(child.name,
                          style: const TextStyle(color: textColor)),
                      subtitle: subtitle != null
                          ? Text(subtitle,
                              style: const TextStyle(color: textColor))
                          : null,
                      trailing: const Icon(Icons.arrow_forward_ios,
                          color: textColor),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MemberDetailsScreen(member: child),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
