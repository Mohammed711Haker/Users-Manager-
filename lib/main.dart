import 'package:flutter/material.dart';
import 'db_helper.dart';

// نموذج البيانات (User Model)
class UserModel {
  int? id;
  String nama;
  int umur;

  UserModel({this.id, required this.nama, required this.umur});

  // 1. تحويل من "كائن" إلى "Map" (لإرساله لقاعدة البيانات)
  // تسمى في الفيديو toJSON
  Map<String, dynamic> toMap() {
    return {'id': id, 'nama': nama, 'umur': umur};
  }

  // 2. تحويل من "Map" إلى "كائن" (عند جلب البيانات من القاعدة)
  // تسمى في الفيديو fromJSON
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(id: map['id'], nama: map['nama'], umur: map['umur']);
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تطبيق إدارة المستخدمين',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const UserListPage(),
    );
  }
}

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  DbHelper dbHelper = DbHelper();
  List<UserModel> userList = [];
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadUsers(); // جلب البيانات عند تشغيل التطبيق
  }

  // جلب البيانات من قاعدة البيانات
  void loadUsers() async {
    List<UserModel> data = await dbHelper.getUsers();
    setState(() {
      userList = data;
    });
  }

  // حذف المستخدم من القاعدة
  void deleteUser(int id) async {
    await dbHelper.deleteUser(id);
    loadUsers();
  }

  // إظهار مربع تأكيد الحذف
  void confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("تأكيد الحذف"),
        content: const Text("هل أنت متأكد من حذف هذا المستخدم؟"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () {
              deleteUser(id);
              Navigator.pop(context);
            },
            child: const Text("حذف", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // إظهار نموذج الإضافة أو التعديل
  void showUserForm(int? id) {
    if (id != null) {
      final existingUser = userList.firstWhere((element) => element.id == id);
      nameController.text = existingUser.nama;
      ageController.text = existingUser.umur.toString();
    } else {
      nameController.clear();
      ageController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'الاسم'),
            ),
            TextField(
              controller: ageController,
              decoration: const InputDecoration(labelText: 'العمر'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                // التحقق من أن الحقول ليست فارغة
                if (nameController.text.isEmpty || ageController.text.isEmpty) {
                  return;
                }

                if (id == null) {
                  // إضافة مستخدم جديد
                  await dbHelper.saveUser(
                    UserModel(
                      nama: nameController.text,
                      umur: int.parse(ageController.text),
                    ),
                  );
                } else {
                  // تحديث مستخدم موجود
                  await dbHelper.updateUser(
                    UserModel(
                      id: id,
                      nama: nameController.text,
                      umur: int.parse(ageController.text),
                    ),
                  );
                }

                // الخطوات السحرية التي تجعل التطبيق يعمل بسلاسة:
                loadUsers(); // 1. تحديث القائمة على الشاشة
                Navigator.pop(
                  context,
                ); // 2. إغلاق النافذة المنبثقة (الـ BottomSheet)

                // تنظيف الحقول للمرة القادمة
                nameController.clear();
                ageController.clear();
              },
              child: Text(id == null ? 'إضافة مستخدم' : 'تحديث البيانات'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("إدارة قاعدة البيانات (SQLite)"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: userList.isEmpty
          ? const Center(child: Text("لا توجد بيانات مخزنة حالياً"))
          : ListView.builder(
              itemCount: userList.length,
              itemBuilder: (context, index) {
                final user = userList[index];
                return ListTile(
                  title: Text(user.nama),
                  subtitle: Text("العمر: ${user.umur}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => showUserForm(user.id),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => confirmDelete(user.id!),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showUserForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}
