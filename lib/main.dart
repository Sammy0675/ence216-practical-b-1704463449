import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'instrument.dart';

void main() => runApp(const MusiciansApp());

class MusiciansApp extends StatelessWidget {
  const MusiciansApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Musicians Corner',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF6A1B9A), useMaterial3: true),
        home: const InstrumentListPage(),
      );
}

class InstrumentListPage extends StatefulWidget {
  const InstrumentListPage({super.key});
  @override
  State<InstrumentListPage> createState() => _InstrumentListPageState();
}

class _InstrumentListPageState extends State<InstrumentListPage> {
  final _dbh = DatabaseHelper.instance;
  List<Instrument> _instruments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final data = await _dbh.allInstruments();
    if (!mounted) return;
    setState(() {
      _instruments = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Musicians Corner Records')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _instruments.isEmpty
              ? const Center(child: Text('No instruments yet — tap +'))
              : ListView.builder(
                  itemCount: _instruments.length,
                  itemBuilder: (context, i) {
                    final inst = _instruments[i];
                    return ListTile(
                      leading: CircleAvatar(child: Text(inst.type[0])),
                      title: Text(inst.name),
                      subtitle: Text('${inst.type} · \$${inst.price.toStringAsFixed(2)}'),
                      onTap: () => _openForm(existing: inst),
                      onLongPress: () => _confirmDelete(inst),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _openForm({Instrument? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final typeCtrl = TextEditingController(text: existing?.type ?? '');
    final priceCtrl = TextEditingController(text: existing?.price.toString() ?? '0');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            left: 16, right: 16, top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(existing == null ? 'Add Instrument' : 'Edit Instrument',
                style: Theme.of(ctx).textTheme.titleLarge),
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: typeCtrl, decoration: const InputDecoration(labelText: 'Type')),
            TextField(controller: priceCtrl, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price')),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                final instrument = Instrument(
                  id: existing?.id,
                  name: nameCtrl.text.trim(),
                  type: typeCtrl.text.trim(),
                  price: double.tryParse(priceCtrl.text) ?? 0,
                );
                if (existing == null) {
                  await _dbh.insertInstrument(instrument);
                } else {
                  await _dbh.updateInstrument(instrument);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'Save' : 'Update'),
            ),
          ],
        ),
      ),
    );
    _refresh();
  }

  Future<void> _confirmDelete(Instrument inst) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${inst.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await _dbh.deleteInstrument(inst.id!);
      _refresh();
    }
  }
}
