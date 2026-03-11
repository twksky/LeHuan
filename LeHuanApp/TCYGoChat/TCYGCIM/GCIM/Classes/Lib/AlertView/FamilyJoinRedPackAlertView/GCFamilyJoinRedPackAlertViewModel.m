//
//  GCFamilyJoinRedPackAlertViewModel.m
//  GCIM
//
//  Created by HuanZheng on 2022/5/10.
//

#import "GCFamilyJoinRedPackAlertViewModel.h"
#import "TCYGCApi+IM.h"
#import "QX9_GCFamilyJoinRedPackModel_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "GCFamilyModel.h"
#import "MWCache+MemoryAndDisk.h"

@implementation GCFamilyJoinRedPackAlertViewModel

/// 获取标题文案
- (NSString *)getTitle {
    return [NSString stringWithFormat:@"%@邀请你加入", self.familyName];
}

/// 获取已加入文案
- (NSString *)getJoinStr {
    if (self.joinNum == 0) {
        return @"";
    }
    return [NSString stringWithFormat:@"已有%lld人成功加入并领取红包", self.joinNum];
}

/// 校验红包信息
- (void)checkRedPackValid {
    if (MWCache.user.family.familyId > 0) {
        !self.joinHandler ?: self.joinHandler(NO, @"你已有家族");
        return;
    }
    @weakify(self);
    [[[[self.api makeDataClass:QX9_GCFamilyJoinRedPackModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCFamilyJoinRedPackModel_MY7 *model = (QX9_GCFamilyJoinRedPackModel_MY7 *)response.data;
        BOOL canJoin = NO;
        if (model.info.totalCoinNum >= model.info.onceCoinNum && model.info.status == GCFamilyJoinRewardStatusOpen) {
            canJoin = YES;
        }
        !self.joinHandler ?: self.joinHandler(canJoin, nil);
    }] makeFailureHandler:^(MWResponseModel *response) {
        !self.joinHandler ?: self.joinHandler(NO, response.msg);
    }] getFamilyJoinRedPackInfo:self.familyId];
}

@end
