// class ForgotPasswordModel {
//     ForgotPasswordModel({
//         required this.success,
//         required this.data,
//         required this.message,
//         required this.correlationId,
//     });

//     final bool? success;
//     final Data? data;
//     final String? message;
//     final String? correlationId;

//     factory ForgotPasswordModel.fromJson(Map<String, dynamic> json){ 
//         return ForgotPasswordModel(
//             success: json["success"],
//             data: json["data"] == null ? null : Data.fromJson(json["data"]),
//             message: json["message"],
//             correlationId: json["correlationId"],
//         );
//     }

// }

// class Data {
//     Data({
//         required this.message,
//         required this.devResetLink,
//     });

//     final String? message;
//     final String? devResetLink;

//     factory Data.fromJson(Map<String, dynamic> json){ 
//         return Data(
//             message: json["message"],
//             devResetLink: json["devResetLink"],
//         );
//     }

// }
