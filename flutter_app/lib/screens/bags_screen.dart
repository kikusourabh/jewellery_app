// lib/screens/bags_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/common_widgets.dart';
import '../core/constants.dart';

class BagsScreen extends StatefulWidget {
  const BagsScreen({super.key});
  @override
  State<BagsScreen> createState() => _BagsScreenState();
}

class _BagsScreenState extends State<BagsScreen> {
  List<Map<String, dynamic>> _bags    = [];
  List<Map<String, dynamic>> _clients = [];
  bool _loading = true;
  static const _color = Color(0xFF7C3AED);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService.getAll('bags'),
        ApiService.getAll('client'),
      ]);
      _bags    = results[0];
      _clients = results[1];
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showForm({Map<String, dynamic>? bag}) async {
    final pnoCtrl      = TextEditingController(text: bag?['p_no']      ?? '');
    final karatCtrl    = TextEditingController(text: bag?['karat']     ?? '');
    final colourCtrl   = TextEditingController(text: bag?['colour']    ?? '');
    final sizeCtrl     = TextEditingController(text: bag?['size']      ?? '');
    final itemCtrl     = TextEditingController(text: bag?['item_name'] ?? '');
    int? selectedClId  = bag?['cl_id'];
    final formKey      = GlobalKey<FormState>();
    bool saving        = false;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              20, 24, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: Column(children: [
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 20),
              Text(bag == null ? 'Add Bag' : 'Edit Bag',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              AppField(label: 'P. No',       icon: Icons.tag,            controller: pnoCtrl),
              AppField(label: 'Item Name *', icon: Icons.inventory_2,    controller: itemCtrl,
                  validator: (v) => (v==null||v.trim().isEmpty) ? 'Required' : null),
              AppField(label: 'Karat',       icon: Icons.star_outline,   controller: karatCtrl),
              AppField(label: 'Colour',      icon: Icons.color_lens,     controller: colourCtrl),
              AppField(label: 'Size',        icon: Icons.straighten,     controller: sizeCtrl),
              AppDropdown(
                label: 'Client',
                icon: Icons.person,
                value: selectedClId,
                items: [
                  const DropdownMenuItem(value: null, child: Text('— None —')),
                  ..._clients.map((c) =>
                      DropdownMenuItem(value: c['id'] as int, child: Text(c['name']))),
                ],
                onChanged: (v) => setModal(() => selectedClId = v),
              ),
              const SizedBox(height: 16),
              SubmitButton(
                isLoading: saving,
                label: bag == null ? 'Create Bag' : 'Update Bag',
                color: _color,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  setModal(() => saving = true);
                  final data = {
                    'p_no': pnoCtrl.text.trim(),
                    'item_name': itemCtrl.text.trim(),
                    'karat': karatCtrl.text.trim(),
                    'colour': colourCtrl.text.trim(),
                    'size': sizeCtrl.text.trim(),
                    'cl_id': selectedClId,
                  };
                  try {
                    if (bag == null) {
                      await ApiService.create('bags', data);
                    } else {
                      await ApiService.update('bags', bag['id'], data);
                    }
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  } catch (e) {
                    if (ctx.mounted) showSnack(ctx, e.toString(), error: true);
                    setModal(() => saving = false);
                  }
                },
              ),
            ]),
          ),
        ),
      ),
    );
    if (saved == true) {
      _load();
      if (mounted) showSnack(context, bag == null ? 'Bag created' : 'Bag updated');
    }
  }

  Future<void> _delete(Map<String, dynamic> bag) async {
    final ok = await confirmDelete(context, bag['item_name'] ?? 'Bag #${bag['id']}');
    if (ok != true) return;
    try {
      await ApiService.delete('bags', bag['id']);
      _load();
      if (mounted) showSnack(context, 'Deleted');
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: GradientAppBar(title: 'Bags', color: _color),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _color,
        onPressed: () => _showForm(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Bag', style: TextStyle(color: Colors.white)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _bags.isEmpty
                  ? const Center(child: Text('No bags found'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _bags.length,
                      itemBuilder: (ctx, i) {
                        final b = _bags[i];
                        return Card(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  CircleAvatar(
                                    backgroundColor: _color.withOpacity(0.15),
                                    child: Icon(Icons.inventory_2, color: _color, size: 20),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      b['item_name'] ?? '—',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.edit, color: _color, size: 20),
                                    onPressed: () => _showForm(bag: b),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: AppColors.danger, size: 20),
                                    onPressed: () => _delete(b),
                                  ),
                                ]),
                                const SizedBox(height: 8),
                                Wrap(spacing: 8, runSpacing: 4, children: [
                                  _chip('P.No: ${b['p_no'] ?? '—'}'),
                                  _chip('Karat: ${b['karat'] ?? '—'}'),
                                  _chip('Colour: ${b['colour'] ?? '—'}'),
                                  _chip('Size: ${b['size'] ?? '—'}'),
                                  if (b['cl_id'] != null)
                                    _chip('Client #${b['cl_id']}', color: _color),
                                ]),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  Widget _chip(String label, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? AppColors.textGrey).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 12, color: color ?? AppColors.textGrey,
              fontWeight: FontWeight.w500)),
    );
  }
}
