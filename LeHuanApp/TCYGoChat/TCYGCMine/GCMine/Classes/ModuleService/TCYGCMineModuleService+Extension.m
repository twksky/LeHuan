//
//  GCMineModuleService+Extension.m
//  GCMine
//
//  Created by alfie on 2022/1/12.
//

#import "GCMineModuleService+Extension.h"
#import <QYSDK/QYSDK.h>
#import "QX9_GCMineViewController_MY7.h"
#import "QX9_GCMainMineViewController_MY7.h"
#import "QX9_GCOtherUserInfoViewController_MY7.h"
#import "QX9_GCUserInfoViewController_MY7.h"
#import <GCPublic/GCDataSource.h>
#import "QX9_GCSignInTaskListModel_MY7.h"
#import "MWAlerter+Mine.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCTaskViewController_MY7.h"
#import "QX9_GCRechargeViewController_MY7.h"
#import "QX9_GCVoiceSignatureViewController_MY7.h"
#import "QX9_GCUserInfoAblumViewController_MY7.h"
#import "QX9_GCCoinRecordViewController_MY7.h"
#import "QX9_GCIncomeViewController_MY7.h"
#import "QX9_GCAuthViewController_MY7.h"
#import "QX9_GCOtherIntroduceViewController_MY7.h"
#import "QX9_GCChargeSetingViewController_MY7.h"
#import "QX9_GCIntroduceEditViewController_MY7.h"
#import "QX9_GCEditInfoViewController_MY7.h"
#import "QX9_GCNormalSettingViewController_MY7.h"
#import "QX9_GCExchangeRecordViewController_MY7.h"
#import "QX9_GCNewMsgSettingViewController_MY7.h"
#import "QX9_GCNameAuthViewController_MY7.h"
#import "QX9_GCRealAuthDesViewController_MY7.h"
#import "QX9_GCHistoryViewController_MY7.h"
#import "QX9_GCAuthCell_MY7.h"
#import <GCPublic/GCAuthListModel.h>


#import "QX9_GCWriteOffViewController_MY7.h"

#import "QX9_GCOpenVIPViewController_MY7.h"
#import "QX9_GCSecretSettingViewController_MY7.h"
#import "QX9_GCNobleSettingViewController_MY7.h"
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "TCYGCUserInfoModel.h"
#import "QX9_GCVideoShowUploadViewController_MY7.h"
#import "QX9_GCPhoneAuthViewController_MY7.h"
#import "QX9_GCKnapsackViewController_MY7.h"
#import "TCYGCAccostViewController.h"
#import "QX9_GCDailySignAlertView_MY7.h"
#import "QX9_GCEditWeChatViewController_MY7.h"
#import "QX9_GCDevice_MY7.h"
#import "QX9_GCPlistInfo_MY7.h"
#import "NSArray+YYAdd.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation TCYGCMineModuleService (Extension)

#pragma mark - 获取控制器
/// 获取我的控制器
+ (UIViewController *)getMineViewController {
    return QX9_GCMineViewController_MY7.new;
   // return QX9_GCMainMineViewController_MY7.new;
}

/// 获取用户详情控制器
+ (UIViewController *)getUserInfoViewController:(int64_t)userId
                                   withFromType:(GCUserDetailFromType)fromType {
    if (userId == MWCache.user.userId) {
        QX9_GCUserInfoViewController_MY7 * vc = QX9_GCUserInfoViewController_MY7.new;
        vc.fromType = fromType;
        return vc;
        
    }
    QX9_GCOtherUserInfoViewController_MY7 * vc = [[QX9_GCOtherUserInfoViewController_MY7 alloc] initWithUserId:userId];
    vc.fromType = fromType;
    return vc;
}

/// 获取真人认证控制器
+ (UIViewController *)getRealAuthViewController {
    return QX9_GCRealAuthDesViewController_MY7.new;
}

/// 身份认证
+ (UIViewController *)getIdAuthViewController {
    return QX9_GCNameAuthViewController_MY7.new;
}

/// 获取认证cell
+ (UITableViewCell *)getAuthCellWithIconName:(NSString *)iconName
                                       title:(NSString *)title
                                        desc:(NSString *)desc
                                      isAuth:(GCAuthStatus)isAuth
                                        type:(GCAuthType)type
                              identifier:(NSString *)identifier
                                 authBlk:(void(^)(GCAuthType type))authBlk {
    
    QX9_GCAuthCell_MY7 * cell = [[QX9_GCAuthCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:identifier];
    [cell setIconName:iconName title:title desc:desc isAuth:isAuth type:type];
    
    cell.authBlk = authBlk;
    return cell;
    
}

/// 获取语音签名控制器
+ (UIViewController *)getVoiceSignatureViewController {
    return QX9_GCVoiceSignatureViewController_MY7.new;
}

/// 获取任务中心控制器
+ (UIViewController *)getTaskViewController{
    return [QX9_GCTaskViewController_MY7 new];
}

/// 获取充值控制器
+ (UIViewController *)getRechangeViewController {
    return QX9_GCRechargeViewController_MY7.new;
}

/// 注销账号
+ (UIViewController *)getDeleteAccountViewController {
    return QX9_GCWriteOffViewController_MY7.new;
}

/// 贵族中心
+ (UIViewController *)getNobleCenterViewController {
    return QX9_GCOpenVIPViewController_MY7.new;
}

/// 隐私设置
+ (UIViewController *)getSecretSettingViewController {
    return QX9_GCSecretSettingViewController_MY7.new;
}

/// 贵族特权设置
+ (UIViewController *)getNobleSettingViewController {
    return QX9_GCNobleSettingViewController_MY7.new;
}

/// 获取谁看过我控制器
+ (UIViewController *)getHistoryViewController {
    return QX9_GCHistoryViewController_MY7.new;
}

/// 获取 他人自我介绍 控制器
+ (UIViewController *)getOtherIntroduceViewController {
    return QX9_GCOtherIntroduceViewController_MY7.new;
}

+ (UIViewController *)getChargeSetingViewController {
    return QX9_GCChargeSetingViewController_MY7.new;
}

+ (UIViewController *)getIntroduceEditViewController {
    return QX9_GCIntroduceEditViewController_MY7.new;
}

+ (UIViewController *)getEditInfoViewControlle {
    return QX9_GCEditInfoViewController_MY7.new;
}

+ (UIViewController *)getNormalSettingViewController {
    return QX9_GCNormalSettingViewController_MY7.new;
}

+ (UIViewController *)getGCExchangeRecordViewController {
    return QX9_GCExchangeRecordViewController_MY7.new;
}

+ (UIViewController *)getGCUserInfoAblumViewController {
    return QX9_GCUserInfoAblumViewController_MY7.new;
}

+ (UIViewController *)getGCCoinRecordViewController {
    return QX9_GCCoinRecordViewController_MY7.new;
}

+ (UIViewController *)getGCIncomeViewController {
    return QX9_GCIncomeViewController_MY7.new;
}

/// 我的认证页
+ (UIViewController *)getMyAuthViewController {
    return QX9_GCAuthViewController_MY7.new;
}

+ (UIViewController *)getNewMsgSettingViewController {
    return QX9_GCNewMsgSettingViewController_MY7.new;
}

+ (UIViewController *)getUploadVideoShowViewController {
    return QX9_GCVideoShowUploadViewController_MY7.new;
}


+ (UIViewController *)getPhoneAuthViewController {
    return QX9_GCPhoneAuthViewController_MY7.new;
}

// 礼物背包
+ (UIViewController *)getKnapsackViewControllerWithIndex:(NSInteger)index {
    
    QX9_GCKnapsackViewController_MY7 *vc = [[QX9_GCKnapsackViewController_MY7 alloc] initWithIndex:index];
    
    return vc;
   
}

#pragma mark - 跳转控制器
/// 跳转客服控制器
+ (void)pushCustomerServiceViewController:(GCUserModel *)user{
    if (user.userId) {
        MWToast.showHud();
        [QYSDK.sharedSDK logout:^(BOOL success) {
            QYUserInfo *userInfo = QYUserInfo.new;
            userInfo.userId = [NSString stringWithFormat:@"%lld",user.userId];
            
            NSDictionary *accountInfo = @{@"key":@"real_name",@"value":[NSString stringWithFormat:@"%@,%lld",[[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleDisplayName"],user.userId]};
            NSDictionary *accountInfo2 = @{@"key":@"account",@"label":@"账号",@"value":[NSString stringWithFormat:@"%lld",user.userId]};
            NSDictionary *genderInfo = @{@"key":@"gender",@"label":@"性别",@"value":user.isMale ? @"男" : @"女"};
            NSDictionary *appIdInfo = @{@"key":@"appId",@"label":@"应用标识",@"value":@(kAppId)};
            NSDictionary *versionInfo = @{@"key":@"version",@"label":@"版本号",@"value":[NSString gc_innerVersion]};
            NSDictionary *phoneModelInfo = @{@"key":@"phone_model",@"label":@"手机型号",@"value":QX9_GCDevice_MY7.phoneModel};
            NSDictionary *phoneBrandInfo = @{@"key":@"phone_brand",@"label":@"手机厂商",@"value":@"苹果"};
            NSDictionary *name = @{@"key":@"app_name",@"label":@"应用名称",@"value":[[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleDisplayName"]};
            NSArray *infos = @[accountInfo,accountInfo2,genderInfo,appIdInfo,versionInfo,phoneModelInfo,phoneBrandInfo,name];
            NSString *infoString = infos.jsonStringEncoded;
            userInfo.data = infoString;
            [QYSDK.sharedSDK setUserInfo:userInfo userInfoResultBlock:^(BOOL success, NSError *error) {
                [MWToast clear];
                QYSessionViewController *sessionViewController = QYSDK.sharedSDK.sessionViewController;
                sessionViewController.sessionTitle = @"在线客服";
                QYSDK.sharedSDK.customUIConfig.autoShowKeyboard = NO;
                QYSDK.sharedSDK.customUIConfig.customerHeadImageUrl = MWCache.user.avatar;
                QYSDK.sharedSDK.customUIConfig.serviceHeadImage = [GCMineModuleService imageNamed:@"mine_customerService_avatar"];

                [GoChat.currentVc.navigationController pushViewController:sessionViewController animated:YES];
                [sessionViewController initNavigationItemWithTitle:nil backgroundColor:UIColor.whiteColor showLine:nil];
            }];
        }];
    }else{
        [self pushCustomerServiceViewController];
    }
}
+ (void)pushCustomerServiceViewController {
    GCUserModel *user = MWCache.user;
    if (user) {
        MWToast.showHud();
        [QYSDK.sharedSDK logout:^(BOOL success) {
            QYUserInfo *userInfo = QYUserInfo.new;
            userInfo.userId = [NSString stringWithFormat:@"%lld",user.userId];
            //        NSDictionary *accountInfo = @{@"key":@"account",@"label":@"账号",@"value":user.account};
            //        NSDictionary *accountInfo = @{@"key":@"account",@"label":@"账号",@"value":userInfo.userId};
            NSDictionary *accountInfo = @{@"key":@"real_name",@"value":[NSString stringWithFormat:@"%@,%lld",[[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleDisplayName"],user.userId]};
            NSDictionary *accountInfo2 = @{@"key":@"account",@"label":@"账号",@"value":[NSString stringWithFormat:@"%lld",user.userId]};
            NSDictionary *genderInfo = @{@"key":@"gender",@"label":@"性别",@"value":user.isMale ? @"男" : @"女"};
            NSDictionary *appIdInfo = @{@"key":@"appId",@"label":@"应用标识",@"value":@(kAppId)};
            NSDictionary *versionInfo = @{@"key":@"version",@"label":@"版本号",@"value":[NSString gc_innerVersion]};
            NSDictionary *phoneModelInfo = @{@"key":@"phone_model",@"label":@"手机型号",@"value":QX9_GCDevice_MY7.phoneModel};
            NSDictionary *phoneBrandInfo = @{@"key":@"phone_brand",@"label":@"手机厂商",@"value":@"苹果"};
            NSDictionary *name = @{@"key":@"app_name",@"label":@"应用名称",@"value":[[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleDisplayName"]};
            NSArray *infos = @[accountInfo,accountInfo2,genderInfo,appIdInfo,versionInfo,phoneModelInfo,phoneBrandInfo,name];
            NSString *infoString = infos.jsonStringEncoded;
            userInfo.data = infoString;
            
            [QYSDK.sharedSDK setUserInfo:userInfo userInfoResultBlock:^(BOOL success, NSError *error) {
                [MWToast clear];
                QYSessionViewController *sessionViewController = QYSDK.sharedSDK.sessionViewController;
                sessionViewController.sessionTitle = @"在线客服";
                QYSDK.sharedSDK.customUIConfig.autoShowKeyboard = NO;
                QYSDK.sharedSDK.customUIConfig.customerHeadImageUrl = MWCache.user.avatar;
                QYSDK.sharedSDK.customUIConfig.serviceHeadImage = [GCMineModuleService imageNamed:@"mine_customerService_avatar"];
                
                [GoChat.currentVc.navigationController pushViewController:sessionViewController animated:YES];
                [sessionViewController initNavigationItemWithTitle:nil backgroundColor:UIColor.whiteColor showLine:nil];
            }];
        }];
    }else{
        MWToast.showHud();
        [QYSDK.sharedSDK logout:^(BOOL success) {
            [MWToast clear];
            QYSessionViewController *sessionViewController = QYSDK.sharedSDK.sessionViewController;
            sessionViewController.sessionTitle = @"在线客服";
            QYSDK.sharedSDK.customUIConfig.autoShowKeyboard = NO;
            QYSDK.sharedSDK.customUIConfig.customerHeadImageUrl = MWCache.user.avatar;
            QYSDK.sharedSDK.customUIConfig.serviceHeadImage = [GCMineModuleService imageNamed:@"mine_customerService_avatar"];
            
            [GoChat.currentVc.navigationController pushViewController:sessionViewController animated:YES];
            [sessionViewController initNavigationItemWithTitle:nil backgroundColor:UIColor.whiteColor showLine:nil];
        }];
    }
}

/// 跳转客服控制器，并带上商品名字和recordId 和giftId
//+ (void)pushCustomerServiceViewControllerWithName:(NSString *)Name recordId:(int64_t)recordId giftId:(int64_t)giftId pictureUrlString:(NSString *)pictureUrlString{
//    
+ (void)pushCustomerServiceViewControllerWithCode:(NSString *)code{
        
    GCUserModel *user = MWCache.user;
    
    // 创建商品信息的辅助方法
//    void(^setupCommodityInfo)(QYSessionViewController *) = ^(QYSessionViewController *sessionViewController) {
//        QYCommodityInfo *commodityInfo = [[QYCommodityInfo alloc] init];
//        commodityInfo.show = YES; // 在访客端显示商品卡片
//        commodityInfo.title = Name ?: @"商品信息"; // 商品名称
//        commodityInfo.desc = [NSString stringWithFormat:@"记录ID: %lld, 礼物ID: %lld", recordId, giftId]; // 商品描述，包含recordId和giftId
//        // 将recordId和giftId通过ext字段传递，方便客服端获取
//        commodityInfo.pictureUrlString = pictureUrlString;
//        NSDictionary *extDict = @{
//            @"recordId": @(recordId),
//            @"giftId": @(giftId)
//        };
//        NSError *jsonError = nil;
//        NSData *jsonData = [NSJSONSerialization dataWithJSONObject:extDict options:0 error:&jsonError];
//        if (!jsonError && jsonData) {
//            commodityInfo.ext = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
//        }
//        sessionViewController.commodityInfo = commodityInfo;
//    };
    
    if (user) {
        MWToast.showHud();
        [QYSDK.sharedSDK logout:^(BOOL success) {
            QYUserInfo *userInfo = QYUserInfo.new;
            userInfo.userId = [NSString stringWithFormat:@"%lld",user.userId];
            NSDictionary *accountInfo = @{@"key":@"real_name",@"value":[NSString stringWithFormat:@"%@,%lld",[[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleDisplayName"],user.userId]};
            NSDictionary *accountInfo2 = @{@"key":@"account",@"label":@"账号",@"value":[NSString stringWithFormat:@"%lld",user.userId]};
            NSDictionary *genderInfo = @{@"key":@"gender",@"label":@"性别",@"value":user.isMale ? @"男" : @"女"};
            NSDictionary *appIdInfo = @{@"key":@"appId",@"label":@"应用标识",@"value":@(kAppId)};
            NSDictionary *versionInfo = @{@"key":@"version",@"label":@"版本号",@"value":[NSString gc_innerVersion]};
            NSDictionary *phoneModelInfo = @{@"key":@"phone_model",@"label":@"手机型号",@"value":QX9_GCDevice_MY7.phoneModel};
            NSDictionary *phoneBrandInfo = @{@"key":@"phone_brand",@"label":@"手机厂商",@"value":@"苹果"};
            NSDictionary *name = @{@"key":@"app_name",@"label":@"应用名称",@"value":[[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleDisplayName"]};
            NSArray *infos = @[accountInfo,accountInfo2,genderInfo,appIdInfo,versionInfo,phoneModelInfo,phoneBrandInfo,name];
            NSString *infoString = infos.jsonStringEncoded;
            userInfo.data = infoString;
            
            [QYSDK.sharedSDK setUserInfo:userInfo userInfoResultBlock:^(BOOL success, NSError *error) {
                [MWToast clear];
                QYSessionViewController *sessionViewController = QYSDK.sharedSDK.sessionViewController;
                sessionViewController.sessionTitle = @"在线客服";
                QYSDK.sharedSDK.customUIConfig.autoShowKeyboard = NO;
                QYSDK.sharedSDK.customUIConfig.customerHeadImageUrl = MWCache.user.avatar;
                QYSDK.sharedSDK.customUIConfig.serviceHeadImage = [GCMineModuleService imageNamed:@"mine_customerService_avatar"];
                
                // 设置商品信息
//                setupCommodityInfo(sessionViewController);
               dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    NSLog(@"%@",QYSDK.sharedSDK.qiyuLogPath);
                    [sessionViewController sendText:code];
                });
                [GoChat.currentVc.navigationController pushViewController:sessionViewController animated:YES];
                [sessionViewController initNavigationItemWithTitle:nil backgroundColor:UIColor.whiteColor showLine:nil];
            }];
        }];
    } else {
        MWToast.showHud();
        [QYSDK.sharedSDK logout:^(BOOL success) {
            [MWToast clear];
            QYSessionViewController *sessionViewController = QYSDK.sharedSDK.sessionViewController;
            sessionViewController.sessionTitle = @"在线客服";
            QYSDK.sharedSDK.customUIConfig.autoShowKeyboard = NO;
            QYSDK.sharedSDK.customUIConfig.customerHeadImageUrl = MWCache.user.avatar;
            QYSDK.sharedSDK.customUIConfig.serviceHeadImage = [GCMineModuleService imageNamed:@"mine_customerService_avatar"];
            
            // 设置商品信息
//            setupCommodityInfo(sessionViewController);
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                NSLog(@"%@",QYSDK.sharedSDK.qiyuLogPath);
                [sessionViewController sendText:code];
            });
            [GoChat.currentVc.navigationController pushViewController:sessionViewController animated:YES];
            [sessionViewController initNavigationItemWithTitle:nil backgroundColor:UIColor.whiteColor showLine:nil];
        }];
    }
}

#pragma mark - 签到弹窗
/// 签到弹窗
/// @param isAuto 是否自动，自动一天显示一次， 非自动手动调用
/// @param isShowHud 接口是否展示loading，首页不展示
///


//+ (void)showSignInAlertIsAuto:(BOOL)isAuto isShowHud:(BOOL)isShowHud successBlk:(void(^)(void))successBlk {
//
//
//    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
//    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
//    NSString *lastDateString = [dateFormatter stringFromDate:[NSDate dateWithTimeIntervalSince1970:ServerTimestamp/1000]];
//    //一天自动显示一次
//
//    if ([lastDateString isEqualToString:MWCache.lastAutoSignInTime] && isAuto) {
//        MWCache.signAlerterClosed = YES;
//        return;
//    }
//
//    if (!isAuto && [lastDateString isEqualToString:MWCache.lastSignInTime]) {
//        MWToast.showMsg(@"该台设备今日已签到过了哦");
//        return;
//    }
//
//    MWProgressHudOption hudOp = MWProgressHudOptionNone;
//    if (isShowHud) {
//        hudOp = MWProgressHudOptionAll;
//    }
//    [[[[[GCApi new] makeDataClass:[QX9_GCSignInTaskListModel_MY7 class]] makeHudOption:hudOp] makeCompletionHandler:^(MWResponseModel *response) {
//
//        if (response.isSuccess) {
//            QX9_GCSignInTaskListModel_MY7 * model = response.data;
//            MWCache.signInTaskList = model;
//            if (model.rewards.count) {
//
//                //已签到的不弹窗
//
//                if (model.today) {
//                    MWCache.signAlerterClosed = YES;
//
//                    return;
//                }
//
//                if (isAuto) {
//                    MWCache.lastAutoSignInTime = lastDateString;
//                }
//
//                NSMutableArray * tmpArr = [NSMutableArray array];
//
//                MWAlerter * signAlert =  [MWAlerter alertSignInWithTitle:@"" dataModel:model signInAction:^(GCSignInTaskItem * _Nonnull item, UIButton * _Nonnull signInBtn, void (^ _Nonnull signInResultBlk)(BOOL success, GCSignInTaskItem * item)) {
//
//                    //签到
//                    [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
//
//                        if (response.isSuccess) {
//                            MWToast.showMsg(@"签到成功");
//
//                            MWCache.lastSignInTime = lastDateString;
//
//                            signInBtn.enabled = NO;
//                            !signInResultBlk?:signInResultBlk(YES,item);
//                            //签到成功刷新页面
//                            !successBlk?:successBlk();
//                            if (!GoChat.isAppReviewing) {
//                                //签到奖励翻倍
//                                [MWAlerter alertSignInShareWithRewardStr:[NSString stringWithFormat:@"%d%@",item.num/100,item.name?:@""] rewardPic:item.pic rewardTitle: [NSString stringWithFormat:@"恭喜获得%@X%d",item.name?:@"",item.num/100] shareAction:^{
//
//                                    if (tmpArr.count) {
//                                        MWAlerter * currSignAlert = [tmpArr firstObject];
//                                        [currSignAlert hide];
//                                    }
//
//                                    //分享给好友
//                                    UIViewController * shareVc = [GCModuleService getWkWebViewControllerWihtUrl: [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeShareInvite]];
//                                    [GoChat.currentVc.navigationController pushViewController:shareVc animated:YES];
//
//                                }];
//                            }
//                        }
//                    }] taskSignIn];
//
//
//                } closeAction:^(NSInteger index) {
//
//                }];
//
//                [tmpArr addObject:signAlert];
//            } else {
//                MWCache.signAlerterClosed = YES;
//
//                MWToast.showMsg(@"暂无签到任务");
//            }
//        }
//    }] getSignInList];
//
//}



+ (void)showSignInAlertIsAuto:(BOOL)isAuto isShowHud:(BOOL)isShowHud successBlk:(void(^)(void))successBlk {


    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    NSString *lastDateString = [dateFormatter stringFromDate:[NSDate dateWithTimeIntervalSince1970:ServerTimestamp/1000]];
    //一天自动显示一次
    
    
    if ([lastDateString isEqualToString:MWCache.lastAutoSignInTime] && isAuto) {
        MWCache.signAlerterClosed = YES;
        return;
    }

    if (!isAuto && [lastDateString isEqualToString:MWCache.lastSignInTime]) {
        MWToast.showMsg(@"该台设备今日已签到过了哦");
        return;
    }
    

    MWProgressHudOption hudOp = MWProgressHudOptionNone;
    if (isShowHud) {
        hudOp = MWProgressHudOptionAll;
    }
    [[[[[GCApi new] makeDataClass:[QX9_GCSignInTaskListModel_MY7 class]] makeHudOption:hudOp] makeCompletionHandler:^(MWResponseModel *response) {

        if (response.isSuccess) {
            QX9_GCSignInTaskListModel_MY7 * model = response.data;
            MWCache.signInTaskList = model;
            if (model.rewards.count) {

                //已签到的不弹窗
                if (model.today) {
                    MWCache.signAlerterClosed = YES;
                    return;
                }

                if (isAuto) {
                    MWCache.lastAutoSignInTime = lastDateString;
                }
                NSMutableArray * tmpArr = [NSMutableArray array];


                MWAlerter * signAlert = [QX9_GCDailySignAlertView_MY7 showSignAlertWithTitle:@"" withData:model signInAction:^(GCSignInTaskItem * _Nonnull item, UIButton * _Nonnull signInBtn, SignInResultHandler  _Nonnull resultHandler) {

                    //签到
                    [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {

                        if (response.isSuccess) {
                            MWToast.showMsg(@"签到成功");

                            MWCache.lastSignInTime = lastDateString;

                            //signInBtn.enabled = NO;
                           // !signInResultBlk?:signInResultBlk(YES,item);
                            !resultHandler ?: resultHandler(YES,item);
                            //签到成功刷新页面
                            !successBlk?:successBlk();
                            if (!GoChat.isAppReviewing) {
                                //签到奖励翻倍
                                [MWAlerter alertSignInShareWithRewardStr:[NSString stringWithFormat:@"%d%@",item.num/100,item.name?:@""] rewardPic:item.pic rewardTitle: [NSString stringWithFormat:@"恭喜获得%@X%d",item.name?:@"",item.num/100] shareAction:^{

                                    if (tmpArr.count) {
                                        MWAlerter * currSignAlert = [tmpArr firstObject];
                                        [currSignAlert hide];
                                    }

                                    //分享给好友
                                    UIViewController * shareVc = [GCModuleService getWkWebViewControllerWihtUrl: [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeShareInvite]];
                                    [GoChat.currentVc.navigationController pushViewController:shareVc animated:YES];

                                }];
                            }
                        }
                    }] taskSignIn];

                }];

                [tmpArr addObject:signAlert];
            } else {
                MWCache.signAlerterClosed = YES;

                MWToast.showMsg(@"暂无签到任务");
            }
        }
    }] getSignInList];

}



/// 我的红点数
+ (void)getMineTabPoint {
    [QX9_GCMineViewController_MY7 getMineTabPoint];
}

/// 贵族中心
/// @param nobleId 贵族id，用于默认选择对应贵族tab
/// @param isSendMode 是否为赠送给他人模式
/// @param targetUserId 赠送目标用户id
+ (UIViewController *)getNobleViewControllerWithNobleId:(int64_t)nobleId
                                             isSendMode:(BOOL)isSendMode
                                           targetUserId:(int64_t)targetUserId {
    QX9_GCOpenVIPViewController_MY7 *ctl = [[QX9_GCOpenVIPViewController_MY7 alloc] init];
    ctl.isSendMode = isSendMode;
    ctl.targetUserId = targetUserId;
    return ctl;
}


/// 语音签名是否审核中
+ (void)voiceSignatureIsWaitForReview:(void(^)(BOOL isReview))checkBlk {
    [[[[[GCApi new] makeHudOption:MWProgressHudOptionNone] makeDataClass:GCUserInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCUserInfoModel *model = response.data;
        
            if (model.voiceStatus == GCEditVoiceSignStatusTypeReview) {
                MWToast.showMsg(@"语音签名审核中，暂无法录制");
                !checkBlk?:checkBlk(YES);
            } else {
                !checkBlk?:checkBlk(NO);
            }
            
        }
    }] getUserInfo:MWCache.user.userId];
}


/// 实名认证 跳转
+ (void)idAuthPush {
    if (!MWCache.user.realAuth) {
        [MWAlerter alertTitle:@"温馨提示" msg:@"通过真人认证后才能进行实名认证" leftTitle:@"暂不" leftAction:nil rightTitle:@"去认证" rightAction:^(MWAlerter *alerter) {
            
            //实名
            UIViewController * vc = [GCMineModuleService getRealAuthViewController];
            [[GoChat currentVc].navigationController pushViewController:vc animated:YES];
            
        } hideWhenTouchOutside:YES];
        
    } else {
        UIViewController * vc = [GCMineModuleService getIdAuthViewController];
        [[GoChat currentVc].navigationController pushViewController:vc animated:YES];
    }
}



+ (UIViewController *)getAccostViewController {
    return GCAccostViewController.new;
}


+ (UIViewController *)getEditWeChatVc
{
    QX9_GCEditWeChatViewController_MY7 *vc = [[QX9_GCEditWeChatViewController_MY7 alloc] init];
    return vc;
}



@end

#pragma clang diagnostic pop
