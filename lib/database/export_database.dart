import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class DebugDatabasePage extends StatelessWidget {
  const DebugDatabasePage({super.key});

  // Ambil semua tabel
  Future<List<String>> getTables() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"
    );

    return result.map((e) => e['name'] as String).toList();
  }

  // Ambil data per tabel
  Future<List<Map<String, dynamic>>> getTableData(String tableName) async {
    final db = await DatabaseHelper.instance.database;
    return await db.query(tableName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Debug Database")),
      body: FutureBuilder<List<String>>(
        future: getTables(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Tidak ada tabel"));
          }

          final tables = snapshot.data!;

          return ListView.builder(
            itemCount: tables.length,
            itemBuilder: (context, index) {
              final tableName = tables[index];

              return ExpansionTile(
                title: Text(
                  tableName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                children: [
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: getTableData(tableName),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text("Tidak ada data"),
                        );
                      }

                      final rows = snapshot.data!;

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: rows.length,
                        itemBuilder: (context, i) {
                          final row = rows[i];

                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            child: ListTile(
                              title: Text(row.values.first.toString()),
                              subtitle: Text(row.toString()),
                            ),
                          );
                        },
                      );
                    },
                  )
                ],
              );
            },
          );
        },
      ),
    );
  }
}
