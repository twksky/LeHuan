//
//  GCSettingFamilyContentVC.h
//  GCIM
//
//  Created by xqh on 2022/2/21.
//
// 家族名字、宣言、公告修改


#import "GCBaseViewController.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCFamilyDetailModel.h>


@interface QX9_GCSettingFamilyContentVC_MY7 : GCBaseViewController

- (id)init __attribute__((unavailable("init not available, call initWithViewType instead")));
- (id)new __attribute__((unavailable("new not available, call initWithViewType instead")));


- (instancetype)initWithViewType:(GCFamilyUpdateType)updateType;

@property (nonatomic, strong) GCFamilyDetailModel *familyDetail;

@end

