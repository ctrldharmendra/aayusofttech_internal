class AuthMeModel {
    AuthMeModel({
        required this.success,
        required this.data,
        required this.message,
        required this.correlationId,
    });

    final bool? success;
    final Data? data;
    final String? message;
    final String? correlationId;

    factory AuthMeModel.fromJson(Map<String, dynamic> json){ 
        return AuthMeModel(
            success: json["success"],
            data: json["data"] == null ? null : Data.fromJson(json["data"]),
            message: json["message"],
            correlationId: json["correlationId"],
        );
    }

}

class Data {
    Data({
        required this.userId,
        required this.tenantId,
        required this.email,
        required this.userName,
        required this.fullName,
        required this.roleId,
        required this.permissions,
    });

    final String? userId;
    final String? tenantId;
    final String? email;
    final String? userName;
    final String? fullName;
    final String? roleId;
    final List<String> permissions;

    factory Data.fromJson(Map<String, dynamic> json){ 
        return Data(
            userId: json["userId"],
            tenantId: json["tenantId"],
            email: json["email"],
            userName: json["userName"],
            fullName: json["fullName"],
            roleId: json["roleId"],
            permissions: json["permissions"] == null ? [] : List<String>.from(json["permissions"]!.map((x) => x)),
        );
    }

}
