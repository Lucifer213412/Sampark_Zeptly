class UpdateUserModel {
  String? name;
  String? email;
  String? phone;
  String? otp;
  String? last_name;
  String? buttonType;
  String? sessionInfo;
  String? verificationOn;
  String? verificationMedium;

  UpdateUserModel(
      {this.name,
      this.last_name,
      this.email,
      this.phone,
      this.otp,
      this.buttonType,
      this.sessionInfo,
      this.verificationOn,
      this.verificationMedium});

  UpdateUserModel.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    email = json['email'];
    last_name = json['last_name'];
    phone = json['phone'];
    otp = json['otp'];

    buttonType = json['button_type'];
    sessionInfo = json['session_info'];
    verificationOn = json['verification_on'];
    verificationMedium = json['verification_medium'];
  }

  Map<String, String> toJson() {
    final Map<String, String> data = <String, String>{};
    data['name'] = name ?? '';
    data['email'] = email ?? '';
    data['phone'] = phone ?? '';
    data['otp'] = otp ?? '';
    data['last_name'] = last_name ?? '';
    data['button_type'] = buttonType ?? '';
    if (sessionInfo != null) {
      data['session_info'] = sessionInfo ?? '';
    }
    if (verificationOn != null) {
      data['verification_on'] = verificationOn ?? '';
    }
    if (verificationMedium != null) {
      data['verification_medium'] = verificationMedium ?? '';
    }
    return data;
  }
}
