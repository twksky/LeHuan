//
//  GCApi+Login.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  登录模块接口
//  文档地址：http://182.92.161.213/xuhui/gochat_doc/-/blob/main/doc.md
#import "TCYGCApi.h"
#import "GCPublic.h"
#import "GCLoginThreeAuthModel.h"
#import "GCUserModel.h"
@class GCLoginAcountExistModel;
#import "GCLoginCompleteInfoModel.h"
//#import "GCLoginAcountExistModel.h"




@interface TCYGCApi (Login)

/// 发送短信验证码
/// @param type
/// @param key 手机号或者账号
/// @param validate 服务端二次校验的参数
- (void)sendVerificationCode:(GCVerificationCodeType)type key:(NSString *)key validate:(NSString *)validate;

/// 手机验证码登录注册（各种方式的登录）
- (void)loginByPhone:(int64_t)phone code:(NSString *)code;

/// 各种方式的登录
- (void)loginByLoginType:(GCLoginType)type cellphone:(int64_t)phone code:(NSString *)code ydToken:(NSString *)ydToken ydAccessToken:(NSString *)ydAccessToken threeAuthCode:(NSString *)threeAuthCode password:(NSString *)password account:(NSString *)account;

/// 第三方授权登录前置步骤（微信、qq、苹果）
-(void)loginThreeAuthWithLoginType:(GCLoginType)type code:(NSString *)code;

// 设置、修改密码(修改密码需要传oldPwd，重置密码不需要)
-(void)resetPwdWithType:(GCSetPasswordType)type oldPwd:(NSString *)oldPwd newPwd:(NSString *)newPwd phone:(int64_t)phone code:(NSString *)code;

// 绑定、修改手机号(使用一键取号时 下边参数不要)
-(void)bindOrModifyPhoneWithType:(GCBindPhoneType)type token:(NSString *)token accessToken:(NSString *)accessToken phone:(int64_t)phone code:(NSString *)code;

// 注册后的完善
-(void)lgoinCompleteInfoWithNickname:(NSString *)nickname avatar:(NSString *)avatar gender:(GCGenderType)gender birthday:(int64_t)birthday inviteCode:(NSString *)inviteCode;

// 账号是否存在(手机号/gochat号)
-(void)loginAccoutnExitWithAccount:(NSString *)account;

/// 用户点击退出登录
-(void)userLogout;

/// 检验验证码
/// @param type 验证码发送类型
/// @param key 手机号或者账号
/// @param code 验证码
-(void)loginValidateCodeWithType:(GCSMSCodeType)type key:(NSString *)key code:(NSString *)code;

///上报预置属性
+ (void)eventReportPresetProperties;


/// 撤销注销账号
/// @param userId 用户id
-(void)cancelRevokedWithUserId:(int64_t)userId;

@end



