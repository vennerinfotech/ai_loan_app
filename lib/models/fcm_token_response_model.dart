/// Model representing the response of POST {{base_url}}/fcm-token
class FcmTokenResponseModel {
  final bool? success;
  final int? statusCode;
  final String? message;
  final FcmTokenData? data;
  final dynamic errors;

  FcmTokenResponseModel({
    this.success,
    this.statusCode,
    this.message,
    this.data,
    this.errors,
  });

  factory FcmTokenResponseModel.fromJson(Map<String, dynamic> json) {
    return FcmTokenResponseModel(
      success: json['success'] as bool?,
      statusCode: json['status_code'] is int
          ? json['status_code']
          : int.tryParse(json['status_code']?.toString() ?? ''),
      message: json['message'] as String?,
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? FcmTokenData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
      errors: json['errors'],
    );
  }

  Map<String, dynamic> toJson() => {
    if (success != null) 'success': success,
    if (statusCode != null) 'status_code': statusCode,
    if (message != null) 'message': message,
    if (data != null) 'data': data!.toJson(),
    if (errors != null) 'errors': errors,
  };
}

class FcmTokenData {
  final int? userId;
  final String? deviceType;
  final bool? notificationSent;
  final String? fcmMessageId;
  final FcmMessagePayload? message;

  FcmTokenData({
    this.userId,
    this.deviceType,
    this.notificationSent,
    this.fcmMessageId,
    this.message,
  });

  factory FcmTokenData.fromJson(Map<String, dynamic> json) {
    return FcmTokenData(
      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id']?.toString() ?? ''),
      deviceType: json['device_type'] as String?,
      notificationSent: json['notification_sent'] as bool?,
      fcmMessageId: json['fcm_message_id'] as String?,
      message:
          json['message'] != null && json['message'] is Map<String, dynamic>
          ? FcmMessagePayload.fromJson(json['message'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    if (userId != null) 'user_id': userId,
    if (deviceType != null) 'device_type': deviceType,
    if (notificationSent != null) 'notification_sent': notificationSent,
    if (fcmMessageId != null) 'fcm_message_id': fcmMessageId,
    if (message != null) 'message': message!.toJson(),
  };
}

class FcmMessagePayload {
  final String? token;
  final FcmNotificationContent? notification;
  final Map<String, dynamic>? data;

  FcmMessagePayload({this.token, this.notification, this.data});

  factory FcmMessagePayload.fromJson(Map<String, dynamic> json) {
    return FcmMessagePayload(
      token: json['token'] as String?,
      notification:
          json['notification'] != null &&
              json['notification'] is Map<String, dynamic>
          ? FcmNotificationContent.fromJson(
              json['notification'] as Map<String, dynamic>,
            )
          : null,
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['data'] as Map)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    if (token != null) 'token': token,
    if (notification != null) 'notification': notification!.toJson(),
    if (data != null) 'data': data,
  };
}

class FcmNotificationContent {
  final String? title;
  final String? body;

  FcmNotificationContent({this.title, this.body});

  factory FcmNotificationContent.fromJson(Map<String, dynamic> json) {
    return FcmNotificationContent(
      title: json['title'] as String?,
      body: json['body'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    if (title != null) 'title': title,
    if (body != null) 'body': body,
  };
}
