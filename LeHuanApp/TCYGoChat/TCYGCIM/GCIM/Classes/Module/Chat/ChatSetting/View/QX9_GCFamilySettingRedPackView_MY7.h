//
//  GCFamilySettingRedPackView.h
//  GCIM
//
//  Created by HuanZheng on 2022/5/12.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilySettingRedPackView_MY7 : UIView
/// 红包池总数
@property (nonatomic, assign) int64_t totalNum;
///点击保存回调
@property (nonatomic, copy) void(^didEditHandler)(NSString *numberStr, NSString *attach);

/// 吊起弹窗
/// @param num 单个红包数值
/// @param attach 附言
/// @param totalNum 总数
+ (instancetype)showWithNum:(NSInteger)num attach:(NSString *_Nullable)attach totalNum:(NSInteger)totalNum;

/// 隐藏
- (void)hide;
@end

NS_ASSUME_NONNULL_END
