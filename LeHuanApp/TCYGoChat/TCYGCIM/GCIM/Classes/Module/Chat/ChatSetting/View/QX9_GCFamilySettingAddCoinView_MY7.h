//
//  GCFamilySettingAddCoinView.h
//  GCIM
//
//  Created by HuanZheng on 2022/5/12.
//
// 加入家族红包池添加金币弹窗

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilySettingAddCoinView_MY7 : UIView

@property (nonatomic, copy) void(^inputTextHandler)(NSString *text);

/// 显示
+ (instancetype)showWithNum:(NSInteger)num;

/// 隐藏
- (void)hide;
@end

NS_ASSUME_NONNULL_END
