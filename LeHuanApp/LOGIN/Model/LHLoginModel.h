//
//  LHLoginModel.h
//  LeHuanApp
//
//  Created by twksky on 2025/2/24.
//

#import <Foundation/Foundation.h>
@class DeviceInfo;

@interface RefreshTokenArg : NSObject
//sdb.deviceInfo = info;
//sdb.reconnect = false;
//
//sdb.version = 100
//sdb.os = 100
//sdb.authKey = LHCache.shared.lhUserModel!.authKey
//sdb.source = "apple"
@property (nonatomic, strong) DeviceInfo *deviceInfo;
@property (nonatomic, assign) BOOL reconnect;
@property (nonatomic, assign) NSInteger version;
@property (nonatomic, assign) NSInteger os;
@property (nonatomic, assign) int64_t authKey;
@property (nonatomic, copy) NSString *source;

@end

@interface DeviceInfo : NSObject

//info.brand = "Google"
//info.phoneModel = "2107119DC"
//info.deviceId = "GoogleTestPhoneDevice"
//info.oaId = "64695b10a4642620"
//info.androidId = "5eec5fef2d2f5428"
@property (nonatomic, copy) NSString *brand;
@property (nonatomic, copy) NSString *phoneModel;
@property (nonatomic, copy) NSString *deviceId;
@property (nonatomic, copy) NSString *oaId;
@property (nonatomic, copy) NSString *androidId;

@end

@interface AccountExistArg : NSObject
//sdb.keyword = [self.inputView getInputTextString];
//sdb.appId = 3003;

@property (nonatomic, copy) NSString *keyword;
@property (nonatomic, assign) NSInteger appId;

@end

@interface CompleteProfileArg : NSObject
//sdb.nickname = self.userModel.user.nickname
//sdb.gender = self.gender;
//sdb.avatar = self.userModel.user.avatar
//sdb.birthDay = self.userModel.user.birthDay
//sdb.inviteCode = self.yaoqingTF.text ?? self.userModel.user.inviteCode

@property (nonatomic, copy) NSString *nickname;
@property (nonatomic, assign) GCGenderType gender;
@property (nonatomic, copy) NSString *avatar;
@property (nonatomic, assign) int64_t birthDay;
@property (nonatomic, copy) NSString *inviteCode;

@end

@interface GCLoginAcountExistModel : NSObject
/** 账号是否存在 */
@property (nonatomic, assign) BOOL exist;
/** 是否为gochat账号 */
@property (nonatomic, assign) BOOL isAccount;
/** 是否设置过密码 */
@property (nonatomic, assign) BOOL setPwd;
/** 登录类型 */
@property (nonatomic, assign) GCLoginType loginType;
@end

@interface LoginArg : NSObject

//sdb.loginType = LoginType_CellphoneCode;
//sdb.cellphone = [self.inputView getInputTextString].intValue;
//sdb.code = [self.inputView getInputTextString];;
//sdb.deviceInfo = [LHSocketTool deviceInfoFunc];
//sdb.package = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleIdentifier"];
//sdb.appId = 3003;
/** 账号是否存在 */
@property (nonatomic, assign) GCLoginType loginType;

@property (nonatomic, assign) NSInteger appId;
@property (nonatomic, copy) NSString *package;

@property (nonatomic, strong) DeviceInfo *deviceInfo;

@property (nonatomic, copy) NSString *code;

@property (nonatomic, assign) NSInteger cellphone;
@end

@interface SendCodeArg : NSObject
//sdb.codeType = SMSCodeType_CodeLoginOrRegister;
//sdb.key = Str(self.phone);
//sdb.verify = nil;
//sdb.appId = 3003;

@property (nonatomic, assign) NSInteger appId;
@property (nonatomic, copy) NSString *verify;
@property (nonatomic, copy) NSString *key;
@property (nonatomic, assign) GCSMSCodeType codeType;

@end

