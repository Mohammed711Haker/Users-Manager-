import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'main.dart'; // ضروري ليتعرف على UserModel

class DbHelper {
  static Database? _db;

  // دالة التأكد من فتح قاعدة البيانات
  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  // إنشاء ملف قاعدة البيانات في ذاكرة الهاتف
  Future<Database> initDb() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'user_data.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  // إنشاء الجدول عند تشغيل القاعدة لأول مرة
  _onCreate(Database db, int version) async {
    await db.execute(
      'CREATE TABLE users (id INTEGER PRIMARY KEY AUTOINCREMENT, nama TEXT, umur INTEGER)',
    );
  }

  // --- العمليات (CRUD) ---

  // 1. حفظ مستخدم جديد
  Future<int> saveUser(UserModel user) async {
    var dbClient = await db;
    // إضافة conflictAlgorithm تمنع توقف التطبيق في حال تكرار الـ ID بالخطأ
    return await dbClient.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // 2. جلب قائمة المستخدمين
  Future<List<UserModel>> getUsers() async {
    final Database dbClient = await db;
    // جلب البيانات مرتبة من الأحدث إلى الأقدم (اختياري لكنه أفضل للمستخدم)
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'users',
      orderBy: 'id DESC',
    );

    // تحويل القائمة من Map إلى List of UserModel باستخدام الدالة التي أنشأناها
    return List.generate(maps.length, (i) {
      return UserModel.fromMap(maps[i]);
    });
  }

  // 3. تحديث بيانات مستخدم
  Future<int> updateUser(UserModel user) async {
    var dbClient = await db;
    return await dbClient.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      // نستخدم الـ ID الموجود داخل كائن المستخدم لضمان تحديث الشخص الصحيح
      whereArgs: [user.id],
    );
  }

  // 4. حذف مستخدم
  Future<int> deleteUser(int id) async {
    var dbClient = await db;
    return await dbClient.delete('users', where: 'id = ?', whereArgs: [id]);
  }
}
