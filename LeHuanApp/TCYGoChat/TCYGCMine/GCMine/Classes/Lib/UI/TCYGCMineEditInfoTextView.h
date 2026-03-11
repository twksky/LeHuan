//
//  GCMineEditInfoTextView.h
//  GCMine
//
//  Created by pst on 2022/2/7.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCMineEditInfoTextView : UIView
/**
 *  自定义初始化
 *  text：默认文本
 *  placeholdString：placehold文本
 *  maxTextLength：文本最长限制
 */
- (instancetype)initWithFrame:(CGRect)frame text:(NSString *)text placeholdString:(NSString *)placeholdString maxTextLength:(NSInteger)maxTextLength;
// 获取输入的文本
-(NSString *)getInputString;

/// 弹出键盘
- (void)beginEdit;

@end

NS_ASSUME_NONNULL_END
