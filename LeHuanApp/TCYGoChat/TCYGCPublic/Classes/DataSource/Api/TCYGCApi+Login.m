//
//  GCApi+Login.m
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//

#import "GCApi+Login.h"
#import <GCPublic/MWCache+Disk.h>
#import <GCApi+Report.h>
#import "GCApi+Public.h"
#import "GCApi+Mine.h"
#import <GCPublic/GCPublic.h>

#import "QX9_GCDevice_MY7.h"
#import "QX9_GCVersion_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import "MWCache+Memory.h"

#import "GCLoginAcountExistModel.h"

#import "GoChat.h"
#import "GCSocketClient.h"
#import "QX9_GCPlistInfo_MY7.h"

@implementation TCYGCApi (Login)


#pragma mark - 发送短信验证码（各类短信验证码）
/// 发送短信验证码
/// @param type
/// @param key 手机号或者账号
/// @param validate 服务端二次校验的参数
- (void)sendVerificationCode:(GCVerificationCodeType)type key:(NSString *)key validate:(NSString *)validate{
    
    NSDictionary *param = @{
        @"codeType" : @(type),
        @"key" : NoneNullString(key),
        @"verify":@{
            @"captchaId":[QX9_GCPlistInfo_MY7 neteaseCaptchaId],
            @"validate":NoneNullString(validate),
        },
        @"appId" : @(kAppId),
        
    };
    [[[[self makeParameters:param] makeReqDependency:(MWApiReqDependencySocketConnected)] makeReqOp:(GCReqOp_SendVerificationCode)] SOCKET];
}


#pragma mark - 登录注册（各种方式的登录）
/// 手机验证码登录
- (void)loginByPhone:(int64_t)phone code:(NSString *)code {
    
    NSDictionary *param = @{
        @"code" : NoneNullString(code),
        @"cellphone" : @(phone),
        @"deviceInfo" : QX9_GCDevice_MY7.deviceInfo,
        @"reconnect" : [NSNumber numberWithBool:MWCache.isReconnect],
        @"package" : kPackageId,
        @"appId" : @(kAppId),
    };
    [[[[[self makeParameters:param] makeReqDependency:(MWApiReqDependencySocketConnected)] makeReqOp:(GCReqOp_LoginAndRegister)] makeDidSuccessHandler:^(MWResponseModel *response) {
         
        MWCache.user = [GCUserModel yy_modelWithJSON:[response.data valueForKey:@"user"]];
        
    }] SOCKET];
}

#pragma mark - 各种方式的登录
- (void)loginByLoginType:(GCLoginType)type cellphone:(int64_t)phone code:(NSString *)code ydToken:(NSString *)ydToken ydAccessToken:(NSString *)ydAccessToken threeAuthCode:(NSString *)threeAuthCode password:(NSString *)password account:(NSString *)account{
    NSDictionary *yd = [NSDictionary new];
    if (type == GCLoginType_oauthPhone) {
        yd = @{
            @"token":NoneNullString(ydToken),
            @"accessToken":NoneNullString(ydAccessToken),
        };
    }
    else{
        
        yd = @{
            @"token":@"",
            @"accessToken":@"",
        };
    }
    NSDictionary *param = @{
        @"loginType" : @(type),
        @"cellphone" : @(phone),
        @"code" : NoneNullString(code),
        @"source": @"appstore",
        @"yd" : yd,
        @"threeAuthCode":NoneNullString(threeAuthCode),
        @"deviceInfo" : QX9_GCDevice_MY7.deviceInfo,
        @"password":NoneNullString(password),
        @"account":NoneNullString(account),
        @"reconnect" : [NSNumber numberWithBool:MWCache.isReconnect],
        @"appId" : @(kAppId),
    };
    MWCache.isLogingAudit = NO;
    [[[[[[self makeParameters:param] makeReqDependency:(MWApiReqDependencySocketUntilConnected)]makeWillSuccessHandler:^(MWResponseModel *response) {
        // 缓存登录信息
        if (response.isSuccess) {
            // 数据
            GCLoginReplyModel *loginReplyModel = response.data;
            GCUserModel *userModel = loginReplyModel.user;
            // 是否手机号登录
            if (type == GCLoginType_oauthPhone || type == GCLoginType_PhoneCode) {
                MWCache.usePhoneTypeLoginKey = YES;
            }
            else{
                MWCache.usePhoneTypeLoginKey = NO;
            }
            if (loginReplyModel.isRegister) {
                MWCache.sendedManRegisterTask = YES;
            }
            // 注销中状态，不缓存user
            if (userModel.userId > 0 && userModel.revoked != GCResponseCodeAccountRevoking) {
                MWCache.user = userModel;
            }
        }
    }] makeWillFailureHandler:^(MWResponseModel *response) {
        if (response.code == GCResponseCodeFailedAuditEnv) {
//            [self configLoginAuditEnvByLoginType:type cellphone:phone code:code ydToken:ydToken ydAccessToken:ydAccessToken threeAuthCode:threeAuthCode password:password account:account];
        }
    }] makeReqOp:(GCReqOp_LoginAndRegister)] SOCKET];
}

///切换到审核环境
- (void)configLoginAuditEnvByLoginType:(GCLoginType)type cellphone:(int64_t)phone code:(NSString *)code ydToken:(NSString *)ydToken ydAccessToken:(NSString *)ydAccessToken threeAuthCode:(NSString *)threeAuthCode password:(NSString *)password account:(NSString *)account {
//    MWCache.isLogingAudit = YES;
//    MWCache.isAudit = YES;
//    MWCache.environment = GCEnvironmentReviewing;
//    MWCache.urlConfig = nil;
//    [GoChat.resendService getUrlConfig];
//    [GCSocketClient.defaultClient disconnect:NO switchUrl:YES];
//    [GCSocketClient.defaultClient connect];
//    if (type != GCLoginType_oauthPhone) {
//        [self loginByLoginType:type cellphone:phone code:code ydToken:ydToken ydAccessToken:ydAccessToken threeAuthCode:threeAuthCode password:password account:account];
//    }
}


#pragma mark - 第三方授权登录前置步骤
-(void)loginThreeAuthWithLoginType:(GCLoginType)type code:(NSString *)code{
    NSDictionary *param = @{
        @"code" : NoneNullString(code),
        @"t" : @(type),
        @"ver" : @([QX9_GCVersion_MY7.version intValue]),
        @"package" : kPackageId,
        @"appId" : @(kAppId),
    };
    [[[[self makeParameters:param] makeReqDependency:(MWApiReqDependencySocketConnected)] makeReqOp:(GCReqOp_LoginInfo)]SOCKET];
}

#pragma mark - 设置、修改密码(修改密码需要传oldPwd，重置密码不需要)
-(void)resetPwdWithType:(GCSetPasswordType)type oldPwd:(NSString *)oldPwd newPwd:(NSString *)newPwd phone:(int64_t)phone code:(NSString *)code{
    NSDictionary *param = @{
        @"spt" : @(type),
        @"oldPwd" : NoneNullString(oldPwd),
        @"newPwd" : NoneNullString(newPwd),
        @"phone" : @(phone),
        @"code" : NoneNullString(code),
    };
    [[[[self makeParameters:param] makeReqDependency:(MWApiReqDependencySocketConnected)] makeReqOp:(GCReqOp_SetPassword)] SOCKET];
}

#pragma mark - 绑定、修改手机号(使用一键取号时 下边参数不要)
-(void)bindOrModifyPhoneWithType:(GCBindPhoneType)type token:(NSString *)token accessToken:(NSString *)accessToken phone:(int64_t)phone code:(NSString *)code{
    NSMutableDictionary *dic = [NSMutableDictionary dictionary];
    if (type == GCBindPhoneType_Local) {
        NSDictionary *ydparam = @{
            @"token":NoneNullString(token),
            @"accessToken":NoneNullString(accessToken),
        };
        NSDictionary *param = @{
            @"btp" : @(type),
            @"yd" : ydparam,
        };
        dic = [NSMutableDictionary dictionaryWithDictionary:param];
    }
    else if (type == GCBindPhoneType_Code){
        NSDictionary *param = @{
            @"btp" : @(type),
            @"cellphone" : @(phone),
            @"code" : NoneNullString(code),
        };
        dic = [NSMutableDictionary dictionaryWithDictionary:param];
    }
    
    [[[[self makeParameters:dic] makeReqDependency:(MWApiReqDependencySocketConnected)] makeReqOp:(GCReqOp_BindPhone)] SOCKET];
}

#pragma mark - 注册后的完善
-(void)lgoinCompleteInfoWithNickname:(NSString *)nickname avatar:(NSString *)avatar gender:(GCGenderType)gender birthday:(int64_t)birthday inviteCode:(NSString *)inviteCode{
    NSDictionary *param = @{
        @"nickname" : NoneNullString(nickname),
        @"avatar" : NoneNullString(avatar),
        @"gender" : @(gender),
        @"birthDay" : @(birthday),// 毫秒
        @"inviteCode" : NoneNullString(inviteCode),
    };
    [[[[[self makeParameters:param] makeReqDependency:(MWApiReqDependencySocketConnected)] makeReqOp:(GCReqOp_PerfectInfo)] makeWillSuccessHandler:^(MWResponseModel *response) {
        [GCApi.new getUserSetting];
    }] SOCKET];
}

#pragma mark - 账号是否存在(手机号/gochat号)
-(void)loginAccoutnExitWithAccount:(NSString *)account {
    NSDictionary *param = @{
        @"keyword" : NoneNullString(account),
        @"appId" : @(kAppId),
    };
    [[[[self makeParameters:param] makeReqDependency:(MWApiReqDependencySocketUntilConnected)] makeReqOp:(GCReqOp_AccountExist)] SOCKET];
}

#pragma mark - 时间上报

+ (void)eventReportPresetProperties {
    
}

/// 用户点击退出登录
-(void)userLogout{
    [[self makeReqOp:(GCReqOp_Logout)] SOCKET];
}
/// 检验验证码
/// @param type 验证码发送类型
/// @param key 手机号或者账号
/// @param code 验证码
-(void)loginValidateCodeWithType:(GCSMSCodeType)type key:(NSString *)key code:(NSString *)code{
    NSDictionary *param = @{
        @"codeType" : @(type),
        @"key" : NoneNullString(key),
        @"code":NoneNullString(code),
    };
    [[[[self makeParameters:param] makeReqDependency:(MWApiReqDependencySocketConnected)] makeReqOp:(GCReqOp_ValidateCode)] SOCKET];
}

/// 撤销注销账号
/// @param userId 用户id
-(void)cancelRevokedWithUserId:(int64_t)userId{
    NSDictionary *param = @{
        @"userId" : @(userId),
    };
    [[[[self makeParameters:param] makeReqDependency:(MWApiReqDependencySocketConnected)] makeReqOp:(GCReqOp_CancelWriteOffAccount)] SOCKET];
}
@end
