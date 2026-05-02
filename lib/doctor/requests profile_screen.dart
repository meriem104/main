import 'package:flutter/material.dart';
import 'doctor_colors.dart';

enum _Status { pending, accepted, refused }

class _Request {
  final String patient, initials, date, time, type, reason;
  _Status status;
  _Request({
    required this.patient, required this.initials, required this.date,
    required this.time, required this.type, required this.reason,
    this.status = _Status.pending,
  });
}

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});
  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  final List<_Request> _requests = [
    _Request(patient: 'Amira Benali', initials: 'AB', date: '15 May 2026',
        time: '10:30 AM', type: 'Checkup', reason: 'Regular 6-month checkup'),
    _Request(patient: 'Youssef Khaldi', initials: 'YK', date: '16 May 2026',
        time: '02:00 PM', type: 'Root Canal', reason: 'Severe tooth pain for 3 days'),
    _Request(patient: 'Sara Meziane', initials: 'SM', date: '17 May 2026',
        time: '09:00 AM', type: 'Cleaning', reason: 'Routine cleaning'),
    _Request(patient: 'Ahmed Toumi', initials: 'AT', date: '18 May 2026',
        time: '11:30 AM', type: 'Extraction', reason: 'Wisdom tooth removal'),
  ];

  List<_Request> get _pending => _requests.where((r) => r.status == _Status.pending).toList();
  List<_Request> get _accepted => _requests.where((r) => r.status == _Status.accepted).toList();
  List<_Request> get _refused => _requests.where((r) => r.status == _Status.refused).toList();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  void _accept(_Request r) {
    setState(() => r.status = _Status.accepted);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: DC.green),
        const SizedBox(width: 8),
        Text('${r.patient}\'s appointment accepted', style: const TextStyle(color: DC.text)),
      ]),
      backgroundColor: DC.card,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: DC.border),
      ),
    ));
  }

  void _refuse(_Request r) {
    showDialog(
      context: context,
      builder: (_) {
        final reason = TextEditingController();
        return AlertDialog(
          backgroundColor: DC.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: DC.border),
          ),
          title: const Text('Refuse Appointment', style: TextStyle(color: DC.text)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Refusing ${r.patient}\'s request for ${r.type}.',
                  style: const TextStyle(color: DC.textSub, fontSize: 13)),
              const SizedBox(height: 12),
              TextField(
                controller: reason,
                style: const TextStyle(color: DC.text),
                decoration: InputDecoration(
                  hintText: 'Reason (optional)',
                  hintStyle: const TextStyle(color: DC.textMuted),
                  filled: true, fillColor: DC.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: DC.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: DC.border),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: DC.textSub)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: DC.danger, foregroundColor: Colors.white),
              onPressed: () {
                setState(() => r.status = _Status.refused);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('${r.patient}\'s request refused',
                      style: const TextStyle(color: DC.text)),
                  backgroundColor: DC.card,
                  behavior: SnackBarBehavior.floating,
                ));
              },
              child: const Text('Refuse'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: AppBar(
        backgroundColor: DC.surface,
        elevation: 0,
        title: const Text('Appointment Requests',
            style: TextStyle(color: DC.text, fontWeight: FontWeight.bold)),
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
                labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                tabs: [
                  Tab(text: 'Pending (${_pending.length})'),
                  Tab(text: 'Accepted (${_accepted.length})'),
                  Tab(text: 'Refused (${_refused.length})'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildList(_pending, showActions: true),
          _buildList(_accepted, statusColor: DC.green),
          _buildList(_refused, statusColor: DC.danger),
        ],
      ),
    );
  }

  Widget _buildList(List<_Request> items,
      {bool showActions = false, Color? statusColor}) {
    if (items.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(
            showActions ? Icons.pending_actions_outlined : Icons.check_circle_outline,
            color: DC.textMuted, size: 48,
          ),
          const SizedBox(height: 12),
          Text(showActions ? 'No pending requests' : 'Nothing here yet',
              style: const TextStyle(color: DC.textSub)),
        ]),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (_, i) => _buildCard(items[i], showActions, statusColor),
    );
  }

  Widget _buildCard(_Request r, bool showActions, Color? statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: DC.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: DC.warning.withOpacity(0.15),
                child: Text(r.initials,
                    style: const TextStyle(color: DC.warning, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.patient,
                        style: const TextStyle(color: DC.text, fontWeight: FontWeight.bold)),
                    Text('${r.date} · ${r.time}',
                        style: const TextStyle(color: DC.textSub, fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: DC.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: DC.info.withOpacity(0.3)),
                ),
                child: Text(r.type,
                    style: const TextStyle(color: DC.info, fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          if (r.reason.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: DC.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: DC.textSub, size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(r.reason,
                        style: const TextStyle(color: DC.textSub, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],
          if (showActions) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _refuse(r),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Refuse'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: DC.danger,
                      side: const BorderSide(color: DC.danger),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _accept(r),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Accept'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DC.green,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (!showActions && statusColor != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  statusColor == DC.green ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: statusColor, size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  statusColor == DC.green ? 'Appointment Confirmed' : 'Request Declined',
                  style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
