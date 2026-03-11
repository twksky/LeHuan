//
//  GCMineEditInfoTextFieldView.h
//  GCMine
//
//  Created by pst on 2022/2/7.
//
//  编辑资料textfield
#import <UIKit/UIKit.h>

@protocol GCMineEditInfoTextFieldViewDelegate <NSObject>
// 输入文本改变
-(void)mineEdit_textFieldDidChangeWithText:(NSString *)text view:(UIView *)view;
@end

@interface GCMineEditInfoTextFieldView : UIView
/**
 *  自定义初始化
 *  text：默认文本
 *  placeholdString：placehold文本
 *  maxTextLength：文本最长限制
 */
- (instancetype)initWithFrame:(CGRect)frame text:(NSString *)text placeholdString:(NSString *)placeholdString maxTextLength:(NSInteger)maxTextLength;

/** delegate */
@property (nonatomic, weak) id <GCMineEditInfoTextFieldViewDelegate> delegate;

// 获取输入的文本
-(NSString *)getInputString;

- (UIView *)getTextBgView;
@end


