import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/model.dart';
import 'member_detail_screen.dart';
import 'full_image_screen.dart';

class FamilyTreeScreen extends StatelessWidget {
  static const routeName = '/family-tree';
  static final Uri _youtubeUrl =
      Uri.parse('https://www.youtube.com/@oopaadIlakan?sub_confirmation=1');

  const FamilyTreeScreen({super.key}); // 🔹 const constructor ചേർത്തു
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔹 Root members
  Future<List<Member>> fetchTopMembers() async {
    final snapshot = await _firestore
        .collection('members')
        .where('parentId', isEqualTo: '')
        .get();

    List<Member> members = snapshot.docs
        .map((doc) => Member.fromMap({...doc.data(), 'id': doc.id}))
        .toList();

    members.sort(_dobSorter);
    return members;
  }

  // 🔹 Children
  Future<List<Member>> fetchChildren(String parentId) async {
    final snapshot = await _firestore
        .collection('members')
        .where('parentId', isEqualTo: parentId)
        .get();

    List<Member> members = snapshot.docs
        .map((doc) => Member.fromMap({...doc.data(), 'id': doc.id}))
        .toList();

    members.sort(_dobSorter);
    return members;
  }

  // 🔹 DOB sort
  int _dobSorter(Member a, Member b) {
    if (a.dob == null || a.dob!.isEmpty) return 1;
    if (b.dob == null || b.dob!.isEmpty) return -1;
    try {
      final dobA = DateTime.parse(a.dob!);
      final dobB = DateTime.parse(b.dob!);
      return dobA.compareTo(dobB);
    } catch (_) {
      return a.name.compareTo(b.name);
    }
  }

  // 🔹 Build tree
  Widget buildTree(BuildContext context, Member member) {
    return FutureBuilder<List<Member>>(
      future: fetchChildren(member.id),
      builder: (context, snapshot) {
        final children = snapshot.data ?? [];

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.black.withOpacity(0.6),
          shadowColor: Colors.yellowAccent.withOpacity(0.4),
          child: Theme(
            data: Theme.of(context).copyWith(
              dividerColor: Colors.transparent,
              unselectedWidgetColor: Colors.yellowAccent,
            ),
            child: ExpansionTile(
              leading: _buildAvatar(context, member.photoBase64, radius: 28),
              title: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MemberDetailsScreen(member: member),
                    ),
                  );
                },
                child: Text(
                  member.name,
                  style: const TextStyle(
                    color: Colors.yellowAccent,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              backgroundColor: Colors.transparent,
              collapsedBackgroundColor: Colors.transparent,
              childrenPadding: const EdgeInsets.only(left: 16, bottom: 10),
              children: children.isNotEmpty
                  ? children.map((child) => buildTree(context, child)).toList()
                  : const [
                      ListTile(
                        title: Text(
                          'No children',
                          style: TextStyle(color: Colors.yellowAccent),
                        ),
                      )
                    ],
            ),
          ),
        );
      },
    );
  }

  // 🔹 Avatar
  Widget _buildAvatar(BuildContext context, String? photoBase64,
      {double radius = 25}) {
    final avatar = (photoBase64 != null && photoBase64.isNotEmpty)
        ? CircleAvatar(
            radius: radius,
            backgroundImage: MemoryImage(base64Decode(photoBase64)),
          )
        : CircleAvatar(
            radius: radius,
            backgroundColor: Colors.grey.shade900,
            child: const Icon(Icons.person, color: Colors.yellowAccent),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Ma  Family Tree',
          style: TextStyle(
            fontFamily: 'Baloo',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.yellowAccent,
          ),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.yellowAccent),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundImage: AssetImage('assets/images/ummar_khadeeja.jpg'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Abdurahman Mariyamma',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: 'Baloo',
                color: Colors.yellowAccent,
              ),
            ),
            const SizedBox(height: 24),

            // 🔹 Family Tree
            FutureBuilder<List<Member>>(
              future: fetchTopMembers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child:
                        CircularProgressIndicator(color: Colors.yellowAccent),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                }
                final topMembers = snapshot.data ?? [];
                if (topMembers.isEmpty) {
                  return const Text(
                    'No members found',
                    style: TextStyle(color: Colors.yellowAccent),
                  );
                }
                return Column(
                  children: topMembers
                      .map((member) => buildTree(context, member))
                      .toList(),
                );
              },
            ),

            const SizedBox(height: 30),

            // 🔹 YouTube Button
            InkWell(
              onTap: () async {
                if (await canLaunchUrl(_youtubeUrl)) {
                  await launchUrl(
                    _youtubeUrl,
                    mode: LaunchMode.externalApplication,
                  );
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/icons/app_icon.png',
                    height: 26,
                    width: 26,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Subscribe Oopaad Ilakan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Baloo',
                      decoration: TextDecoration.underline,
                      color: Colors.yellowAccent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.all(10),
        child: Text(
          'Created by Rauf Bovikanam',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ),
    );
  }
}
