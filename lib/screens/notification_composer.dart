import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firebase_messaging_service.dart';
import '../services/fcm_sender_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart' as fcm;

class NotificationComposer extends StatefulWidget {
  @override
  _NotificationComposerState createState() => _NotificationComposerState();
}

class _NotificationComposerState extends State<NotificationComposer> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  String _selectedType = 'Info';
  String _targetGroup = 'All';
  String _selectedSound = 'info_sound';

  final List<String> _types = ['Info', 'Warning', 'Success'];
  final List<String> _targetGroups = ['All', 'Course A', 'Course B', 'Admins'];
  final Map<String, String> _soundMap = {
    'Info': 'info_sound',
    'Warning': 'warning_sound',
    'Success': 'success_sound',
  };

  // Explicit Color Palette
  static const Color primaryBlue = Color(0xFF1976D2);
  static const Color darkBlue = Color(0xFF0D47A1);
  static const Color lightBlue = Color(0xFFBBDEFB);
  static const Color backgroundColor = Color(0xFFF5F7FA);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color borderColor = Color(0xFFE0E0E0);
  static const Color inputFillColor = Color(0xFFF8F9FA);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color warningOrange = Color(0xFFFF9800);
  static const Color errorRed = Color(0xFFF44336);
  static const Color iconColor = Color(0xFF616161);

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  String _getChannelIdForSound(String sound) {
    switch (sound) {
      case 'warning_sound':
        return 'warning_channel';
      case 'success_sound':
        return 'success_channel';
      case 'info_sound':
      default:
        return 'info_channel';
    }
  }

  Future<void> _submitNotification() async {
    if (!_formKey.currentState!.validate()) return;

    final firestore = FirebaseFirestore.instance;
    final DateTime now = DateTime.now();

    final Map<String, dynamic> notificationData = {
      'title': _titleController.text.trim(),
      'message': _messageController.text.trim(),
      'type': _selectedType,
      'status': 'Sent',
      'targetGroup': _targetGroup,
      'deliveryTime': Timestamp.fromDate(now),
      'sound': _selectedSound,
      'createdAt': Timestamp.now(),
    };

    try {
      await firestore.collection('notifications').add(notificationData);

      final fcmService = FcmSenderService('custom-notification-system');
      await fcmService.loadServiceAccountJson('assets/service-account.json');

      final deviceToken = await fcm.FirebaseMessaging.instance.getToken();

      if (deviceToken != null) {
        final success = await fcmService.sendFcmMessage(
          token: deviceToken,
          title: notificationData['title'],
          body: notificationData['message'],
          sound: notificationData['sound'],
          channelId: _getChannelIdForSound(notificationData['sound']),
        );
        print('FCM Notification send success: $success');
      }

      await FirebaseMessagingService.showLocalNotificationWithSound(
        title: notificationData['title'],
        body: notificationData['message'],
        sound: notificationData['sound'],
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Notification saved and sent successfully',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: successGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: EdgeInsets.all(16),
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Failed to save or send notification',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: EdgeInsets.all(16),
        ),
      );
      print('Error in sending notification: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          'Compose Notification',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: primaryBlue,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Message Content Card
                Card(
                  elevation: 3,
                  shadowColor: Colors.black.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: cardBackground,
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: lightBlue,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.edit_note,
                                color: darkBlue,
                                size: 24,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Message Content',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: darkBlue,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        TextFormField(
                          controller: _titleController,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Title',
                            labelStyle: TextStyle(
                              color: textSecondary,
                              fontSize: 14,
                            ),
                            prefixIcon: Icon(Icons.title, color: iconColor, size: 22),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: borderColor, width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: borderColor, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: primaryBlue, width: 2),
                            ),
                            filled: true,
                            fillColor: inputFillColor,
                          ),
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Title is required' : null,
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: _messageController,
                          maxLines: 5,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Message',
                            labelStyle: TextStyle(
                              color: textSecondary,
                              fontSize: 14,
                            ),
                            prefixIcon: Icon(Icons.message, color: iconColor, size: 22),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: borderColor, width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: borderColor, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: primaryBlue, width: 2),
                            ),
                            filled: true,
                            fillColor: inputFillColor,
                            alignLabelWithHint: true,
                          ),
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Message is required' : null,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // Notification Settings Card
                Card(
                  elevation: 3,
                  shadowColor: Colors.black.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: cardBackground,
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: lightBlue,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.settings,
                                color: darkBlue,
                                size: 24,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Notification Settings',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: darkBlue,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        DropdownButtonFormField<String>(
                          value: _selectedType,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Type',
                            labelStyle: TextStyle(
                              color: textSecondary,
                              fontSize: 14,
                            ),
                            prefixIcon: Icon(Icons.category, color: iconColor, size: 22),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: borderColor, width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: borderColor, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: primaryBlue, width: 2),
                            ),
                            filled: true,
                            fillColor: inputFillColor,
                          ),
                          dropdownColor: cardBackground,
                          items: _types
                              .map((type) => DropdownMenuItem(
                                    value: type,
                                    child: Row(
                                      children: [
                                        Icon(
                                          type == 'Info'
                                              ? Icons.info
                                              : type == 'Warning'
                                                  ? Icons.warning
                                                  : Icons.check_circle,
                                          size: 20,
                                          color: type == 'Info'
                                              ? primaryBlue
                                              : type == 'Warning'
                                                  ? warningOrange
                                                  : successGreen,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          type,
                                          style: TextStyle(
                                            color: textPrimary,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedType = val!;
                              _selectedSound = _soundMap[_selectedType]!;
                            });
                          },
                        ),
                        SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _targetGroup,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Target Audience',
                            labelStyle: TextStyle(
                              color: textSecondary,
                              fontSize: 14,
                            ),
                            prefixIcon: Icon(Icons.group, color: iconColor, size: 22),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: borderColor, width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: borderColor, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: primaryBlue, width: 2),
                            ),
                            filled: true,
                            fillColor: inputFillColor,
                          ),
                          dropdownColor: cardBackground,
                          items: _targetGroups
                              .map((group) => DropdownMenuItem(
                                    value: group,
                                    child: Text(
                                      group,
                                      style: TextStyle(
                                        color: textPrimary,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (val) => setState(() => _targetGroup = val!),
                        ),
                        SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedSound,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Sound',
                            labelStyle: TextStyle(
                              color: textSecondary,
                              fontSize: 14,
                            ),
                            prefixIcon: Icon(Icons.volume_up, color: iconColor, size: 22),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: borderColor, width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: borderColor, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: primaryBlue, width: 2),
                            ),
                            filled: true,
                            fillColor: inputFillColor,
                          ),
                          dropdownColor: cardBackground,
                          items: _soundMap.values
                              .map((sound) => DropdownMenuItem(
                                    value: sound,
                                    child: Text(
                                      StringExtensionFms(sound.replaceAll('_', ' '))
                                          .capitalize(),
                                      style: TextStyle(
                                        color: textPrimary,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (val) => setState(() => _selectedSound = val!),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 30),

                // Send Button with gradient and shadow
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryBlue, darkBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: primaryBlue.withOpacity(0.4),
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _submitNotification,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Send Now',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() => '${this[0].toUpperCase()}${substring(1)}';
}
