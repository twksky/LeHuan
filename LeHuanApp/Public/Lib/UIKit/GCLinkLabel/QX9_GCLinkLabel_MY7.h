//
//  GCLinkLabel.h
//  GCMine
//
//  Created by Yufei on 2022/1/21.
//
// label超链接

#import <UIKit/UIKit.h>
#import <YYText/YYText.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCLinkLabel_MY7 : UIView

- (id)init __attribute__((unavailable("init not available, call instanceWithFont instead")));
- (id)new __attribute__((unavailable("new not available, call instanceWithFont instead")));

@property (nonatomic, strong, readonly) YYLabel * yyLabel;

/// 实例化
/// @param font 普通字体
/// @param linkFont 链接字体
/// @param textColor 普通字体颜色
/// @param textLinkColor 链接字体颜色
+ (QX9_GCLinkLabel_MY7 *)shareInstanceWithFont:(UIFont *)font
                                  linkFont:(UIFont *)linkFont
                                 textColor:(UIColor *)textColor
                             textLinkColor:(UIColor *)textLinkColor;


/// 设置超链文字内容
/// @param text 内容
/// @param linkStr 链接内容 【可以是正则】
/// @param highTapAction 响应
- (void)setText:(NSString *)text linkStr:(NSString *)linkStr hightTapAction:(YYTextAction)highTapAction;


/// 设置超链文字内容【默认的】
/// @param text 内容
/// @param highTapAction 响应
- (void)setText:(NSString *)text hightTapAction:(YYTextAction)highTapAction;


@end

NS_ASSUME_NONNULL_END
