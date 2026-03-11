//
//  GCTaskRedPackageView.h
//  AFBrowser
//
//  Created by Yufei on 2022/3/24.
//
// 任务完成 红包弹窗

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN


@interface QX9_GCTaskRedPackageView_MY7 : UIView



@property (nonatomic, copy) void(^closeBlk)(void);
/// 显示数据
/// @param taskName 任务名
/// @param reward 收益
- (void)setTaskName:(NSString *)taskName reward:(NSString *)reward;

@end

NS_ASSUME_NONNULL_END
