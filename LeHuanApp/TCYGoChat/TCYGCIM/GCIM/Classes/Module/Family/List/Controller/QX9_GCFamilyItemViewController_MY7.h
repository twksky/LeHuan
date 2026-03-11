//
//  GCFamilyItemViewController.h
//  GCIM
//
//  Created by 与非 on 2022/1/12.
//
//  家族列表 子控制器 （同城、附近、日榜、周榜）

#import "GCBaseTableViewController.h"
#import <AFPageClient/AFPageClient.h>

//家族类型
typedef NS_ENUM(NSInteger,GCSubFamilyType)
{
    GCSubFamilyTypeNone = 0,
    GCSubFamilyTypeSameCity, //同城
    GCSubFamilyTypeNearby,   //附近
    GCSubFamilyTypeDayRank, // 日榜
    GCSubFamilyTypeWeekRank, // 周榜
    GCSubFamilyTypeAll,     // 全部
};

@interface QX9_GCFamilyItemViewController_MY7 : GCBaseViewController<AFPageClientChildViewControllerDelegate>

/// 加入家族成功回调
@property (nonatomic, copy) void(^joinFamilySuccess)(void);

- (id)init __attribute__((unavailable("init not available, call shareInstance instead")));
- (id)new __attribute__((unavailable("new not available, call shareInstance instead")));
- (instancetype)initWithType:(GCSubFamilyType)type;

/// 加载数据
- (void)loadData;

/// 随机弹入群红包
- (void)showRandFamilyJoinRedPack;
@end


