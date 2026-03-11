//
//  GCHotChatFormulaViewController.h
//  Pods
//
//  Created by HuanZheng on 2022/4/13.
//
// 热聊合成配方控制器

#import "GCBaseViewController.h"

@class QX9_GCHotChatCompondModel_MY7;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHotChatFormulaViewController_MY7 : GCBaseViewController

@property (nonatomic, strong) QX9_GCHotChatCompondModel_MY7 *model;
//是否需要显示获得免费礼物动画
@property (nonatomic, assign) BOOL needShowGetGiftAnimation;

/// 是否已经添加礼物到能量槽
@property (nonatomic, copy) void(^hasAddedGiftHandler)(BOOL hasAdded, QX9_GCHotChatFormulaViewController_MY7 *ctl);
/// 金币数变化
@property (nonatomic, copy) void(^coinChangeHandler)(int64_t coin);
/// 合成失败，parentController 刷新数据
@property (nonatomic, copy) void(^wakeupFailHandler)(int32_t seriesId);

/// 将所有礼物回退到背包
- (void)returnAllGiftToPack;

/// 执行获得免费礼物动画
- (void)doGetFreeGfitAnimation;

/// 重新播放动画
- (void)reStartAnimationIfNeed;

/// 是否能够返回背包礼物
- (BOOL)ifCanReturnGiftToPack;

/// 将免费礼物状态设为未激活，避免执行动画前就亮起
- (void)resetFirstGiftState;

@end

NS_ASSUME_NONNULL_END
