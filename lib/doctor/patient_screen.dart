import 'package:flutter/material.dart';
import 'doctor_colors.dart';
import 'add_patient_screen.dart';
import 'patient_detail_screen.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});
  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  bool _isLoading = true;
  String _search = '';

  List<Map<String, dynamic>> _patients = [
    {'name': 'Amira Benali', 'init': 'AB', 'color': const Color(0xFF4ADE80),
     'age': 28, 'phone': '+213 555 111 222', 'nextVisit': '15 May 2026'},
    {'name': 'Youssef Khaldi', 'init': 'YK', 'color': const Color(0xFF60A5FA),
     'age': 34, 'phone': '+213 555 333 444', 'nextVisit': '20 May 2026'},
    {'name': 'Sara Meziane', 'init': 'SM', 'color': const Color(0xFFF472B6),
     'age': 22, 'phone': '+213 555 555 666', 'nextVisit': '18 May 2026'},
    {'name': 'Ahmed Toumi', 'init': 'AT', 'color': const Color(0xFFFBBF24),
     'age': 45, 'phone': '+213 555 777 888', 'nextVisit': '22 May 2026'},
    {'name': 'Lydia Brahimi', 'init': 'LB', 'color': const Color(0xFFA78BFA),
     'age': 31, 'phone': '+213 555 999 000', 'nextVisit': '25 May 2026'},
  ];

  List<Map<String, dynamic>> get _filtered => _patients
      .where((p) => p['name'].toLowerCase().contains(_search.toLowerCase()))
      .toList();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  void _deletePatient(int index) {
    final name = _filtered[index]['name'];
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: DC.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: DC.border),
        ),
        title: const Text('Delete Patient', style: TextStyle(color: DC.text)),
        content: Text('Remove $name from your patient list?',
            style: const TextStyle(color: DC.textSub)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: DC.textSub)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: DC.danger, foregroundColor: Colors.white),
            onPressed: () {
              setState(() => _patients.removeWhere((p) => p['name'] == name));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$name removed',
                      style: const TextStyle(color: DC.text)),
                  backgroundColor: DC.card,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: AppBar(
        backgroundColor: DC.surface,
        elevation: 0,
        title: const Text('My Patients',
            style: TextStyle(color: DC.text, fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: DC.border),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_rounded, color: DC.green),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AddPatientScreen())),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: DC.green))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    style: const TextStyle(color: DC.text),
                    decoration: InputDecoration(
                      hintText: 'Search patients...',
                      hintStyle: const TextStyle(color: DC.textMuted),
                      prefixIcon: const Icon(Icons.search, color: DC.green, size: 20),
                      filled: true,
                      fillColor: DC.card,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: DC.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: DC.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: DC.green, width: 1.5),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text('${_filtered.length} patients found',
                          style: const TextStyle(color: DC.textSub, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.search_off_rounded, color: DC.textMuted, size: 48),
                              SizedBox(height: 12),
                              Text('No patients found', style: TextStyle(color: DC.textSub)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          physics: const BouncingScrollPhysics(),
                          itemCount: _filtered.length,
                          itemBuilder: (context, i) => _buildCard(context, _filtered[i], i),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: DC.green,
        foregroundColor: Colors.black,
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const AddPatientScreen())),
        child: const Icon(Icons.person_add_rounded),
      ),
    );
  }

  Widget _buildCard(BuildContext context, Map<String, dynamic> p, int i) {
    final color = p['color'] as Color;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: DC.cardDecoration,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Hero(
          tag: 'patient_${p['name']}',
          child: CircleAvatar(
            radius: 24,
            backgroundColor: color.withOpacity(0.15),
            child: Text(p['init'],
                style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ),
        ),
        title: Text(p['name'],
            style: const TextStyle(color: DC.text, fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 3),
            Text('Age ${p['age']} · ${p['phone']}',
                style: const TextStyle(color: DC.textSub, fontSize: 11)),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, color: DC.green, size: 11),
                const SizedBox(width: 4),
                Text('Next: ${p['nextVisit']}',
                    style: const TextStyle(color: DC.green, fontSize: 11)),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded, color: DC.textSub, size: 18),
          color: DC.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: DC.border),
          ),
          onSelected: (v) {
            if (v == 'view') {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => PatientDetailScreen(
                  name: p['name'], initials: p['init'], avatarColor: color),
              ));
            } else if (v == 'delete') {
              _deletePatient(i);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'view',
                child: Row(children: [Icon(Icons.visibility_outlined, color: DC.green, size: 16),
                  SizedBox(width: 8), Text('View Record', style: TextStyle(color: DC.text))])),
            const PopupMenuItem(value: 'delete',
                child: Row(children: [Icon(Icons.delete_outline_rounded, color: DC.danger, size: 16),
                  SizedBox(width: 8), Text('Delete Patient', style: TextStyle(color: DC.danger))])),
          ],
        ),
        onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => PatientDetailScreen(
            name: p['name'], initials: p['init'], avatarColor: color),
        )),
      ),
    );
  }
}
