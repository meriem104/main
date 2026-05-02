import 'package:flutter/material.dart';
import 'doctor_colors.dart';
import 'add_appointment_screen.dart';

class _Apt {
  String name, time, date, type, status;
  _Apt(this.name, this.time, this.date, this.type, this.status);
}

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});
  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  final List<_Apt> _all = [
    _Apt('Amira Benali', '09:30 AM', 'Today', 'Cleaning', 'Confirmed'),
    _Apt('Youssef Khaldi', '11:00 AM', 'Today', 'Root Canal', 'Confirmed'),
    _Apt('Ahmed Toumi', '01:30 PM', 'Today', 'Extraction', 'Pending'),
    _Apt('Lydia Brahimi', '03:00 PM', 'Tomorrow', 'Checkup', 'Confirmed'),
    _Apt('Sara Meziane', '10:00 AM', '20 May', 'Surgery', 'Pending'),
    _Apt('Mounir Kasmi', 'Yesterday', '28 Apr', 'Scaling', 'Completed'),
    _Apt('Rania Hadj', '15 Apr', '15 Apr', 'Checkup', 'Completed'),
  ];

  List<_Apt> get _upcoming => _all.where((a) => a.status != 'Completed').toList();
  List<_Apt> get _past => _all.where((a) => a.status == 'Completed').toList();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: AppBar(
        backgroundColor: DC.surface,
        elevation: 0,
        title: const Text('Schedule', style: TextStyle(color: DC.text, fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(49),
          child: Column(
            children: [
              Container(height: 1, color: DC.border),
              TabBar(
                controller: _tabs,
                indicatorColor: DC.green,
                labelColor: DC.green,
                unselectedLabelColor: DC.textSub,
                indicatorWeight: 2,
                tabs: [
                  Tab(text: 'Upcoming (${_upcoming.length})'),
                  Tab(text: 'Past (${_past.length})'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [_buildList(_upcoming), _buildList(_past)],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: DC.green,
        foregroundColor: Colors.black,
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddAppointmentScreen())),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildList(List<_Apt> items) {
    if (items.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: const [
          Icon(Icons.calendar_today_outlined, color: DC.textMuted, size: 48),
          SizedBox(height: 12),
          Text('No appointments', style: TextStyle(color: DC.textSub)),
        ]),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (_, i) => _buildCard(items[i]),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'Confirmed': return DC.green;
      case 'Pending': return DC.warning;
      case 'Completed': return DC.textMuted;
      default: return DC.info;
    }
  }

  Widget _buildCard(_Apt a) {
    final col = _statusColor(a.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: DC.cardDecoration,
      child: Row(
        children: [
          Column(
            children: [
              Text(a.date, style: const TextStyle(color: DC.textSub, fontSize: 10)),
              const SizedBox(height: 2),
              Text(a.time, style: const TextStyle(color: DC.text, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          Container(margin: const EdgeInsets.symmetric(horizontal: 14),
              width: 1, height: 38, color: DC.border),
          CircleAvatar(
            radius: 18,
            backgroundColor: col.withOpacity(0.12),
            child: Text(a.name[0], style: TextStyle(color: col, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.name, style: const TextStyle(color: DC.text, fontWeight: FontWeight.w600)),
                Text(a.type, style: const TextStyle(color: DC.textSub, fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: col.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: col.withOpacity(0.3)),
            ),
            child: Text(a.status, style: TextStyle(color: col, fontSize: 9, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
