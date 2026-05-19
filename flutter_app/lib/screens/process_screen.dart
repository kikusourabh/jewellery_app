// lib/screens/process_screen.dart
//
// Reusable screen for: Repairing, Filling, Polishing, Setting
// Each differs only in color, extra fields, and API endpoint.

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/common_widgets.dart';
import '../core/constants.dart';

enum ProcessType { repairing, filling, polishing, setting }

class ProcessScreen extends StatefulWidget {
  final ProcessType type;
  const ProcessScreen({super.key, required this.type});

  @override
  State<ProcessScreen> createState() => _ProcessScreenState();
}

class _ProcessScreenState extends State<ProcessScreen> {
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _bags  = [];
  List<Map<String, dynamic>> _emps  = [];
  bool _loading = true;

  String get _endpoint => widget.type.name; // e.g. 'repairing'
  String get _title    => _endpoint[0].toUpperCase() + _endpoint.substring(1);

  Color get _color {
    switch (widget.type) {
      case ProcessType.repairing: return const Color(0xFF0891B2);
      case ProcessType.filling:   return const Color(0xFF059669);
      case ProcessType.polishing: return const Color(0xFFF59E0B);
      case ProcessType.setting:   return const Color(0xFFDC2626);
    }
  }

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await Future.wait([
        ApiService.getAll(_endpoint),
        ApiService.getAll('bags'),
        ApiService.getAll('emp'),
      ]);
      _items = r[0]; _bags = r[1]; _emps = r[2];
    } catch (e) { if (mounted) showSnack(context, e.toString(), error: true); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _showForm({Map<String, dynamic>? item}) async {
    final dateCtrl   = TextEditingController(text: item?['date']?.toString().substring(0, 10) ?? '');
    final issueCtrl  = TextEditingController(text: item?['issue']?.toString()  ?? '');
    final retCtrl    = TextEditingController(text: item?['return']?.toString() ?? '');
    final lossCtrl   = TextEditingController(text: item?['loss']?.toString()   ?? '');
    final ppCtrl     = TextEditingController(text: item?['is_ppol']?.toString() ?? '');
    int? bagId  = item?['bag_id'];
    int? empId  = item?['emp_id'];
    final formKey = GlobalKey<FormState>();
    bool saving   = false;

    Future<void> pickDate(StateSetter setModal) async {
      final d = await showDatePicker(
        context: context,
        initialDate: DateTime.tryParse(dateCtrl.text) ?? DateTime.now(),
        firstDate: DateTime(2020), lastDate: DateTime(2100),
      );
      if (d != null) setModal(() => dateCtrl.text = d.toIso8601String().substring(0, 10));
    }

    final saved = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setModal) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 24, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Form(key: formKey, child: Column(children: [
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 20),
          Text(item == null ? 'Add $_title' : 'Edit $_title',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // Date
          AppField(label: 'Date', icon: Icons.calendar_today, controller: dateCtrl,
              readOnly: true, onTap: () => pickDate(setModal)),

          // Bag
          AppDropdown(label: 'Bag *', icon: Icons.inventory_2, value: bagId,
              items: [
                const DropdownMenuItem(value: null, child: Text('— Select Bag —')),
                ..._bags.map((b) => DropdownMenuItem(value: b['id'] as int,
                    child: Text(b['item_name'] ?? 'Bag #${b['id']}'))),
              ],
              onChanged: (v) => setModal(() => bagId = v)),

          // Employee
          AppDropdown(label: 'Employee', icon: Icons.person, value: empId,
              items: [
                const DropdownMenuItem(value: null, child: Text('— Select Emp —')),
                ..._emps.map((e) => DropdownMenuItem(value: e['id'] as int, child: Text(e['name']))),
              ],
              onChanged: (v) => setModal(() => empId = v)),

          AppField(label: 'Issue',  icon: Icons.arrow_upward,   controller: issueCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          AppField(label: 'Return', icon: Icons.arrow_downward, controller: retCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true)),

          // Polishing-specific
          if (widget.type == ProcessType.polishing)
            AppField(label: 'IS Ppol', icon: Icons.auto_fix_high, controller: ppCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true)),

          // Setting-specific
          if (widget.type == ProcessType.setting)
            AppField(label: 'Loss', icon: Icons.trending_down, controller: lossCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true)),

          const SizedBox(height: 16),
          SubmitButton(isLoading: saving, label: item == null ? 'Create' : 'Update',
              color: _color, onPressed: () async {
            setModal(() => saving = true);
            try {
              final data = <String, dynamic>{
                'date':   dateCtrl.text.trim().isEmpty ? null : dateCtrl.text.trim(),
                'bag_id': bagId,
                'emp_id': empId,
                'issue':  double.tryParse(issueCtrl.text),
                'return': double.tryParse(retCtrl.text),
                if (widget.type == ProcessType.polishing)
                  'is_ppol': double.tryParse(ppCtrl.text),
                if (widget.type == ProcessType.setting)
                  'loss': double.tryParse(lossCtrl.text),
              };
              if (item == null) await ApiService.create(_endpoint, data);
              else await ApiService.update(_endpoint, item['id'], data);
              if (ctx.mounted) Navigator.pop(ctx, true);
            } catch (e) {
              if (ctx.mounted) showSnack(ctx, e.toString(), error: true);
              setModal(() => saving = false);
            }
          }),
        ])),
      )),
    );
    if (saved == true) { _load(); if (mounted) showSnack(context, 'Saved'); }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final ok = await confirmDelete(context, '$_title #${item['id']}');
    if (ok != true) return;
    try { await ApiService.delete(_endpoint, item['id']); _load(); if (mounted) showSnack(context, 'Deleted'); }
    catch (e) { if (mounted) showSnack(context, e.toString(), error: true); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: GradientAppBar(title: _title, color: _color),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _color, onPressed: () => _showForm(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Add $_title', style: const TextStyle(color: Colors.white)),
      ),
      body: _loading ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(onRefresh: _load, child: _items.isEmpty
              ? Center(child: Text('No $_title records'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16), itemCount: _items.length,
                  itemBuilder: (ctx, i) {
                    final r = _items[i];
                    final bagName = _bags.firstWhere(
                        (b) => b['id'] == r['bag_id'],
                        orElse: () => {})['item_name'] ?? 'Bag #${r['bag_id']}';
                    final empName = _emps.firstWhere(
                        (e) => e['id'] == r['emp_id'],
                        orElse: () => {})['name'] ?? 'Emp #${r['emp_id']}';
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 2, margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            CircleAvatar(backgroundColor: _color.withOpacity(0.15),
                                child: Text('${r['id']}', style: TextStyle(color: _color, fontWeight: FontWeight.bold))),
                            const SizedBox(width: 10),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(bagName, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text(empName, style: TextStyle(color: AppColors.textGrey, fontSize: 12)),
                            ])),
                            IconButton(icon: Icon(Icons.edit, color: _color, size: 20), onPressed: () => _showForm(item: r)),
                            IconButton(icon: const Icon(Icons.delete, color: AppColors.danger, size: 20), onPressed: () => _delete(r)),
                          ]),
                          const SizedBox(height: 6),
                          Wrap(spacing: 6, children: [
                            if (r['date'] != null)
                              _chip(Icons.calendar_today, r['date'].toString().substring(0, 10)),
                            if (r['issue'] != null)
                              _chip(Icons.arrow_upward, 'Issue: ${r['issue']}'),
                            if (r['return'] != null)
                              _chip(Icons.arrow_downward, 'Ret: ${r['return']}'),
                            if (r['is_ppol'] != null)
                              _chip(Icons.auto_fix_high, 'PPol: ${r['is_ppol']}'),
                            if (r['loss'] != null)
                              _chip(Icons.trending_down, 'Loss: ${r['loss']}'),
                          ]),
                        ]),
                      ),
                    );
                  })),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
          color: _color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: _color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: _color, fontWeight: FontWeight.w500)),
      ]),
    );
  }
}
