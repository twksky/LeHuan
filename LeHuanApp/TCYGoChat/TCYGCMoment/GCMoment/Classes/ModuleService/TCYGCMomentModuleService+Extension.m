//
//  GCMomentModuleService+Extension.m
//  GCMoment
//
//  Created by alfie on 2022/1/12.
//

#import "GCMomentModuleService+Extension.h"
#import "QX9_GCMomentViewController_MY7.h"
#import "QX9_GCShieldSubViewController_MY7.h"
#import "QX9_GCPersonalMomentViewController_MY7.h"
#import "QX9_GCMomentNotificationModel_MY7.h"
#import <GCPublic/GCApi+Moment.h>
#import <GCPublic/GCUnreadService.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import "QX9_GCMomentDetailViewController_MY7.h"
#import "QX9_GCMomentModel_MY7.h"
#import "QX9_GCMomentPublishManager_MY7.h"
#import "QX9_GCReqPublishMomentModel_MY7.h"
#import "TCYGCPhotoModel.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation TCYGCMomentModuleService (Extension)


/// 获取动态控制器
+ (UIViewController *)getMomentViewController {
    return QX9_GCMomentViewController_MY7.new;
}

/// 获取屏蔽列表
+ (UIViewController *)getShieldViewController {
    return QX9_GCShieldSubViewController_MY7.new;
}

/// 获取个人动态列表
/// @param userInfo 用户信息
+ (UIViewController *)getUserMomentListWithUserInfo:(GCUserModel *)userInfo {
    QX9_GCPersonalMomentViewController_MY7 *ctl = [[QX9_GCPersonalMomentViewController_MY7 alloc] init];
    ctl.owner = userInfo;
    return ctl;
}

/// 获取动态详情控制器
/// @param momentId 动态id
+ (UIViewController *)getMomentDetailWithMomentId:(int64_t)momentId {
    QX9_GCMomentDetailViewController_MY7 *ctl = [[QX9_GCMomentDetailViewController_MY7 alloc] init];
    QX9_GCMomentModel_MY7 *moment = [[QX9_GCMomentModel_MY7 alloc] init];
    moment.momentId = momentId;
    ctl.moment = moment;
    return ctl;
}

/// 获取动态相关红点信息
+ (void)getMomentRedDotInfo {
    [[[[[GCApi new] makeDataClass:GCMomentNotificationMark.class] makeSuccessHandler:^(MWResponseModel *response) {
        GCMomentNotificationMark *model = (GCMomentNotificationMark *)response.data;
        [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMomentNotify badgeType:model.count ? GCBadgeTypeNumber : GCBadgeTypeNone num:model.count];
        GCBadgeType unreadType = GCBadgeTypeNone;
        if (model.hasRedDot) {
            unreadType = GCBadgeTypeRedDot;
        }
        [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMomentAttention badgeType:unreadType num:0];
    }] makeFailureHandler:^(MWResponseModel *response) {
        
    }] getMomentNotifyInfoWithUserId:MWCache.user.userId];
}

/// 组件外部调用发布动态
/*
 parms
 {
   image:'', //动态图片 url
   content:'' //动态内容
   w:图片宽
   h:图片高
 }
 */
+ (void)publishMomentWithParms:(NSDictionary *)parms completion:(void (^)(BOOL isSuccess, NSString *errStr))completion{
    QX9_GCReqPublishMomentModel_MY7 *publishModel = QX9_GCReqPublishMomentModel_MY7.new;
    GCPhotoModel *photoModel = GCPhotoModel.new;
    NSString *imageUrl = @"";
    NSString *content = @"";
    int32_t w = 0;
    int32_t h = 0;
    if (parms[@"image"]) {
        imageUrl = [NSString stringWithFormat:@"%@",parms[@"image"]];
    }
    if (parms[@"content"]) {
        content = [NSString stringWithFormat:@"%@",parms[@"content"]];
    }
    if (parms[@"w"]) {
        w = [NSString stringWithFormat:@"%@",parms[@"w"]].intValue;
    }
    if (parms[@"h"]) {
        h = [NSString stringWithFormat:@"%@",parms[@"h"]].intValue;
    }
    photoModel.src = imageUrl;
    photoModel.width = w;
    photoModel.height = h;
    // 动态类型
    if (imageUrl.length && content.length) {
        publishModel.contentType = GCMomentContentTypeTextPhoto;
    }
    else if (imageUrl.length){
        publishModel.contentType = GCMomentContentTypePhoto;
    }
    else if (content.length){
        publishModel.contentType = GCMomentContentTypeText;
    }
    // 动态文本
    publishModel.text = content.length ? content : @"";
    // 动态图片
    NSArray *imgs = @[photoModel];
    publishModel.pictures = imgs;
    [[QX9_GCMomentPublishManager_MY7 shareInstance] publishMomentWithModel:publishModel completion:^(BOOL isSuccess, NSString * _Nonnull errStr) {
        !completion ?: completion(isSuccess,errStr);
    }];
}

@end

#pragma clang diagnostic pop
