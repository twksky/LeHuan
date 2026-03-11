//
//  GCInteractionModuleService+Extension.m
//  GCInteraction
//
//  Created by alfie on 2022/7/5.
//

#import "GCInteractionModuleService+Extension.h"
#import "QX9_GCInteractionViewController_MY7.h"
#import "TCYGCApi+Interaction.h"
#import "TCYGCVideoRecommendModel.h"
#import "MWCache+MemoryAndDisk.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCRecommendApplyWaitingViewController_MY7.h"
#import "QX9_GCRecommendApplyViewController_MY7.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"


@implementation GCInteractionModuleService (Extension)

#pragma mark - Get 控制器
/// 获取互动交友控制器
+ (UIViewController *)getInteractionViewController {
    return QX9_GCInteractionViewController_MY7.new;
}

/// 视频推荐申请流程调整
+ (void)jump2ApplyVideoRecommendController:(UIViewController *)fromCtl {
    GCUserModel *userInfo = MWCache.user;
    if (!userInfo.realAuth || !userInfo.idAuth) {
        UIViewController *ctl = [GCIMModuleService getAuthViewControllerWithCreateAuthType:GCCreateAuthTypeVideoRecommend];
        [fromCtl.navigationController pushViewController:ctl animated:YES];
        return;
    }
    
    [[[[GCApi.new makeDataClass:GCRecommendApplyModel.class] makeSuccessHandler:^(MWResponseModel *response) {

        GCRecommendApplyModel *model = (GCRecommendApplyModel *)response.data;
        if ((!model.passVideo.url.length && model.latestApplyStatus == GCApplyVideoRecommendStatusReview) ||
            model.passVideo.url.length) {
            QX9_GCRecommendApplyWaitingViewController_MY7 *ctl = QX9_GCRecommendApplyWaitingViewController_MY7.new;
            [fromCtl.navigationController pushViewController:ctl animated:YES];
            return;
        }
        QX9_GCRecommendApplyViewController_MY7 *ctl = QX9_GCRecommendApplyViewController_MY7.new;
        [fromCtl.navigationController pushViewController:ctl animated:YES];
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        MWToast.show(response.msg);
    }] getVideoRecommendInfoWithUserId:MWCache.user.userId useCache:NO];
}

/// 获取申请视频推荐页面
/// @param isReSubmitMode 是否为重新提交模式
+ (UIViewController *)getVideoRecommendViewController:(BOOL)isReSubmitMode {
    QX9_GCRecommendApplyViewController_MY7 *ctl = QX9_GCRecommendApplyViewController_MY7.new;
    ctl.isReSubmitMode = isReSubmitMode;
    return ctl;
}

@end

#pragma clang diagnostic pop
