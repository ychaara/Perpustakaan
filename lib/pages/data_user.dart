import 'package:flutter/material.dart';
import '../model/user.dart';
import '../services/sc_user.dart';

//halamn admin untuk mengelola data user/anggota
class KelolaAnggotaPage extends StatefulWidget {
  const KelolaAnggotaPage({super.key});

  @override
  State<KelolaAnggotaPage> createState() => _KelolaAnggotaPageState();
}

class _KelolaAnggotaPageState extends State<KelolaAnggotaPage> {
  final UserService userService = UserService();
  List<User> anggotaList = [];
  List<User> filteredList = [];
  TextEditingController searchController = TextEditingController();

  String sortBy = 'nis_asc';

  @override
  void initState() {
    super.initState();
    loadAnggota();
  }

  Future<void> loadAnggota() async {
    final data = await userService.getAllUser();
    anggotaList = data;
    applySorting();
    filteredList = anggotaList;
    setState(() {});
  }

  int nisToInt(String nis) => int.tryParse(nis) ?? 0;

  void applySorting() {
    switch (sortBy) {
      case 'nis_asc':
        anggotaList.sort((a, b) => nisToInt(a.nis).compareTo(nisToInt(b.nis)));
        break;
      case 'nis_desc':
        anggotaList.sort((a, b) => nisToInt(b.nis).compareTo(nisToInt(a.nis)));
        break;
      case 'nama_asc':
        anggotaList.sort((a, b) => a.nama.compareTo(b.nama));
        break;
      case 'nama_desc':
        anggotaList.sort((a, b) => b.nama.compareTo(a.nama));
        break;
      case 'username':
        anggotaList.sort((a, b) => a.username.compareTo(b.username));
        break;
      case 'terbaru':
        anggotaList.sort((a, b) => b.id!.compareTo(a.id!));
        break;
    }

    searchAnggota(searchController.text);
  }

  void searchAnggota(String query) {
    if (query.isEmpty) {
      filteredList = anggotaList;
    } else {
      filteredList = anggotaList.where((user) {
        final q = query.toLowerCase();
        return user.nis.toLowerCase().contains(q) ||
            user.nama.toLowerCase().contains(q) ||
            user.username.toLowerCase().contains(q);
      }).toList();
    }
    setState(() {});
  }

  void showForm({User? user}) {
    final nisC = TextEditingController(text: user?.nis ?? '');
    final namaC = TextEditingController(text: user?.nama ?? '');
    final usernameC = TextEditingController(text: user?.username ?? '');
    final passwordC = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(user == null ? 'Tambah Anggota' : 'Edit Anggota'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nisC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'NIS'),
              ),
              TextField(
                controller: namaC,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
              ),
              TextField(
                controller: usernameC,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              TextField(
                controller: passwordC,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: user == null
                      ? 'Password'
                      : 'Password Baru (opsional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nisC.text.isEmpty ||
                  namaC.text.isEmpty ||
                  usernameC.text.isEmpty ||
                  (user == null && passwordC.text.isEmpty)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Semua field wajib diisi'),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }
              final newUser = User(
                id: user?.id,
                nis: nisC.text,
                nama: namaC.text,
                username: usernameC.text,
                password: passwordC.text.isEmpty && user != null
                    ? user.password
                    : passwordC.text,
                isAdmin: 0,
              );
              if (user == null) {
                await userService.insertUser(newUser);
              } else {
                await userService.updateUser(newUser);
              }
              Navigator.pop(context);
              loadAnggota();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void deleteAnggota(int id) async {
    await userService.deleteUser(id);
    loadAnggota();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kelola Anggota',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFFC10000),
        centerTitle: true,
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: sortBy,
              icon: const Icon(Icons.sort, color: Colors.white),
              dropdownColor: Colors.white,
              onChanged: (value) {
                setState(() {
                  sortBy = value!;
                  applySorting();
                });
              },
              items: const [
                DropdownMenuItem(value: 'nis_asc', child: Text('NIS Terkecil')),
                DropdownMenuItem(
                  value: 'nis_desc',
                  child: Text('NIS Terbesar'),
                ),
                DropdownMenuItem(value: 'nama_asc', child: Text('Nama A–Z')),
                DropdownMenuItem(value: 'nama_desc', child: Text('Nama Z–A')),
                DropdownMenuItem(value: 'username', child: Text('Username')),
                DropdownMenuItem(value: 'terbaru', child: Text('Terbaru')),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: searchController,
              onChanged: searchAnggota,
              decoration: InputDecoration(
                hintText: 'Cari NIS, Nama, atau Username...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          searchAnggota('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(
            child: filteredList.isEmpty
                ? const Center(child: Text('Data tidak ditemukan'))
                : ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (_, i) {
                      final user = filteredList[i];
                      return Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              // AVATAR
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.green,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.nama,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "NIS: ${user.nis}",
                                      style: TextStyle(color: Colors.grey[700]),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.account_circle,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(user.username),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                    onPressed: () => showForm(user: user),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => deleteAnggota(user.id!),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
