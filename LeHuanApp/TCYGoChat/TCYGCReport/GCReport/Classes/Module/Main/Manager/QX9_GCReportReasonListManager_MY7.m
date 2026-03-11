//
//  GCReportReasonListManager.m
//  AFBrowser
//
//  Created by pst on 2022/2/21.
//

#import "QX9_GCReportReasonListManager_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCReportReasonListModel.h>
#import <GCPublic/MWAlerter+GCExtension.h>

@interface QX9_GCReportReasonListManager_MY7 ()

@end
@implementation QX9_GCReportReasonListManager_MY7

/// 获取原因列表
/// @param currentVC 当前控制器
/// @param reportResulltBlock 反馈结果
/// @param targetType 举报类型
/// @param targetId 被举报对象的类型id（例如：动态id、评论id等）
/// @param beReportedUserId 被举报对象的userId
/// @param message 消息前后5条
+(void)showReportReasonListWithCurrentVC:(UIViewController *)currentVC targetType:(GCReportTargetType)targetType targetId:(int64_t)targetId beReportedUserId:(int64_t)beReportedUserId message:(GCMessage *)message reportResulltBlock:(void (^)(BOOL isSuccess))reportResulltBlock{
    [self showReportReasonListWithCurrentVC:currentVC targetType:targetType targetId:targetId beReportedUserId:beReportedUserId message:message didSelectTypeBlock:nil reportResulltBlock:reportResulltBlock];
}

/// 举报
/// @param currentVC 当前控制器
/// @param targetType 举报类型
/// @param targetId 被举报对象的类型id（例如：动态id、评论id等）
/// @param beReportedUserId 被举报对象的userId
/// @param message 消息前后5条
/// @param didSelectTypeBlock 选中某个举报类型回调
/// @param reportResulltBlock 举报结果回调
+ (void)showReportReasonListWithCurrentVC:(UIViewController *)currentVC
                              targetType:(GCReportTargetType)targetType
                                targetId:(int64_t)targetId
                        beReportedUserId:(int64_t)beReportedUserId
                                 message:(GCMessage *)message
                      didSelectTypeBlock:(dispatch_block_t _Nullable)didSelectTypeBlock
                      reportResulltBlock:(void (^)(BOOL isSuccess))reportResulltBlock {
    WeakSelf(currentVC);
    // 接口
    [[[[currentVC.api makeHudOption:MWProgressHudOptionAll]makeDataClass:GCReportReasonListModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCReportReasonListModel *listModel = response.data;
            
            // 展示举报原因
            NSMutableArray *arr = [NSMutableArray new];
            for (GCReportReasonListItemModel *itemModel in listModel.items) {
                [arr addObject:itemModel.name];
            }
            [MWAlerter alertSheetTitle:@"举报原因" items:arr itemAction:^(MWAlerter *alerter, NSInteger index) {
                if (index < arr.count) {
                    GCReportReasonListItemModel *itemModel = listModel.items[index];
                    UIViewController *vc = [GCReportModuleService getReportViewControllerWithTargetType:targetType targetId:targetId beReportedUserId:beReportedUserId reasonId:itemModel.reasonId message:message reportResulltBlock:reportResulltBlock];
                    [weakcurrentVC.navigationController pushViewController:vc animated:YES];
                }
                !didSelectTypeBlock ?: didSelectTypeBlock();
            }];
        }
    }]getReportReasonList];
}
@end
