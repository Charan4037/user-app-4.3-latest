import 'package:sixam_mart/helper/data_parser_helper.dart';

class DepositClaimModel {
  double? amount;
  String? claimedAt;
  int? processingDays;

  DepositClaimModel({this.amount, this.claimedAt, this.processingDays});

  DepositClaimModel.fromJson(Map<String, dynamic> json) {
    amount = DataParserHelper.parseDouble(json['amount']);
    claimedAt = json['claimed_at'];
    processingDays = DataParserHelper.parseInt(json['processing_days'], keepDefaultZero: false);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['amount'] = amount;
    data['claimed_at'] = claimedAt;
    data['processing_days'] = processingDays;
    return data;
  }
}

// SUMMARY
// What the backend answers when a customer asks for their security deposit back: the amount
// claimed, when it was claimed and how long the platform says the review may take.
