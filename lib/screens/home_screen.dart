import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/storage_service.dart';
import 'detail_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> notes = [];
  List<Note> filteredNotes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  void loadNotes() async {
    notes = await StorageService.getNotes();
    setState(() {
      filteredNotes = notes;
    });
  }

  void search(String keyword) {
    final result = notes
        .where(
          (note) => note.title.toLowerCase().contains(keyword.toLowerCase()),
        )
        .toList();

    setState(() {
      filteredNotes = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Note - Trần Thị Minh Thư - 2351160556"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              onChanged: search,
              decoration: InputDecoration(
                hintText: "Tìm theo tiêu đề...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade200,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: filteredNotes.isEmpty
                ? const Center(child: Text("Bạn chưa có ghi chú nào!"))
                : GridView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: filteredNotes.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.6,
                        ),
                    itemBuilder: (context, index) {
                      final note = filteredNotes[index];

                      return Dismissible(
                        key: Key(note.id),
                        direction: DismissDirection.endToStart,

                        // 🔥 nền đỏ khi vuốt
                        background: Container(
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 15),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),

                        // 🔥 confirm xoá
                        confirmDismiss: (_) async {
                          return await showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text("Xóa"),
                              content: const Text("Bạn chắc chưa?"),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text("Hủy"),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text("OK"),
                                ),
                              ],
                            ),
                          );
                        },

                        // 🔥 xử lý xoá
                        onDismissed: (_) async {
                          notes.remove(note);
                          await StorageService.saveNotes(notes);
                          loadNotes();
                        },

                        child: GestureDetector(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailScreen(note: note),
                              ),
                            );
                            loadNotes();
                          },
                          child: Card(
                            color: index % 2 == 0
                                ? Colors.blue.shade100
                                : Colors.amber.shade100,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 3,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          note.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          note.content,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        const Spacer(),
                                        Text(
                                          DateFormat(
                                            'dd/MM/yyyy HH:mm',
                                          ).format(note.createdAt),
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DetailScreen()),
          );
          loadNotes();
        },
        label: const Text("Thêm mới"),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
