//
//  GCSettingFamilyApplySubVC.h
//  GCIM
//
//  Created by xqh on 2022/2/23.
//

#import "GCBaseTableViewController.h"


typedef NS_ENUM(NSUInteger, GCSettingFamilyApplyType) {
    GCSettingFamilyApplyType_join,///<申请加入
    GCSettingFamilyApplyType_exit,///<申请退出
};


static NSString * const GCNotification_FamilyApplyBadge = @"GCNotification_FamilyApplyBadge";


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCSettingFamilyApplySubVC_MY7 : GCBaseTableViewController

@property (nonatomic, assign) GCSettingFamilyApplyType type;

@property (nonatomic, assign) int64_t familyId;

@end

NS_ASSUME_NONNULL_END
