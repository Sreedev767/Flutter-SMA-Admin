import 'dart:convert';

class CheckEmailRequestDto {
  final String businessUnit;
  final String email;

  const CheckEmailRequestDto({
    this.businessUnit = 'DormIn',
    required this.email,
  });

  Map<String, dynamic> toJson() {
    return {
      'BusinessUnit': businessUnit,
      'Parameter': jsonEncode({'email': email}),
    };
  }
}

class CheckEmailResponseDto {
  final int rowNo;
  final String result;

  const CheckEmailResponseDto({
    required this.rowNo,
    required this.result,
  });

  factory CheckEmailResponseDto.fromJson(Map<String, dynamic> json) {
    final rawRowNo = json['rowNo'] ?? json['RowNo'];
    int parsedRowNo = 0;
    if (rawRowNo is int) {
      parsedRowNo = rawRowNo;
    } else if (rawRowNo != null) {
      parsedRowNo = int.tryParse(rawRowNo.toString()) ?? 0;
    }

    final rawResult = json['result'] ?? json['Result'] ?? '';

    return CheckEmailResponseDto(
      rowNo: parsedRowNo,
      result: rawResult.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rowNo': rowNo,
      'result': result,
    };
  }
}
