class AuthResponseModel {
  String? token;
  bool? isPhoneVerified;
  bool? isEmailVerified;
  bool? isPersonalInfo;
  IsExistUser? isExistUser;
  String? loginType;
  String? email;
  Data? data; // Updated to capture the 'data' section in the response

  AuthResponseModel({
    this.token,
    this.isPhoneVerified,
    this.isEmailVerified,
    this.isPersonalInfo,
    this.isExistUser,
    this.loginType,
    this.email,
    this.data,
  });

  AuthResponseModel.fromJson(Map<String, dynamic> json) {
    token = json['token'];
    isPhoneVerified = json['is_phone_verified'] == 1;
    isEmailVerified = json['is_email_verified'] == 1;
    isPersonalInfo = json['is_personal_info'] == 1;
    isExistUser = json['is_exist_user'] != null
        ? IsExistUser.fromJson(json['is_exist_user'])
        : null;
    loginType = json['login_type'];
    email = json['email'];
    data = json['data'] != null
        ? Data.fromJson(json['data'])
        : null; // Parse the 'data' section
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['token'] = token;
    data['is_phone_verified'] = isPhoneVerified;
    data['is_email_verified'] = isEmailVerified;
    data['is_personal_info'] = isPersonalInfo;
    if (isExistUser != null) {
      data['is_exist_user'] = isExistUser!.toJson();
    }
    data['login_type'] = loginType;
    data['email'] = email;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? fName;
  String? lName;
  String? phone;
  String? email;
  String? image;
  bool? isPhoneVerified;
  String? createdAt;
  String? updatedAt;
  String? cmFirebaseToken;
  int? status;
  int? orderCount;
  String? refCode;
  String? refby;
  String? currentLanguageKey;
  String? imageFullUrl;

  Data({
    this.id,
    this.fName,
    this.lName,
    this.phone,
    this.email,
    this.image,
    this.isPhoneVerified,
    this.createdAt,
    this.refby,
    this.updatedAt,
    this.cmFirebaseToken,
    this.status,
    this.orderCount,
    this.refCode,
    this.currentLanguageKey,
    this.imageFullUrl,
  });
  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fName = json['f_name'];
    lName = json['l_name'];
    phone = json['phone'];
    email = json['email'];
    image = json['image'];
    isPhoneVerified = json['is_phone_verified'] == 1;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    cmFirebaseToken = json['cm_firebase_token'];
    status = json['status'];
    orderCount = json['order_count'];
    refCode = json['ref_code'];
    currentLanguageKey = json['current_language_key'];
    imageFullUrl = json['image_full_url'];
    refby = json['ref_by'];
  }

  // Convert the 'data' object back to JSON format
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['ref_by'] = refby;
    data['f_name'] = fName;
    data['l_name'] = lName;
    data['phone'] = phone;
    data['email'] = email;
    data['image'] = image;
    data['is_phone_verified'] = isPhoneVerified ?? false ? 1 : 0;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['cm_firebase_token'] = cmFirebaseToken;
    data['status'] = status;
    data['order_count'] = orderCount;
    data['ref_code'] = refCode;
    data['current_language_key'] = currentLanguageKey;
    data['image_full_url'] = imageFullUrl;
    return data;
  }
}

class IsExistUser {
  int? id;
  String? name;
  String? image;

  IsExistUser({this.id, this.name, this.image});

  IsExistUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['image'] = image;
    return data;
  }
}
