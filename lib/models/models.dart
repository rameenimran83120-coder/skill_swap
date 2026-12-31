import 'dart:convert';
import 'package:flutter/material.dart';

const List<String> suggestedSkillsCatalog = [
  'Python',
  'Flutter',
  'Web Development',
  'Graphic Design',
  'Java',
  'C++',
  'UI/UX Design',
  'Photography',
  'Data Analysis',
  'SQL & Databases',
  'Public Speaking',
  'Video Editing',
];

const List<String> availabilityOptions = [
  'Mon - Fri, 2 PM – 5 PM',
  'Mon - Fri, 5 PM – 8 PM',
  'Mon - Sat, 1 PM – 5 PM',
  'Sat - Sun, 10 AM – 2 PM',
  'Flexible / Weekends',
];

const List<int> avatarColorValues = [
  0xFF4338CA,
  0xFF059669,
  0xFF0284C7,
  0xFFD97706,
  0xFF7C3AED,
  0xFFDB2777,
  0xFF0D9488,
];

class Student {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String department;
  final String semester;
  final String bio;
  final String offerDetails;
  final String needDetails;
  final String availability;
  final List<String> teach;
  final List<String> learn;
  final int colorValue;
  final String? profileImagePath;

  const Student({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.department,
    required this.semester,
    required this.availability,
    required this.teach,
    required this.learn,
    required this.colorValue,
    this.bio = '',
    this.offerDetails = '',
    this.needDetails = '',
    this.profileImagePath,
  });

  Color get color => Color(colorValue);
  String get info => '$department • $semester';

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.map((w) => w[0].toUpperCase()).take(2).join();
  }

  bool isMutualMatchWith(Student me) {
    final myLearn = me.learn.map((e) => e.toLowerCase()).toSet();
    final myTeach = me.teach.map((e) => e.toLowerCase()).toSet();
    final peerTeach = teach.map((e) => e.toLowerCase()).toSet();
    final peerLearn = learn.map((e) => e.toLowerCase()).toSet();

    final theyTeachMe = peerTeach.intersection(myLearn).isNotEmpty;
    final iTeachThem = myTeach.intersection(peerLearn).isNotEmpty;
    return theyTeachMe && iTeachThem;
  }

  bool hasSkillOverlapWith(Student me) {
    final myLearn = me.learn.map((e) => e.toLowerCase()).toSet();
    final myTeach = me.teach.map((e) => e.toLowerCase()).toSet();
    final peerTeach = teach.map((e) => e.toLowerCase()).toSet();
    final peerLearn = learn.map((e) => e.toLowerCase()).toSet();
    return peerTeach.intersection(myLearn).isNotEmpty ||
        myTeach.intersection(peerLearn).isNotEmpty;
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'department': department.trim(),
      'semester': semester.trim(),
      'bio': bio.trim(),
      'offer_details': offerDetails.trim(),
      'need_details': needDetails.trim(),
      'availability': availability,
      'teach': jsonEncode(teach),
      'learn': jsonEncode(learn),
      'color_value': colorValue,
      'profile_image_path': profileImagePath ?? '',
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    final img = map['profile_image_path'] as String?;
    return Student(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      password: map['password'] as String? ?? '',
      department: map['department'] as String? ?? '',
      semester: map['semester'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      offerDetails: map['offer_details'] as String? ?? '',
      needDetails: map['need_details'] as String? ?? '',
      availability: map['availability'] as String? ?? availabilityOptions.first,
      teach: List<String>.from(jsonDecode(map['teach'] as String? ?? '[]')),
      learn: List<String>.from(jsonDecode(map['learn'] as String? ?? '[]')),
      colorValue: map['color_value'] as int? ?? avatarColorValues.first,
      profileImagePath: (img != null && img.trim().isNotEmpty) ? img : null,
    );
  }

  Student copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    String? department,
    String? semester,
    String? bio,
    String? offerDetails,
    String? needDetails,
    String? availability,
    List<String>? teach,
    List<String>? learn,
    int? colorValue,
    String? profileImagePath,
    bool clearProfileImage = false,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      bio: bio ?? this.bio,
      offerDetails: offerDetails ?? this.offerDetails,
      needDetails: needDetails ?? this.needDetails,
      availability: availability ?? this.availability,
      teach: teach ?? this.teach,
      learn: learn ?? this.learn,
      colorValue: colorValue ?? this.colorValue,
      profileImagePath: clearProfileImage
          ? null
          : (profileImagePath ?? this.profileImagePath),
    );
  }
}

class SwapRequest {
  final int? id;
  final int senderId;
  final int receiverId;
  final String teachSkill;
  final String learnSkill;
  final String preferredTime;
  final String message;
  final String date;
  final String status; // 'Pending', 'Accepted', 'Rejected', 'Completed'
  final Student? otherStudent;
  final bool isReceived;
  final int messageCount;

  const SwapRequest({
    this.id,
    required this.senderId,
    required this.receiverId,
    required this.teachSkill,
    required this.learnSkill,
    required this.preferredTime,
    required this.message,
    required this.date,
    required this.status,
    this.otherStudent,
    this.isReceived = false,
    this.messageCount = 0,
  });

  factory SwapRequest.fromMap(
    Map<String, dynamic> map, {
    required int currentUserId,
    Student? otherStudent,
    int messageCount = 0,
  }) {
    final senderId = map['sender_id'] as int;
    final receiverId = map['receiver_id'] as int;
    return SwapRequest(
      id: map['id'] as int?,
      senderId: senderId,
      receiverId: receiverId,
      teachSkill: map['teach_skill'] as String? ?? '',
      learnSkill: map['learn_skill'] as String? ?? '',
      preferredTime: map['preferred_time'] as String? ?? '',
      message: map['message'] as String? ?? '',
      date: map['date'] as String? ?? '',
      status: map['status'] as String? ?? 'Pending',
      otherStudent: otherStudent,
      isReceived: receiverId == currentUserId,
      messageCount: messageCount,
    );
  }
}

class ChatMessage {
  final int? id;
  final int requestId;
  final int senderId;
  final String text;
  final String timestamp;

  const ChatMessage({
    this.id,
    required this.requestId,
    required this.senderId,
    required this.text,
    required this.timestamp,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as int?,
      requestId: map['request_id'] as int,
      senderId: map['sender_id'] as int,
      text: map['text'] as String? ?? '',
      timestamp: map['timestamp'] as String? ?? '',
    );
  }
}

class AppNotification {
  final int? id;
  final int userId;
  final String text;
  final String time;
  final String type; // 'request', 'accepted', 'rejected', 'completed', 'chat'
  final bool isRead;
  final int? requestId;

  const AppNotification({
    this.id,
    required this.userId,
    required this.text,
    required this.time,
    required this.type,
    this.isRead = false,
    this.requestId,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      text: map['text'] as String? ?? '',
      time: map['time'] as String? ?? '',
      type: map['type'] as String? ?? 'request',
      isRead: (map['is_read'] as int? ?? 0) == 1,
      requestId: map['request_id'] as int?,
    );
  }
}
