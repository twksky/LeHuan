//
//  UIColor+Extension.h
//  GCPublic
//
//  Created by pst on 2022/1/15.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIColor (Extension)


//颜色分量提取，即R,G,B,A，请保证当前颜色域为RGB模式，否则无法获取
@property (nonatomic, assign, readonly) CGFloat red;
@property (nonatomic, assign, readonly) CGFloat green;
@property (nonatomic, assign, readonly) CGFloat blue;
@property (nonatomic, assign, readonly) CGFloat alpha;


/*!
 *  使用16进制的字符串来设置颜色，eg. #ffffff
 *
 *  @param hexString 16进制形式的字符串
 *
 *  @return UIColor对象
 */
+ (UIColor *)colorWithHexString:(NSString *)hexString;


/*!
 *  使用16进制的字符串来设置颜色，eg. #ffffff
 *
 *  @param hexString 16进制形式的字符串
 *
 *  @return UIColor对象
 */
+ (UIColor *)colorWithHexString:(NSString *)hexString alpha:(CGFloat)alpha;

@end

NS_ASSUME_NONNULL_END
