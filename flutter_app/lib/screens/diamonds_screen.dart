// lib/screens/diamonds_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/common_widgets.dart';
import '../core/constants.dart';

class DiamondsScreen extends StatefulWidget {
  const DiamondsScreen({super.key});
  @override
  State<DiamondsScreen> createState() => _DiamondsScreenState();
}

class _DiamondsScreenState extends State<DiamondsScreen> {
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _bags  = [];
  bool _loading = true;
  static const _color = Color(0xFFDB2777);

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final r = await Future.wait([ApiService.getAll('diamonds'), ApiService.getAll('bags')]);
      _items = r[0]; _bags = r[1];
    } catch (e) { if (mounted) showSnack(context, e.toString(), error: true); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _showForm({Map<String, dynamic>? item}) async {
    final pktCtrl    = TextEditingController(text: item?['packet_no'] ?? '');
    final pcsCtrl    = TextEditingController(text: item?['pcs']?.toString()    ?? '');
    final wgtCtrl    = TextEditingController(text: item?['weight']?.toString() ?? '');
    int? bagId       = item?['bag_id'];
    final formKey    = GlobalKey<FormState>();
    bool saving      = false;

    final saved = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setModal) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 24, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Form(key: formKey, child: Column(children: [
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 20),
          Text(item == null ? 'Add Diamond' : 'Edit Diamond',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          AppField(label: 'Packet No', icon: Icons.confirmation_number, controller: pktCtrl),
          AppField(label: 'Pcs',       icon: Icons.diamond,             controller: pcsCtrl,
              keyboardType: TextInputType.number),
          AppField(label: 'Weight',    icon: Icons.scale,               controller: wgtCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true)),
          AppDropdown(label: 'Bag', icon: Icons.inventory_2, value: bagId,
              items: [
                const DropdownMenuItem(value: null, child: Text('— None —')),
                ..._bags.map((b) => DropdownMenuItem(value: b['id'] as int, child: Text(b['item_name'] ?? 'Bag #${b['id']}'))),
              ],
              onChanged: (v) => setModal(() => bagId = v)),
          const SizedBox(height: 16),
          SubmitButton(isLoading: saving, label: item == null ? 'Create' : 'Update',
              color: _color, onPressed: () async {
            setModal(() => saving = true);
            try {
              final data = {'packet_no': pktCtrl.text.trim(), 'pcs': int.tryParse(pcsCtrl.text),
                  'weight': double.tryParse(wgtCtrl.text), 'bag_id': bagId};
              if (item == null) await ApiService.create('diamonds', data);
              else await ApiService.update('diamonds', item['id'], data);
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
    final ok = await confirmDelete(context, 'Packet ${item['packet_no'] ?? item['id']}');
    if (ok != true) return;
    try { await ApiService.delete('diamonds', item['id']); _load(); if (mounted) showSnack(context, 'Deleted'); }
    catch (e) { if (mounted) showSnack(context, e.toString(), error: true); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: GradientAppBar(title: 'Diamonds', color: _color),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _color, onPressed: () => _showForm(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Diamond', style: TextStyle(color: Colors.white)),
      ),
      body: _loading ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(onRefresh: _load, child: _items.isEmpty
              ? const Center(child: Text('No diamonds found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16), itemCount: _items.length,
                  itemBuilder: (ctx, i) {
                    final d = _items[i];
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 2, margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: _color.withOpacity(0.15),
                            child: Icon(Icons.diamond, color: _color, size: 20)),
                        title: Text('Packet: ${d['packet_no'] ?? '—'}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            'Pcs: ${d['pcs'] ?? '—'} | Weight: ${d['weight'] ?? '—'} | Bag: ${d['bag_id'] ?? '—'}'),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(icon: Icon(Icons.edit, color: _color), onPressed: () => _showForm(item: d)),
                          IconButton(icon: const Icon(Icons.delete, color: AppColors.danger), onPressed: () => _delete(d)),
                        ]),
                      ),
                    );
                  })),
    );
  }
}
