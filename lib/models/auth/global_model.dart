class GlobalModelDart {
    GlobalModelDart({
        required this.success,
        required this.data,
        required this.message,
        required this.correlationId,
    });

    final bool? success;
    final dynamic data;
    final String? message;
    final String? correlationId;

    factory GlobalModelDart.fromJson(Map<String, dynamic> json){ 
        return GlobalModelDart(
            success: json["success"],
            data: json["data"],
            message: json["message"],
            correlationId: json["correlationId"],
        );
    }

}



// TO SEE RESPONSE IN NECELY IN VIEW 
                //  debugPrint(const JsonEncoder.withIndent('  ').convert(controller.assignedTasks.data),wrapWidth: 2000,);

