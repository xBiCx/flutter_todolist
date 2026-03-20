// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:uuid/uuid.dart';
import '../models/todo.dart';
import '../services/todo_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  List<Todo> _todos = [];
  late TabController _tabController;
  bool _isLoading = true;

  // สีหลักของแอป
  static const Color _primary = Color(0xFF6C63FF);
  static const Color _accent = Color(0xFFFF6584);
  static const Color _bg = Color(0xFFF7F8FC);
  static const Color _card = Colors.white;
  static const Color _textDark = Color(0xFF2D2D3A);
  static const Color _textLight = Color(0xFF9E9EAD);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTodos();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTodos() async {
    final todos = await TodoService.loadTodos();
    setState(() {
      _todos = todos;
      _isLoading = false;
    });
  }

  Future<void> _saveTodos() async {
    await TodoService.saveTodos(_todos);
  }

  List<Todo> get _pendingTodos =>
      _todos.where((t) => !t.isDone).toList();

  List<Todo> get _doneTodos =>
      _todos.where((t) => t.isDone).toList();

  // เพิ่มหรือแก้ไข Todo
  void _showTodoDialog({Todo? todo}) {
    final titleController = TextEditingController(text: todo?.title ?? '');
    final noteController = TextEditingController(text: todo?.note ?? '');
    final isEditing = todo != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isEditing ? 'แก้ไขงาน' : 'เพิ่มงานใหม่',
                style: GoogleFonts.notoSansThai(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 20),
              // ช่องกรอกชื่องาน
              TextField(
                controller: titleController,
                autofocus: true,
                style: GoogleFonts.notoSansThai(color: _textDark),
                decoration: InputDecoration(
                  hintText: 'ชื่องาน *',
                  hintStyle: GoogleFonts.notoSansThai(color: _textLight),
                  filled: true,
                  fillColor: _bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: _primary, width: 2),
                  ),
                  prefixIcon:
                      const Icon(Icons.task_alt, color: _primary),
                ),
              ),
              const SizedBox(height: 12),
              // ช่องกรอกหมายเหตุ
              TextField(
                controller: noteController,
                style: GoogleFonts.notoSansThai(color: _textDark),
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'หมายเหตุ (ไม่บังคับ)',
                  hintStyle: GoogleFonts.notoSansThai(color: _textLight),
                  filled: true,
                  fillColor: _bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: _primary, width: 2),
                  ),
                  prefixIcon:
                      const Icon(Icons.notes, color: _primary),
                ),
              ),
              const SizedBox(height: 20),
              // ปุ่มบันทึก
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    if (title.isEmpty) return;
                    setState(() {
                      if (isEditing) {
                        final index =
                            _todos.indexWhere((t) => t.id == todo.id);
                        if (index != -1) {
                          _todos[index] = todo.copyWith(
                            title: title,
                            note: noteController.text.trim(),
                          );
                        }
                      } else {
                        _todos.insert(
                          0,
                          Todo(
                            id: const Uuid().v4(),
                            title: title,
                            note: noteController.text.trim(),
                            createdAt: DateTime.now(),
                          ),
                        );
                      }
                    });
                    _saveTodos();
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isEditing ? 'บันทึกการแก้ไข' : 'เพิ่มงาน',
                    style: GoogleFonts.notoSansThai(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Toggle สถานะเสร็จ/ไม่เสร็จ
  void _toggleTodo(String id) {
    setState(() {
      final index = _todos.indexWhere((t) => t.id == id);
      if (index != -1) {
        _todos[index] =
            _todos[index].copyWith(isDone: !_todos[index].isDone);
      }
    });
    _saveTodos();
  }

  // ลบ Todo
  void _deleteTodo(String id) {
    setState(() {
      _todos.removeWhere((t) => t.id == id);
    });
    _saveTodos();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ลบงานแล้ว',
            style: GoogleFonts.notoSansThai()),
        backgroundColor: _accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _card,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.checklist_rounded,
                  color: _primary, size: 22),
            ),
            const SizedBox(width: 10),
            Text(
              'My Todolist ของผมครับอาจารย์',
              style: GoogleFonts.poppins(
                color: _textDark,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _buildStatsChip(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: _primary,
          unselectedLabelColor: _textLight,
          indicatorColor: _primary,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.notoSansThai(fontWeight: FontWeight.w600),
          tabs: [
            Tab(text: 'ค้างอยู่ (${_pendingTodos.length})'),
            Tab(text: 'เสร็จแล้ว (${_doneTodos.length})'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _primary))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildTodoList(_pendingTodos, isPending: true),
                _buildTodoList(_doneTodos, isPending: false),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTodoDialog(),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('เพิ่มงาน',
            style: GoogleFonts.notoSansThai(fontWeight: FontWeight.w600)),
        elevation: 4,
      ),
    );
  }

  Widget _buildStatsChip() {
    final total = _todos.length;
    final done = _doneTodos.length;
    final percent = total == 0 ? 0 : (done / total * 100).round();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$percent%',
        style: GoogleFonts.poppins(
          color: _primary,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildTodoList(List<Todo> todos, {required bool isPending}) {
    if (todos.isEmpty) {
      return _buildEmptyState(isPending);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: todos.length,
      itemBuilder: (ctx, i) => _buildTodoCard(todos[i], isPending),
    );
  }

  Widget _buildEmptyState(bool isPending) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isPending ? Icons.playlist_add_check_rounded : Icons.celebration_rounded,
            size: 72,
            color: _textLight.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            isPending ? 'ไม่มีงานค้างอยู่ 🎉' : 'ยังไม่มีงานที่เสร็จ',
            style: GoogleFonts.notoSansThai(
              color: _textLight,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isPending ? 'กดปุ่ม + เพื่อเพิ่มงานใหม่' : 'ไปกดติ๊กงานที่เสร็จแล้วได้เลย!',
            style: GoogleFonts.notoSansThai(
              color: _textLight.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoCard(Todo todo, bool isPending) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Slidable(
        key: ValueKey(todo.id),
        // ปัดซ้าย: ลบ
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.22,
          children: [
            SlidableAction(
              onPressed: (_) => _deleteTodo(todo.id),
              backgroundColor: _accent,
              foregroundColor: Colors.white,
              icon: Icons.delete_outline_rounded,
              borderRadius: BorderRadius.circular(16),
            ),
          ],
        ),
        // ปัดขวา: แก้ไข
        startActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.22,
          children: [
            SlidableAction(
              onPressed: (_) => _showTodoDialog(todo: todo),
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              icon: Icons.edit_outlined,
              borderRadius: BorderRadius.circular(16),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: GestureDetector(
              onTap: () => _toggleTodo(todo.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: todo.isDone ? _primary : Colors.transparent,
                  border: Border.all(
                    color: todo.isDone ? _primary : _textLight,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: todo.isDone
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 18)
                    : null,
              ),
            ),
            title: Text(
              todo.title,
              style: GoogleFonts.notoSansThai(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: todo.isDone ? _textLight : _textDark,
                decoration: todo.isDone
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                decorationColor: _textLight,
              ),
            ),
            subtitle: todo.note.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      todo.note,
                      style: GoogleFonts.notoSansThai(
                        fontSize: 12,
                        color: _textLight,
                        decoration: todo.isDone
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        decorationColor: _textLight,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                : null,
            trailing: IconButton(
              icon: const Icon(Icons.edit_outlined,
                  size: 18, color: _textLight),
              onPressed: () => _showTodoDialog(todo: todo),
            ),
          ),
        ),
      ),
    );
  }
}
