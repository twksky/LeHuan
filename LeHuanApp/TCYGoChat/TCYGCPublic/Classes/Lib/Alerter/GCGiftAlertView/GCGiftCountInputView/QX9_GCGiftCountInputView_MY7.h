//
//  GCGiftCountInputView.h
//  Pods
//
//  Created by HuanZheng on 2022/1/25.
//
// 礼物弹窗-输入文字部分

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftCountInputView_MY7 : UIView
@property (nonatomic, copy) void(^textDidInputHandler)(NSString *text);
/// 设置按钮名称
- (void)setEnsureBtnName:(NSString *)name;
@end

NS_ASSUME_NONNULL_END
