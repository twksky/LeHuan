//
//  LHLoginRegisterInputView.h
//  LeHuanApp
//
//  Created by twksky on 2023/12/7.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol GCRegisterInputViewDelegate <NSObject>
// 输入文本改变
-(void)input_textFieldDidChangeWithText:(NSString *)text view:(UIView *)view;

-(void)regionSelert:(UIButton *)button;
@end

@interface LHLoginRegisterInputView : UIView
@property (nonatomic, assign) NSInteger maxTextLength;
/** placehold文本 */
@property (nonatomic, strong) NSString *placeholdString;

@property (nonatomic, weak) id <GCRegisterInputViewDelegate> delegate;

-(NSString *)getInputTextString;

- (void)setKeyboardType:(UIKeyboardType) keyboardType;

/** 设置键盘为密码输入，默认NO */
@property (nonatomic, assign) BOOL isSecretKB;

/** 设置键盘为密码输入，默认NO */
@property (nonatomic, assign) BOOL isShowLeft;

@end

NS_ASSUME_NONNULL_END
