//
//  GCReportModuleService+Extension.m
//  GCReport
//
//  Created by alfie on 2022/1/12.
//

#import "GCReportModuleService+Extension.h"
#import "QX9_GCReportViewController_MY7.h"
#import "QX9_GCReportReasonListManager_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "GCUserAppealModel.h"
#import "QX9_GCAppealViewController_MY7.h"
#import "QX9_GCReportCenterViewController_MY7.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation TCYGCReportModuleService (Extension)

/// 获取举报中心控制器
+ (UIViewController *)getReportCenterViewController {
    return QX9_GCReportCenterViewController_MY7.new;
}


///  获取举报控制器
/// @param reportResulltBlock 反馈结果
/// @param targetType 举报类型
/// @param targetId 被举报对象的类型id（例如：动态id、评论id等）
/// @param beReportedUserId 被举报对象的userId
/// @param reasonId 举报原因id
/// @param message 消息前后5条
+(UIViewController *)getReportViewControllerWithTargetType:(GCReportTargetType)targetType targetId:(int64_t)targetId beReportedUserId:(int64_t)beReportedUserId reasonId:(int64_t)reasonId message:(GCMessage *)message reportResulltBlock:(void (^)(BOOL isSuccess))reportResulltBlock{
    QX9_GCReportViewController_MY7 *vc = [[QX9_GCReportViewController_MY7 alloc] init];
    vc.targetType = targetType;
    vc.targetId = targetId;
    vc.reasonId = reasonId;
    vc.beReportedUserId = beReportedUserId;
    vc.message = message;
    vc.reportResultBlock = reportResulltBlock;
    return vc;
}
/// 获取原因列表
/// @param currentVC 当前控制器
/// @param reportResulltBlock 反馈结果
/// @param targetType 举报类型
/// @param targetId 被举报对象的类型id（例如：动态id、评论id等）
/// @param beReportedUserId 被举报对象的userId
/// @param message 消息前后5条
+(void)showReportReasonListWithCurrentVC:(UIViewController *)currentVC targetType:(GCReportTargetType)targetType targetId:(int64_t)targetId beReportedUserId:(int64_t)beReportedUserId message:(GCMessage *)message reportResulltBlock:(void (^)(BOOL isSuccess))reportResulltBlock{
    [QX9_GCReportReasonListManager_MY7 showReportReasonListWithCurrentVC:currentVC targetType:targetType targetId:targetId beReportedUserId:beReportedUserId message:message reportResulltBlock:reportResulltBlock];
}

/// 举报
/// @param currentVC 当前控制器
/// @param targetType 举报类型
/// @param targetId 被举报对象的类型id（例如：动态id、评论id等）
/// @param beReportedUserId 被举报对象的userId
/// @param message 消息前后5条
/// @param didSelectTypeBlock 选中某个举报类型回调
/// @param reportResulltBlock 举报结果回调
+(void)showReportReasonListWithCurrentVC:(UIViewController *)currentVC
                              targetType:(GCReportTargetType)targetType
                                targetId:(int64_t)targetId
                        beReportedUserId:(int64_t)beReportedUserId
                                 message:(GCMessage *)message
                      didSelectTypeBlock:(dispatch_block_t)didSelectTypeBlock
                      reportResulltBlock:(void (^)(BOOL isSuccess))reportResulltBlock{
    [QX9_GCReportReasonListManager_MY7 showReportReasonListWithCurrentVC:currentVC targetType:targetType targetId:targetId beReportedUserId:beReportedUserId message:message didSelectTypeBlock:didSelectTypeBlock reportResulltBlock:reportResulltBlock];
}


+ (void)requestFamilyFreedStatus:(NSString *)familyAccount familyId:(int64_t)familyId showAlert:(BOOL)show appealStatusComplete:(void (^)(GCFamilyStatus status,id model, NSString * account))complete {
    [[[GCApi.new makeDataClass:GCFamilyAppealModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCFamilyAppealModel *model = response.data;

            if (show) {
                NSString *banDate = [[NSDate dateWithTimeIntervalSince1970:model.freezeInfo.freezeTime/1000] stringWithDateFormat:@"yyyy/MM/dd HH:mm:ss"];
                NSString *str = [NSString stringWithFormat:@"家族在 %@ 暂被冻结，冻结原因为%@",banDate,model.freezeInfo.freezeReason];

                NSString *strOK = @"去申诉";
                if (model.appealStatus == GCAppealStatus_Ing) {
                    strOK = @"待审核";
                } else if (model.appealStatus == GCAppealStatus_Fail) {
                    strOK = @"被驳回";
                }

                [MWAlerter alertTitle:@"" msg:str leftTitle:@"取消" leftAction:nil rightTitle:strOK rightAction:^(MWAlerter *alerter) {
                    if (complete) {
                        complete(model.familyStatus,model,familyAccount);
                    }
                    [GCReportModuleService showAppealViewControllerWithModel:model targetAccount:familyAccount];
                } hideWhenTouchOutside:NO];
            } else {
                if (complete) {
                    complete(model.familyStatus,model,familyAccount);
                }
            }
        } else {
            MWToast.showMsg(response.msg);
        }
    }] requestFamilyAppealStatusWithFamilyId:familyId];
}


+ (void)requestUserAccount:(NSString *)account appealStatusComplete:(void(^)(GCAccountStatus status ,id model ,BOOL isCancel,NSString *account))complete {

    [[[GCApi.new makeDataClass:GCUserAppealModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        GCUserAppealModel *model = response.data;
        if (model.accountStatus == GCAccountStatusActiveAllBan) {
            NSString *banDate = [[NSDate dateWithTimeIntervalSince1970:model.banInfo.banTime/1000] stringWithDateFormat:@"yyyy/MM/dd HH:mm:ss"];
            NSString *str = [NSString stringWithFormat:@"账号(%@)已于 %@ 被%@。封禁原因为：%@", account, banDate, model.banInfo.displayBanDuration, model.banInfo.banReason.length ? model.banInfo.banReason :@""];

            NSString *strOK = @"我要申诉";
//            if (model.appealStatus == GCAppealStatus_Ing) {
//                strOK = @"待审核";
//            } else if (model.appealStatus == GCAppealStatus_Fail) {
//                strOK = @"被驳回";
//            }
            
            NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:str attributes:@{NSForegroundColorAttributeName:GCColor_Text3,NSFontAttributeName:GCFont_Regular(12)}];
            
            NSRange range = NSMakeRange(3, account.length);
            [attrStr setAttributes:@{NSForegroundColorAttributeName:GCColor_Red,NSFontAttributeName:GCFont_Regular(12)} range:range];
            [[UIApplication sharedApplication].keyWindow endEditing:YES];
            MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"你的账号已被封禁" msg:attrStr leftTitle:@"我知道了" leftAction:^(MWAlerter *alerter) {
                if (complete) {
                    complete(model.accountStatus, model,YES,account);
                }
            } rightTitle:strOK rightAction:^(MWAlerter *alerter) {
                if (complete) {
                    complete(model.accountStatus,model,NO,account);
                }
            } hideWhenTouchOutside:NO];
            maker.level = GCAlerterLevel_Banned;
            maker.alerterId = GCAlerterId_Banned;
            [MWAlerter alertMaker:maker];
            MWCache.user = nil;
//            [GCModuleService logout];
        } else {
            if (complete) {
                complete(model.accountStatus,model,NO,account);
            }
        }
    }] getUserBannedStatus];
}

+ (void)showAppealViewControllerWithModel:(id)model targetAccount:(NSString *)targetAccount {
    QX9_GCAppealViewController_MY7 *vc = [QX9_GCAppealViewController_MY7 new];
    vc.appealModel = model;
    vc.targetAccount = targetAccount;
    UIViewController *curVC = [GoChat currentVc];
    if (!curVC.navigationController) {
        GCNavigationController *nav = [[GCNavigationController alloc]initWithRootViewController:vc];
        nav.modalPresentationStyle = UIModalPresentationFullScreen;
        [curVC presentViewController:nav animated:YES completion:nil];
    } else {
        [curVC.navigationController pushViewController:vc animated:YES];
    }
}


#pragma mark - 举报消息
+ (void)reportMessagae:(GCMessage *)message completion:(void (^)(BOOL isSuccess))completion {
    if (message.conversationType == GCConversationTypeChat) {
        // 聊天举报
        [GCReportModuleService showReportReasonListWithCurrentVC:GoChat.currentVc targetType:GCReportTargetTypeSingleMsg targetId:message.fromId beReportedUserId:message.fromId message:message reportResulltBlock:completion];
    }
    else if (message.conversationType == GCConversationTypeGroupChat){
        // 家族聊天举报
        [GCReportModuleService showReportReasonListWithCurrentVC:GoChat.currentVc targetType:GCReportTargetTypeFamilyMsg targetId:message.conversationId beReportedUserId:message.fromId message:message reportResulltBlock:completion];
    }
}


@end

#pragma clang diagnostic pop
