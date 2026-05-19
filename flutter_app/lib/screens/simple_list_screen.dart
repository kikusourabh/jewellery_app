// lib/screens/simple_list_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/common_widgets.dart';
import '../core/constants.dart';

/// Used for simple single-field tables: Emp, Client, Products
class SimpleListScreen extends StatefulWidget {
  final String title;
  final String endpoint;
  final Color color;
  final IconData icon;

  const SimpleListScreen({
    super.key,
    required this.title,
    required this.endpoint,
    required this.color,
    required this.icon,
  });

  @override
  State<SimpleListScreen> createState() => _SimpleListScreenState();
}

class _SimpleListScreenState extends State<SimpleListScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _items = await ApiService.getAll(widget.endpoint);
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showForm({Map<String, dynamic>? item}) async {
    final ctrl = TextEditingController(text: item?['name'] ?? '');
    final formKey = GlobalKey<FormState>();
    bool saving = false;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 24, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 20),
              Text(item == null ? 'Add ${widget.title}' : 'Edit ${widget.title}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              AppField(
                label: 'Name',
                icon: Icons.label_outline,
                controller: ctrl,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name required' : null,
              ),
              const SizedBox(height: 16),
              SubmitButton(
                isLoading: saving,
                label: item == null ? 'Create' : 'Update',
                color: widget.color,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  setModal(() => saving = true);
                  try {
                    if (item == null) {
                      await ApiService.create(
                          widget.endpoint, {'name': ctrl.text.trim()});
                    } else {
                      await ApiService.update(widget.endpoint, item['id'],
                          {'name': ctrl.text.trim()});
                    }
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  } catch (e) {
                    if (ctx.mounted)
                      showSnack(ctx, e.toString(), error: true);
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
      if (mounted)
        showSnack(context,
            item == null ? 'Created successfully' : 'Updated successfully');
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    final ok = await confirmDelete(context, item['name']);
    if (ok != true) return;
    try {
      await ApiService.delete(widget.endpoint, item['id']);
      _load();
      if (mounted) showSnack(context, 'Deleted successfully');
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: GradientAppBar(title: widget.title, color: widget.color),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(),
        backgroundColor: widget.color,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add', style: TextStyle(color: Colors.white)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? Center(
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(widget.icon, size: 64, color: widget.color.withOpacity(0.3)),
                        const SizedBox(height: 12),
                        Text('No ${widget.title} yet',
                            style: TextStyle(color: AppColors.textGrey)),
                      ]))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    itemBuilder: (ctx, i) {
                      final item = _items[i];
                      return Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: widget.color.withOpacity(0.15),
                            child: Text(
                              (item['name'] as String)[0].toUpperCase(),
                              style: TextStyle(
                                  color: widget.color,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(item['name'],
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          subtitle: Text('#${item['id']}',
                              style: TextStyle(color: AppColors.textGrey)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: widget.color),
                                onPressed: () => _showForm(item: item),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: AppColors.danger),
                                onPressed: () => _delete(item),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
