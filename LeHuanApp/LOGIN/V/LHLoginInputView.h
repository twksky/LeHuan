//
//  LeHuanAppInputView.h
//  LeHuanApp
//
//  Created by twksky on 2025/1/19.
//
//  文本输入view
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol GCLoginInputViewDelegate <NSObject>
// 输入文本改变
-(void)input_textFieldDidChangeWithText:(NSString *)text view:(UIView *)view;
@end

@interface LHLoginInputView : UIView

/** 左侧图标 */
@property (nonatomic, strong) NSString *iconImgName;
/** placehold文本 */
@property (nonatomic, strong) NSString *placeholdString;
/** 清空按钮距离屏幕右边位置 */
@property (nonatomic, assign) CGFloat clearBtnMarginRight;
/**
 *  键盘区
 */
/** 是否键盘纯数字 ，默认 NO*/
@property (nonatomic, assign) BOOL isNumberKB;
/** 是否显示键盘 ，默认NO*/
@property (nonatomic, assign) BOOL isShowKB;
/** 设置键盘为密码输入，默认NO */
@property (nonatomic, assign) BOOL isSecretKB;
///是否显示地区按钮
@property (nonatomic, assign) BOOL isShowRegion;
/**
 *  文本长度区
 */
/** 文本最长限制 */
@property (nonatomic, assign) NSInteger maxTextLength;
/** 文本大于等于多少，激活 按钮 */
@property (nonatomic, assign) NSInteger enableBtnLength;
/** 设置输入文本字体 */
@property (nonatomic, strong) UIFont *inputFont;

/**
 *  下一步按钮区
 */
/** nextBtnTitle */
@property (nonatomic, strong) NSString *nextBtnTitle;
/** 是否隐藏下一步按钮 */
@property (nonatomic, assign) BOOL isHideNextBtn;
/** 设置下一步按钮的颜色和激活状态不受 input文本输入字数影响,默认,NO */
@property (nonatomic, assign) BOOL isNoCareInput;


/** delegate */
@property (nonatomic, weak) id <GCLoginInputViewDelegate> delegate;
/**
 *  方法
 */
/** 点击下一步按钮 */
@property (nonatomic, copy) void(^didLoginInputViewActionHandle)(void);

@property (nonatomic, copy) void(^getRegionActBack)(UIButton *regionBtn);
// 获取输入文本数据
-(NSString *)getInputTextString;
// 设置下一步按钮的可点击状态
-(void)setNextBtnEnable:(BOOL)enable;

@end

NS_ASSUME_NONNULL_END
