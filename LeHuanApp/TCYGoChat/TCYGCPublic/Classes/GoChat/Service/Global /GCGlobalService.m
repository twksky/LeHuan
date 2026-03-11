//
//  GCGlobalService.m
//  GCPublic
//
//  Created by alfie on 2022/7/10.
//

#import "GCGlobalService.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDatabase.h>
#import <GCPublic/GCRecommendVideoModel.h>
#import <AliyunIdentity/AliyunService.h>

#ifdef DEBUG
/// 视频推荐弹窗的老用户在线时长条件，默认满3分钟
#define GCKey_VideoRecommendOldUserOnlineDuration MWCache.videoRecommendOldUserOnlineDuration
#else
/// 视频推荐弹窗的老用户在线时长条件，默认满3分钟
static int64_t const GCKey_VideoRecommendOldUserOnlineDuration = 180000;
#endif

@interface GCGlobalService ()



@end

@implementation GCGlobalService

#pragma mark - 生命周期
- (instancetype)init {
    if (self = [super init]) {

        _recommendVideoSpace = 15;
    }
    return self;
}


- (void)configRecommendVideoSpace
{
//    if(_recommendVideoSpace == 0){
//        _recommendVideoSpace = 15;
//        return;
//    }
    
    if(_recommendVideoSpace == 15){
        _recommendVideoSpace = 40;
        return;
    }
    
    if(_recommendVideoSpace == 40){
        _recommendVideoSpace = 120;
        return;
    }
}




/// 实时获取当天在线时长
- (int64_t)getOnlineDuration {
    int64_t serverTimestamp = ServerTimestamp;
    int64_t onlineTime = MWCache.onlineTime;
    int64_t duration = serverTimestamp - onlineTime;
    if (onlineTime > 0 && serverTimestamp > onlineTime) {
        BOOL isToday = [NSDate isToday:onlineTime];
        if (isToday) {
            // 计算这次上线后的的在线时长
            // 加上之前统计的当天在线时长
            return duration + MWCache.todayOnlineDuration;
        } else {
            // 如果上次在线不是今天，获取零点时间戳，统计时长
            int64_t zeroTime = [NSDate zeroHourTimestampFromTime:serverTimestamp];
            if (serverTimestamp > zeroTime) {
                duration = serverTimestamp - zeroTime;
                MWCache.todayOnlineDuration = duration;
                return duration;
            } else {
                NSLog(@"-------------------------- 在线时长统计异常:zeroTime = %lld -- serverTimestamp = %lld --------------------------", zeroTime, serverTimestamp);
                return 0;
            }
        }
    } else {
        NSLog(@"-------------------------- 在线时长统计异常:onlineTime = %lld -- serverTimestamp = %lld --------------------------", onlineTime, serverTimestamp);
        if (onlineTime <= 0) MWCache.onlineTime = serverTimestamp;
        return 0;
    }
}


#pragma mark - 🌺🌺设备指纹
/// 检查设备指纹是否一致
- (void)authDeviceToken {
    if (MWCache.isAuthDevice) return;
    NSString *deviceToken = AliyunService.getMobileSession;
    [[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        NSDictionary *dic = response.data;
        BOOL isPass = [[dic valueForKey:@"pass"] boolValue];
        if (isPass) {
            MWCache.isAuthDevice = YES;
            return;
        }
        NSString *name = [dic valueForKey:@"name"]; // 姓名
        NSString *idCard = [dic valueForKey:@"idCard"]; // 身份证号码
        if (!name.length || !idCard.length) return;
        // 如果指纹不一致&&已实名认证的情况，需要进行人脸识别
        MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"提示" msg:@"正在使用新的设备登录，请前往真人认证" leftTitle:@"退出登录" leftAction:^(MWAlerter *alerter) {
            // 退出登录
            [GCModuleService logout];
        } rightTitle:@"前往认证" rightAction:^(MWAlerter *alerter) {
            // 获取人脸认证token
            NSString *deviceId = [dic valueForKey:@"deviceId"]; // 设备Id
            [self getAuthTokenWithName:name idCard:idCard deviceToken:deviceToken deviceId:deviceId];
        } hideWhenTouchOutside:NO];
        maker.level = GCAlerterLevel_AuthDevice;
        maker.superView = GoChat.window;
        maker.alerterId = GCAlerterId_AuthDevice;
        [MWAlerter alertMaker:maker];
    }] authAliyunDeviceToken:deviceToken];
}

/// 获取人脸认证Token
- (void)getAuthTokenWithName:(NSString *)name idCard:(NSString *)idCard deviceToken:(NSString *)deviceToken deviceId:(NSString *)deviceId {
    // 获取人脸识别必须的相关信息
    [[[GCApi.new makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
        // 实人认证唯一标识。
        NSString *certifyId = response.data[@"certifyId"];
        // 订单号
        NSString *orderNo = response.data[@"orderNo"];
        // 开始人脸识别
        [self startAuthFace:certifyId orderNo:orderNo deviceToken:deviceToken name:name idCard:idCard deviceId:deviceId];
    }] getRealAuthVertifyTokenWithName:name idCardNum:idCard meta:AliyunIdentityManager.getMetaInfo type:GCAliyunAuthTypeDevice];
}

/// 开始人脸认证
- (void)startAuthFace:(NSString *)certifyId orderNo:(NSString *)orderNo deviceToken:(NSString *)deviceToken name:(NSString *)name idCard:(NSString *)idCard deviceId:(NSString *)deviceId {
    NSMutableDictionary * extParams = [NSMutableDictionary dictionary];
    [extParams setValue:GoChat.currentVc forKey:@"currentCtr"];
    [extParams setValue:@"F53A67" forKey:ZIM_EXT_PARAMS_KEY_OCR_BOTTOM_BUTTON_COLOR];
    [extParams setValue:@"F53A67" forKey:ZIM_EXT_PARAMS_KEY_OCR_BOTTOM_BUTTON_CLICKED_COLOR];
    [extParams setValue:@"F53A67" forKey:ZIM_EXT_PARAMS_KEY_OCR_FACE_CIRCLE_COLOR];
    WeakSelf(self);
    [[AliyunIdentityManager sharedInstance] verifyWith:certifyId extParams:extParams onCompletion:^(ZIMResponse *response) {
        StrongSelf(self);
        dispatch_async(dispatch_get_main_queue(), ^{
            if (response.code == ZIMResponseSuccess) {
                // 认证成功获取结果
                [[[self.api makeHudOption:(MWProgressHudOptionAll)] makeCompletionHandler:^(MWResponseModel *responseResult) {
                    if (responseResult.isSuccess) {
                        MWCache.isAuthDevice = YES;
                    } else {
                        MWToast.showMsg(responseResult.msg);
                    }
                }] updateAliyunDeviceToken:deviceToken certifyId:certifyId orderNo:orderNo deviceId:deviceId];
            } else {
                // 认证失败
                MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"提示" msg:@"认证失败，请重试" leftTitle:@"退出登录" leftAction:^(MWAlerter *alerter) {
                    // 退出登录
                    [GCModuleService logout];
                } rightTitle:@"重新认证" rightAction:^(MWAlerter *alerter) {
                    [self getAuthTokenWithName:name idCard:idCard deviceToken:deviceToken deviceId:deviceId];
                } hideWhenTouchOutside:NO];
                maker.superView = GoChat.window;
                maker.level = GCAlerterLevel_AuthDevice;
                maker.alerterId = GCAlerterId_AuthDevice;
                [MWAlerter alertMaker:maker];
            }
        });
    }];
}


#pragma mark - 🌺🌺更新金币消息的过期状态
- (void)updatePointExpiredStatus:(int64_t)conversationId {
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_NeedsUpdatePointExpiredStatus object:nil];
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        [GCDatabase updatePointMessageIfExpired:conversationId];
    });
}


#pragma mark -- 🌺🌺缘分推荐视频弹窗

/// 检查视频推荐弹窗弹出的条件是否满足
- (BOOL)shouldAlertFateVideoRecommend {

    // Socket未认证，不弹窗
    if (!GoChat.isSocketLoggedIn) {
        MWLog(@"-------------------------- 【视频推荐弹窗条件不满足】Socket未认证 --------------------------");
        return NO;
    }
    
    if(MWCache.user.gender == GCGenderTypeFemale){
        MWLog(@"-------------------------- 【视频推荐弹窗条件不满足】女性用户不弹窗 --------------------------");
        return NO;
    }
    
    
    // 处于音视频通话，不弹窗
    if (GCRtcModuleService.callType != GCCallTypeNone) {
        MWLog(@"-------------------------- 【视频推荐弹窗条件不满足】音视频通话中 --------------------------");
        return NO;
    }
    // 处于语聊房，不弹窗
    if (GCRoomModuleService.currentRoomVc) {
        MWLog(@"-------------------------- 【视频推荐弹窗条件不满足】语聊房中 --------------------------");
        return NO;
    }
    
    // 只有消息页面和动态页面才弹窗
    UIViewController *currentVc = GoChat.currentVc;
    if (![currentVc isKindOfClass:NSClassFromString(@"QX9_GCMomentViewController_MY7")] && ![currentVc isKindOfClass:NSClassFromString(@"QX9_GCIMViewController_MY7")]) return NO;
    
    
    return YES;
}

- (void)alertFateVideoRecommendIfNeeded
{
    MWSafePerformOnMainThead(^{
        if (!self.shouldAlertFateVideoRecommend) return;
        //
        int64_t currentTimestamp = ServerTimestamp; //当前时间
       // GCLog(@"currentTimestamp:%lld",currentTimestamp);
       // GCLog(@"alertRecommendVideoTime:%lld",MWCache.alertRecommendVideoTime);
        int64_t spaceTime = currentTimestamp - MWCache.alertRecommendVideoTime;
       // GCLog(@"spaceTime:%lld",spaceTime);
        
        // 10分钟后重新调用接口
        NSInteger spaceSeconds = self.recommendVideoSpace;
        
        //MWLog(@"spaceSeconds:%@",@(spaceSeconds));
        
        if(spaceTime < spaceSeconds*1000){
            return;
        }

        if(spaceTime > spaceSeconds*1000 || MWCache.alertRecommendVideoTime == 0){
            MWCache.alertRecommendVideoTime = ServerTimestamp;
        }
        [self configRecommendVideoSpace];
//        [self getFateRecommendQuery];
    });
}


//// 获取视频推荐
//- (void)getFateRecommendQuery
//{
//    [[[GCApi.new makeDataClass:GCVideoRecUserModel.class] makeDidSuccessHandler:^(MWResponseModel *response) {
//        if(!response.isSuccess){
//            return;
//        }
//        GCVideoRecUserModel *videoUserModel = response.data;
//        if(videoUserModel && videoUserModel.userID >0){
//            [MWAlerter alertVideoRecommendView:videoUserModel];
//        }
//            
//    }] getFateRecommendQuery];
//}

@end
