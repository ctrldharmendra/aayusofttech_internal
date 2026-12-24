class LoginModel {
    LoginModel({
        required this.success,
        required this.data,
        required this.message,
        required this.correlationId,
    });

    final bool? success;
    final Data? data;
    final String? message;
    final String? correlationId;

    factory LoginModel.fromJson(Map<String, dynamic> json){ 
        return LoginModel(
            success: json["success"],
            data: json["data"] == null ? null : Data.fromJson(json["data"]),
            message: json["message"],
            correlationId: json["correlationId"],
        );
    }

}

class Data {
    Data({
        required this.accessToken,
        required this.accessTokenExpiresAt,
        required this.refreshToken,
        required this.userId,
        required this.tenantId,
        required this.fullName,
        required this.sessionId,
        required this.roleId,
    });

    final String? accessToken;
    final DateTime? accessTokenExpiresAt;
    final String? refreshToken;
    final String? userId;
    final String? tenantId;
    final String? fullName;
    final String? sessionId;
    final String? roleId;

    factory Data.fromJson(Map<String, dynamic> json){ 
        return Data(
            accessToken: json["accessToken"],
            accessTokenExpiresAt: DateTime.tryParse(json["accessTokenExpiresAt"] ?? ""),
            refreshToken: json["refreshToken"],
            userId: json["userId"],
            tenantId: json["tenantId"],
            fullName: json["fullName"],
            sessionId: json["sessionId"],
            roleId: json["roleId"],
        );
    }

}
