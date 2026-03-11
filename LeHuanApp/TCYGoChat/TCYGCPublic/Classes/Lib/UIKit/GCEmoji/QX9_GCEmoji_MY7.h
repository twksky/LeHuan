//
//  GCEmoji.h
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//
//  Emoji表情工具类

#import <Foundation/Foundation.h>

@interface QX9_GCEmoji_MY7 : NSObject

/** emoji对应的unicode */
@property (nonatomic, copy) NSString            *code;

/** emoji对应的key，由 emoji_ 拼接数字索引组成，例如 @"emoji_0" */
@property (nonatomic, copy) NSString            *key;

/** emoji对应的本地图片名 */
@property (nonatomic, copy) NSString            *imageName;

/// 获取emoji对应的图片
- (UIImage *)image;

/// 将含有emoji表情的字符串转成富文本展示
+ (NSAttributedString *)attributeFromEmojiString:(NSString *)string font:(UIFont *)font;

/// 将含有emoji表情的字符串编码成可以传输的内容
+ (NSString *)encodeEmojiString:(NSString *)string;

/// 获取所有的Emoji表情
+ (NSArray <QX9_GCEmoji_MY7 *> *)allEmojis;

@end



