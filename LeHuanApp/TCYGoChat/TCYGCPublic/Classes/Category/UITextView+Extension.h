//
//  UITextView+Extension.h
//  GCMine
//
//  Created by pst on 2022/2/7.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UITextView (Extension)
/**
 *  UITextView+placeholder
 */
@property (nonatomic, copy) NSString *gc_placeHolder;
/**
 *  IQKeyboardManager等第三方框架会读取placeholder属性并创建UIToolbar展示
 */
@property (nonatomic, copy) NSString *placeholder;
/**
 *  placeHolder颜色
 */
@property (nonatomic, strong) UIColor *gc_placeHolderColor;
@end

NS_ASSUME_NONNULL_END
