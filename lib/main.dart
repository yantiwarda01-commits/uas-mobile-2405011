import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const SewaKostApp());
}

class SewaKostApp extends StatelessWidget {
  const SewaKostApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Katalog Sewa Kost',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

// ==================== MODEL DATA KOST ====================
class Kost {
  String id;
  String nama;
  String kategoriHarga;
  String deskripsi;
  String imagePath;

  Kost({
    required this.id,
    required this.nama,
    required this.kategoriHarga,
    required this.deskripsi,
    this.imagePath = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'nama': nama,
        'kategoriHarga': kategoriHarga,
        'deskripsi': deskripsi,
        'imagePath': imagePath,
      };

  factory Kost.fromMap(Map<String, dynamic> map) => Kost(
        id: map['id'] ?? '',
        nama: map['nama'] ?? '',
        kategoriHarga: map['kategoriHarga'] ?? '',
        deskripsi: map['deskripsi'] ?? '',
        imagePath: map['imagePath'] ?? '',
      );
}

// ==================== 1. HALAMAN LOGIN ====================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController(text: 'warda@mahasiswa.ac.id');
  final _passwordController = TextEditingController(text: '2405011');

  void _login() {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan Password wajib diisi!')),
      );
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainNavigationPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.teal.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.home_work_rounded,
                    size: 52, color: Colors.teal),
              ),
              const SizedBox(height: 16),
              const Text(
                'InfoKost Rokania',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _login,
                  child: const Text('Masuk', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Silakan langsung klik Masuk')),
                  );
                },
                child: const Text('Belum punya akun? Daftar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== NAVIGASI UTAMA & PENYIMPANAN LOKAL ====================
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;
  List<Kost> _daftarKost = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataString = prefs.getString('data_kost');
    if (dataString != null) {
      final List decoded = jsonDecode(dataString);
      setState(() {
        _daftarKost = decoded.map((e) => Kost.fromMap(e)).toList();
      });
    } else {
      // Data awal bawaan
      _daftarKost = [
        Kost(
          id: '1',
          nama: 'Kost Melati Putih',
          kategoriHarga: 'Putri • Rp 650.000 / bulan',
          deskripsi:
              'Lokasi dekat kampus Universitas Rokania, Rambah Samo. Fasilitas: Kasur, lemari, kipas angin, kamar mandi dalam, dan parkiran motor luas.',
        ),
        Kost(
          id: '2',
          nama: 'Kost Putra Mandiri',
          kategoriHarga: 'Putra • Rp 750.000 / bulan',
          deskripsi:
              'Bangunan baru bersih dan aman. Fasilitas: WiFi gratis, kasur springbed, meja belajar, dapur umum, dan bebas jam malam.',
        ),
        Kost(
          id: '3',
          nama: 'Kost Griya Asri VIP',
          kategoriHarga: 'Campur • Rp 1.200.000 / bulan',
          deskripsi:
              'Kamar ukuran 4x5 meter full furnish. Fasilitas: AC, WiFi kencang, kamar mandi dalam + shower, token listrik masing-masing.',
        ),
      ];
      _saveData();
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded =
        jsonEncode(_daftarKost.map((e) => e.toMap()).toList());
    await prefs.setString('data_kost', encoded);
  }

  void _tambahAtauEditKost(Kost kost, {bool isEdit = false}) {
    setState(() {
      if (isEdit) {
        final index = _daftarKost.indexWhere((element) => element.id == kost.id);
        if (index != -1) _daftarKost[index] = kost;
      } else {
        _daftarKost.add(kost);
      }
      _selectedIndex = 0;
    });
    _saveData();
  }

  void _hapusKost(String id) {
    setState(() {
      _daftarKost.removeWhere((element) => element.id == id);
    });
    _saveData();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      BerandaPage(
        daftarKost: _daftarKost,
        onEdit: (kost) => _tambahAtauEditKost(kost, isEdit: true),
        onDelete: _hapusKost,
      ),
      FormKostPage(
        onSave: (kost) => _tambahAtauEditKost(kost, isEdit: false),
      ),
      const ProfilPage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline), label: 'Tambah'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

// ==================== 2. HALAMAN BERANDA (DAFTAR DATA) ====================
class BerandaPage extends StatefulWidget {
  final List<Kost> daftarKost;
  final Function(Kost) onEdit;
  final Function(String) onDelete;

  const BerandaPage({
    super.key,
    required this.daftarKost,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  String _kataKunci = '';

  @override
  Widget build(BuildContext context) {
    final hasilFilter = widget.daftarKost
        .where((k) =>
            k.nama.toLowerCase().contains(_kataKunci.toLowerCase()) ||
            k.kategoriHarga.toLowerCase().contains(_kataKunci.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (val) => setState(() => _kataKunci = val),
              decoration: InputDecoration(
                hintText: 'Cari nama atau kategori kost...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          Expanded(
            child: hasilFilter.isEmpty
                ? const Center(child: Text('Data kost belum tersedia.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: hasilFilter.length,
                    itemBuilder: (context, index) {
                      final kost = hasilFilter[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: kost.imagePath.isNotEmpty &&
                                    File(kost.imagePath).existsSync()
                                ? Image.file(
                                    File(kost.imagePath),
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 60,
                                    height: 60,
                                    color: Colors.teal.shade50,
                                    child: const Icon(Icons.bedroom_parent,
                                        color: Colors.teal, size: 32),
                                  ),
                          ),
                          title: Text(
                            kost.nama,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(kost.kategoriHarga),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DetailKostPage(
                                  kost: kost,
                                  onEdit: widget.onEdit,
                                  onDelete: widget.onDelete,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ==================== 3. HALAMAN DETAIL DATA ====================
class DetailKostPage extends StatelessWidget {
  final Kost kost;
  final Function(Kost) onEdit;
  final Function(String) onDelete;

  const DetailKostPage({
    super.key,
    required this.kost,
    required this.onEdit,
    required this.onDelete,
  });

  void _konfirmasiHapus(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data Kost'),
        content: Text('Yakin ingin menghapus "${kost.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              onDelete(kost.id);
              Navigator.pop(ctx);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data kost berhasil dihapus')),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: kost.imagePath.isNotEmpty &&
                      File(kost.imagePath).existsSync()
                  ? Image.file(
                      File(kost.imagePath),
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: double.infinity,
                      height: 200,
                      color: Colors.teal.shade50,
                      child: const Icon(Icons.home_work,
                          size: 80, color: Colors.teal),
                    ),
            ),
            const SizedBox(height: 16),
            Text(
              kost.nama,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              kost.kategoriHarga,
              style: TextStyle(
                fontSize: 16,
                color: Colors.teal.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Divider(height: 24),
            const Text(
              'Deskripsi & Fasilitas:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  kost.deskripsi,
                  style: const TextStyle(fontSize: 15, height: 1.5),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FormKostPage(
                            kostEdit: kost,
                            onSave: (updatedKost) {
                              onEdit(updatedKost);
                              Navigator.pop(context);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Data kost diperbarui')),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.delete),
                    label: const Text('Hapus'),
                    onPressed: () => _konfirmasiHapus(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== 4. HALAMAN TAMBAH / EDIT DATA ====================
class FormKostPage extends StatefulWidget {
  final Kost? kostEdit;
  final Function(Kost) onSave;

  const FormKostPage({super.key, this.kostEdit, required this.onSave});

  @override
  State<FormKostPage> createState() => _FormKostPageState();
}

class _FormKostPageState extends State<FormKostPage> {
  final _namaController = TextEditingController();
  final _kategoriController = TextEditingController();
  final _deskripsiController = TextEditingController();
  String _imagePath = '';

  @override
  void initState() {
    super.initState();
    if (widget.kostEdit != null) {
      _namaController.text = widget.kostEdit!.nama;
      _kategoriController.text = widget.kostEdit!.kategoriHarga;
      _deskripsiController.text = widget.kostEdit!.deskripsi;
      _imagePath = widget.kostEdit!.imagePath;
    }
  }

  Future<void> _pilihGambar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imagePath = picked.path);
    }
  }

  void _simpan() {
    if (_namaController.text.isEmpty ||
        _kategoriController.text.isEmpty ||
        _deskripsiController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua kolom wajib diisi!')),
      );
      return;
    }

    final kostBaru = Kost(
      id: widget.kostEdit?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      nama: _namaController.text,
      kategoriHarga: _kategoriController.text,
      deskripsi: _deskripsiController.text,
      imagePath: _imagePath,
    );

    widget.onSave(kostBaru);
    if (widget.kostEdit == null) {
      _namaController.clear();
      _kategoriController.clear();
      _deskripsiController.clear();
      setState(() => _imagePath = '');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data kost berhasil ditambahkan!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.kostEdit != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Data' : 'Tambah Data'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pilihGambar,
              child: Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: _imagePath.isNotEmpty && File(_imagePath).existsSync()
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(File(_imagePath), fit: BoxFit.cover),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Pilih Gambar Kamar Kost'),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Kost',
                hintText: 'Contoh: Kost Melati Indah',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _kategoriController,
              decoration: const InputDecoration(
                labelText: 'Kategori / Harga',
                hintText: 'Contoh: Putri • Rp 700.000 / bulan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _deskripsiController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Deskripsi & Fasilitas',
                hintText: 'Tuliskan alamat lengkap dan fasilitas kamar...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
                onPressed: _simpan,
                child: const Text('Simpan', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== 5. HALAMAN PROFIL ====================
class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 48,
              backgroundColor: Colors.teal,
              child: Icon(Icons.person, size: 54, color: Colors.white),
            ),
            const SizedBox(height: 12),
            const Text(
              'Wardayanti',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Text(
              '2405011 • Ilmu Komputer',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit Profil'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Tentang Aplikasi'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'InfoKost Rokania',
                  applicationVersion: '1.0.0',
                  children: const [
                    Text(
                        'Aplikasi Katalog Sewa Kost untuk UAS Pemrograman Mobile.'),
                  ],
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Pengaturan'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                    (route) => false,
                  );
                },
                child: const Text('Keluar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}