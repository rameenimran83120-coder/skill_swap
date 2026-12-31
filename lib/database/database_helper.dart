import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const _dbName = 'skill_swap_local_v4.db';
  static const _dbVersion = 2;
  static const _sessionUserIdKey = 'logged_in_user_id_v4';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute("ALTER TABLE users ADD COLUMN security_question TEXT NOT NULL DEFAULT 'What is your recovery code?'");
          await db.execute("ALTER TABLE users ADD COLUMN security_answer TEXT NOT NULL DEFAULT ''");
          await db.execute('ALTER TABLE notifications ADD COLUMN request_id INTEGER');
          await db.execute('CREATE TABLE IF NOT EXISTS ratings (id INTEGER PRIMARY KEY AUTOINCREMENT, request_id INTEGER NOT NULL, reviewer_id INTEGER NOT NULL, reviewee_id INTEGER NOT NULL, rating INTEGER NOT NULL, comment TEXT NOT NULL DEFAULT \'\', UNIQUE(request_id, reviewer_id))');
          await db.execute('CREATE TABLE IF NOT EXISTS user_reports (id INTEGER PRIMARY KEY AUTOINCREMENT, reporter_id INTEGER NOT NULL, reported_id INTEGER NOT NULL, reason TEXT NOT NULL, created_at TEXT NOT NULL)');
          await db.execute('CREATE TABLE IF NOT EXISTS user_blocks (id INTEGER PRIMARY KEY AUTOINCREMENT, blocker_id INTEGER NOT NULL, blocked_id INTEGER NOT NULL, UNIQUE(blocker_id, blocked_id))');
        }
      },
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        department TEXT NOT NULL,
        semester TEXT NOT NULL,
        bio TEXT NOT NULL DEFAULT '',
        offer_details TEXT NOT NULL DEFAULT '',
        need_details TEXT NOT NULL DEFAULT '',
        availability TEXT NOT NULL,
        teach TEXT NOT NULL,
        learn TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        profile_image_path TEXT NOT NULL DEFAULT '',
        security_question TEXT NOT NULL DEFAULT 'What is your recovery code?',
        security_answer TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE swap_requests (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sender_id INTEGER NOT NULL,
        receiver_id INTEGER NOT NULL,
        teach_skill TEXT NOT NULL,
        learn_skill TEXT NOT NULL,
        preferred_time TEXT NOT NULL,
        message TEXT NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL,
        FOREIGN KEY (sender_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (receiver_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE chat_messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        request_id INTEGER NOT NULL,
        sender_id INTEGER NOT NULL,
        text TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (request_id) REFERENCES swap_requests (id) ON DELETE CASCADE,
        FOREIGN KEY (sender_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        text TEXT NOT NULL,
        time TEXT NOT NULL,
        type TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        request_id INTEGER,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE TABLE ratings (id INTEGER PRIMARY KEY AUTOINCREMENT, request_id INTEGER NOT NULL, reviewer_id INTEGER NOT NULL, reviewee_id INTEGER NOT NULL, rating INTEGER NOT NULL, comment TEXT NOT NULL DEFAULT \'\', UNIQUE(request_id, reviewer_id))');
    await db.execute('CREATE TABLE user_reports (id INTEGER PRIMARY KEY AUTOINCREMENT, reporter_id INTEGER NOT NULL, reported_id INTEGER NOT NULL, reason TEXT NOT NULL, created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE user_blocks (id INTEGER PRIMARY KEY AUTOINCREMENT, blocker_id INTEGER NOT NULL, blocked_id INTEGER NOT NULL, UNIQUE(blocker_id, blocked_id))');
  }

  /// Copies a picked image into the app's permanent documents folder so it persists across restarts.
  Future<String?> persistProfileImage(String sourcePath) async {
    try {
      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) return null;

      final appDir = await getApplicationDocumentsDirectory();
      final avatarsDir = Directory(join(appDir.path, 'avatars'));
      if (!await avatarsDir.exists()) {
        await avatarsDir.create(recursive: true);
      }

      final ext = extension(sourcePath).isNotEmpty ? extension(sourcePath) : '.jpg';
      final fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}$ext';
      final destPath = join(avatarsDir.path, fileName);

      final copied = await sourceFile.copy(destPath);
      return copied.path;
    } catch (_) {
      return null;
    }
  }

  // ==================== AUTH & SESSION ====================

  Future<Student?> registerStudent(Student student) async {
    final db = await database;
    final normalizedEmail = student.email.trim().toLowerCase();

    final existing = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [normalizedEmail],
    );
    if (existing.isNotEmpty) {
      return null;
    }

    final id = await db.insert('users', student.toMap());
    return student.copyWith(id: id, email: normalizedEmail);
  }

  Future<Student?> loginStudent(String email, String password) async {
    final db = await database;
    final normalizedEmail = email.trim().toLowerCase();

    final rows = await db.query(
      'users',
      where: 'LOWER(email) = ? AND password = ?',
      whereArgs: [normalizedEmail, password],
    );
    if (rows.isEmpty) return null;

    final user = Student.fromMap(rows.first);
    if (user.id != null) {
      await saveSessionUserId(user.id!);
    }
    return user;
  }

  Future<void> saveSessionUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionUserIdKey, userId);
  }

  Future<Student?> getLoggedInStudent() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_sessionUserIdKey);
    if (userId == null) return null;
    return getStudentById(userId);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionUserIdKey);
  }

  // ==================== STUDENTS / PROFILES ====================

  Future<Student?> getStudentById(int id) async {
    final db = await database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Student.fromMap(rows.first);
  }

  Future<List<Student>> getOtherStudents(int currentUserId) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'id != ?',
      whereArgs: [currentUserId],
      orderBy: 'id DESC',
    );
    final blocked = await db.query('user_blocks', columns: ['blocked_id'], where: 'blocker_id = ?', whereArgs: [currentUserId]);
    final blockedIds = blocked.map((r) => r['blocked_id'] as int).toSet();
    return rows.map((r) => Student.fromMap(r)).where((u) => !blockedIds.contains(u.id)).toList();
  }

  Future<void> updateStudentProfile(Student student) async {
    if (student.id == null) return;
    final db = await database;
    final previous = await getStudentById(student.id!);
    await db.update('users', student.toMap(), where: 'id = ?', whereArgs: [student.id]);
    if (previous?.profileImagePath != null && previous!.profileImagePath != student.profileImagePath) {
      final oldFile = File(previous.profileImagePath!);
      if (await oldFile.exists()) await oldFile.delete();
    }
  }

  // ==================== SWAP REQUESTS & CHAT ====================

  String _formattedNow() {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final d = DateTime.now();
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  String _formattedTimestamp() {
    final d = DateTime.now();
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final min = d.minute.toString().padLeft(2, '0');
    final period = d.hour >= 12 ? 'PM' : 'AM';
    return '${_formattedNow()} • $hour:$min $period';
  }

  Future<SwapRequest?> createSwapRequest({
    required Student sender,
    required Student receiver,
    required String teachSkill,
    required String learnSkill,
    required String preferredTime,
    required String message,
  }) async {
    if (sender.id == null || receiver.id == null) return null;
    final db = await database;
    final dateStr = _formattedNow();
    final cleanMsg = message.trim();

    final requestId = await db.insert('swap_requests', {
      'sender_id': sender.id,
      'receiver_id': receiver.id,
      'teach_skill': teachSkill,
      'learn_skill': learnSkill,
      'preferred_time': preferredTime,
      'message': cleanMsg,
      'date': dateStr,
      'status': 'Pending',
    });

    final starterText = cleanMsg.isNotEmpty
        ? cleanMsg
        : 'Hi ${receiver.name.split(' ').first}! I would like to teach $teachSkill and learn $learnSkill ($preferredTime).';

    await db.insert('chat_messages', {
      'request_id': requestId,
      'sender_id': sender.id,
      'text': starterText,
      'timestamp': _formattedTimestamp(),
    });

    await db.insert('notifications', {
      'user_id': receiver.id,
      'text':
          '${sender.name} sent you a skill swap request ($teachSkill ↔ $learnSkill).',
      'time': _formattedTimestamp(),
      'type': 'request',
      'is_read': 0,
      'request_id': requestId,
    });

    return SwapRequest(
      id: requestId,
      senderId: sender.id!,
      receiverId: receiver.id!,
      teachSkill: teachSkill,
      learnSkill: learnSkill,
      preferredTime: preferredTime,
      message: cleanMsg,
      date: dateStr,
      status: 'Pending',
      otherStudent: receiver,
      isReceived: false,
      messageCount: 1,
    );
  }

  Future<List<SwapRequest>> getRequestsForUser(int currentUserId) async {
    final db = await database;
    final rows = await db.query(
      'swap_requests',
      where: 'sender_id = ? OR receiver_id = ?',
      whereArgs: [currentUserId, currentUserId],
      orderBy: 'id DESC',
    );

    final List<SwapRequest> list = [];
    for (final row in rows) {
      final reqId = row['id'] as int;
      final senderId = row['sender_id'] as int;
      final receiverId = row['receiver_id'] as int;
      final otherId = senderId == currentUserId ? receiverId : senderId;
      final otherUser = await getStudentById(otherId);

      final countRes = await db.rawQuery(
        'SELECT COUNT(*) as cnt FROM chat_messages WHERE request_id = ?',
        [reqId],
      );
      final msgCount = Sqflite.firstIntValue(countRes) ?? 0;

      list.add(SwapRequest.fromMap(
        row,
        currentUserId: currentUserId,
        otherStudent: otherUser,
        messageCount: msgCount,
      ));
    }
    return list;
  }

  Future<void> updateRequestStatus({
    required SwapRequest request,
    required Student actor,
    required String newStatus,
  }) async {
    if (request.id == null || actor.id == null) return;
    final db = await database;

    await db.update(
      'swap_requests',
      {'status': newStatus},
      where: 'id = ?',
      whereArgs: [request.id],
    );

    final targetUserId =
        request.senderId == actor.id ? request.receiverId : request.senderId;

    String notifText;
    String notifType;
    if (newStatus == 'Accepted') {
      notifText = '${actor.name} accepted your skill swap request!';
      notifType = 'accepted';
    } else if (newStatus == 'Rejected') {
      notifText = '${actor.name} declined your skill swap request.';
      notifType = 'rejected';
    } else {
      notifText =
          'Skill swap with ${actor.name} (${request.teachSkill} ↔ ${request.learnSkill}) marked Completed.';
      notifType = 'completed';
    }

    await db.insert('notifications', {
      'user_id': targetUserId,
      'text': notifText,
      'time': _formattedTimestamp(),
      'type': notifType,
      'is_read': 0,
      'request_id': request.id,
    });
  }

  Future<List<ChatMessage>> getChatMessages(int requestId) async {
    final db = await database;
    final rows = await db.query(
      'chat_messages',
      where: 'request_id = ?',
      whereArgs: [requestId],
      orderBy: 'id ASC',
    );
    return rows.map((r) => ChatMessage.fromMap(r)).toList();
  }

  Future<void> sendChatMessage({
    required SwapRequest request,
    required Student sender,
    required String text,
  }) async {
    final cleanText = text.trim();
    if (request.id == null || sender.id == null || cleanText.isEmpty || request.status == 'Rejected' || request.status == 'Completed' || request.status == 'Cancelled') return;

    final db = await database;
    await db.insert('chat_messages', {
      'request_id': request.id,
      'sender_id': sender.id,
      'text': cleanText,
      'timestamp': _formattedTimestamp(),
    });

    final recipientId =
        request.senderId == sender.id ? request.receiverId : request.senderId;

    final pendingNotice = await db.query('notifications', where: 'user_id = ? AND request_id = ? AND type = ? AND is_read = 0', whereArgs: [recipientId, request.id, 'chat'], limit: 1);
    if (pendingNotice.isEmpty) {
      await db.insert('notifications', {'user_id': recipientId, 'text': 'New message from ${sender.name}.', 'time': _formattedTimestamp(), 'type': 'chat', 'is_read': 0, 'request_id': request.id});
    }
  }

  Future<bool> cancelPendingRequest(SwapRequest request, Student actor) async {
    if (request.id == null || request.senderId != actor.id || request.status != 'Pending') return false;
    final db = await database;
    await db.update('swap_requests', {'status': 'Cancelled'}, where: 'id = ?', whereArgs: [request.id]);
    await db.insert('notifications', {'user_id': request.receiverId, 'text': '${actor.name} cancelled the swap request.', 'time': _formattedTimestamp(), 'type': 'cancelled', 'is_read': 0, 'request_id': request.id});
    return true;
  }

  Future<bool> changePassword(int userId, String oldPassword, String newPassword) async {
    final db = await database;
    final rows = await db.query('users', where: 'id = ? AND password = ?', whereArgs: [userId, oldPassword]);
    if (rows.isEmpty) return false;
    await db.update('users', {'password': newPassword}, where: 'id = ?', whereArgs: [userId]);
    return true;
  }

  Future<void> setRecoveryAnswer(int userId, String answer) async {
    final db = await database;
    await db.update('users', {'security_answer': answer.trim()}, where: 'id = ?', whereArgs: [userId]);
  }

  Future<bool> resetPasswordLocally(String email, String recoveryAnswer, String newPassword) async {
    final db = await database;
    final rows = await db.query('users', where: 'LOWER(email) = ? AND LOWER(security_answer) = ?', whereArgs: [email.trim().toLowerCase(), recoveryAnswer.trim().toLowerCase()]);
    if (rows.isEmpty) return false;
    await db.update('users', {'password': newPassword}, where: 'id = ?', whereArgs: [rows.first['id']]);
    return true;
  }

  Future<void> deleteAccount(int userId) async {
    final db = await database;
    final user = await getStudentById(userId);
    await db.delete('ratings', where: 'reviewer_id = ? OR reviewee_id = ?', whereArgs: [userId, userId]);
    await db.delete('user_reports', where: 'reporter_id = ? OR reported_id = ?', whereArgs: [userId, userId]);
    await db.delete('user_blocks', where: 'blocker_id = ? OR blocked_id = ?', whereArgs: [userId, userId]);
    await db.delete('users', where: 'id = ?', whereArgs: [userId]);
    if (user?.profileImagePath != null) { final f = File(user!.profileImagePath!); if (await f.exists()) await f.delete(); }
    await logout();
  }

  Future<void> clearNotifications(int userId) async {
    final db = await database;
    await db.delete('notifications', where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<void> blockStudent(int blockerId, int blockedId) async {
    final db = await database;
    await db.insert('user_blocks', {'blocker_id': blockerId, 'blocked_id': blockedId}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> reportStudent(int reporterId, int reportedId, String reason) async {
    final db = await database;
    await db.insert('user_reports', {'reporter_id': reporterId, 'reported_id': reportedId, 'reason': reason.trim(), 'created_at': _formattedTimestamp()});
  }

  Future<void> submitRating({required int requestId, required int reviewerId, required int revieweeId, required int rating, required String comment}) async {
    final db = await database;
    await db.insert('ratings', {'request_id': requestId, 'reviewer_id': reviewerId, 'reviewee_id': revieweeId, 'rating': rating, 'comment': comment.trim()}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  // ==================== NOTIFICATIONS ====================

  Future<List<AppNotification>> getNotificationsForUser(int userId) async {
    final db = await database;
    final rows = await db.query(
      'notifications',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    return rows.map((r) => AppNotification.fromMap(r)).toList();
  }

  Future<int> getUnreadNotificationCount(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM notifications WHERE user_id = ? AND is_read = 0',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> markAllNotificationsRead(int userId) async {
    final db = await database;
    await db.update(
      'notifications',
      {'is_read': 1},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}
