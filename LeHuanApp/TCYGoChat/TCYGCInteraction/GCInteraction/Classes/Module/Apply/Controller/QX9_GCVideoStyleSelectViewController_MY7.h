//
//  GCVideoStyleSelectViewController.h
//  GCInteraction
//
//  Created by HuanZheng on 2022/7/7.
//
// 交友互动-视频推荐视频显示颜色选择 控制器

#import "GCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCVideoStyleSelectViewController_MY7 : GCBaseViewController

/// 视频封面
@property (nonatomic, strong) UIImage *coverImg;

/// 选择回调
@property (nonatomic, copy) void(^doneHandler)(BOOL selectSquareOp);

/// 返回
@property (nonatomic, copy) void(^backHandler)(void);

@end

NS_ASSUME_NONNULL_END
