import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../controllers/jadwal_controller.dart';
import '../models/jadwal.dart';

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  final JadwalService _service = JadwalService();
  List<Jadwal> _jadwalList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchJadwal();
  }

  Future<void> _fetchJadwal() async {
    setState(() => _isLoading = true);
    try {
      final jadwalList = await _service.getJadwal();
      if (!mounted) return;
      setState(() {
        _jadwalList = jadwalList;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat jadwal: $e')),
      );
    }
  }

  Future<void> _generatePdf(List<Jadwal> jadwals) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Laporan Jadwal Kuliah',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Table.fromTextArray(
                headers: ['No', 'Mata Kuliah', 'Tanggal', 'Jam', 'Ruangan'],
                data: List.generate(jadwals.length, (index) {
                  final item = jadwals[index];
                  return [
                    '${index + 1}',
                    item.namaMatakuliah,
                    item.tanggal,
                    item.jam,
                    item.ruangan,
                  ];
                }),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  void _showForm(BuildContext context, {Jadwal? jadwal}) {
    final isEdit = jadwal != null;
    final namaController =
        TextEditingController(text: jadwal?.namaMatakuliah ?? '');
    final tanggalController = TextEditingController(text: jadwal?.tanggal ?? '');
    final jamController = TextEditingController(text: jadwal?.jam ?? '');
    final ruanganController = TextEditingController(text: jadwal?.ruangan ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaController,
                decoration: const InputDecoration(labelText: 'Nama Mata Kuliah'),
              ),
              TextField(
                controller: tanggalController,
                decoration:
                    const InputDecoration(labelText: 'Tanggal (YYYY-MM-DD)'),
              ),
              TextField(
                controller: jamController,
                decoration: const InputDecoration(labelText: 'Jam'),
              ),
              TextField(
                controller: ruanganController,
                decoration: const InputDecoration(labelText: 'Ruangan'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  final navigator = Navigator.of(sheetContext);
                  final newJadwal = Jadwal(
                    id: jadwal?.id,
                    namaMatakuliah: namaController.text.trim(),
                    tanggal: tanggalController.text.trim(),
                    jam: jamController.text.trim(),
                    ruangan: ruanganController.text.trim(),
                  );

                  if (isEdit && jadwal.id != null) {
                    await _service.updateJadwal(jadwal.id!, newJadwal);
                  } else {
                    await _service.createJadwal(newJadwal);
                  }

                  if (!mounted) return;
                  navigator.pop();
                  await _fetchJadwal();
                },
                child: Text(isEdit ? 'Update' : 'Simpan'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteJadwal(int id) async {
    await _service.deleteJadwal(id);
    if (!mounted) return;
    await _fetchJadwal();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: 'Cetak PDF',
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              if (_jadwalList.isEmpty) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Tidak ada jadwal untuk dicetak')),
                );
                return;
              }
              await _generatePdf(_jadwalList);
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _jadwalList.isEmpty
              ? const Center(child: Text('Belum ada jadwal'))
              : ListView.builder(
                  itemCount: _jadwalList.length,
                  itemBuilder: (context, index) {
                    final jadwal = _jadwalList[index];
                    return ListTile(
                      title: Text(jadwal.namaMatakuliah),
                      subtitle: Text(
                        '${jadwal.tanggal} ${jadwal.jam} (${jadwal.ruangan})',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _showForm(context, jadwal: jadwal),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              if (jadwal.id != null) {
                                _deleteJadwal(jadwal.id!);
                              }
                            },
                          ),
                        ],
                      ),
                      onTap: () => _showForm(context, jadwal: jadwal),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}