//
//  GCEmoji.m
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//

#import "QX9_GCEmoji_MY7.h"
#import "GCModuleService.h"

@implementation QX9_GCEmoji_MY7

static NSMutableArray *_allEmojis;
static NSMutableString *_allEmojisString;


- (UIImage *)image {
    return [GCModuleService imageNamed:self.imageName];
}

#pragma mark - 将含有emoji表情的字符串转成富文本展示
+ (NSAttributedString *)attributeFromEmojiString:(NSString *)string font:(UIFont *)font {
    
    NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithString:string];
    
    NSString *pattern = @"\\[emoji_\\w{0,6}\\]";
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern options:0 error:nil];
    if (!regex) {
        return attributeString;
    }
    
    NSArray *resultArr = [regex matchesInString:string options:0 range:NSMakeRange(0, string.length)];
    for (NSInteger i = resultArr.count - 1; i >= 0; i --) {
        NSTextCheckingResult *result = resultArr[i];
        int index = [[string substringWithRange:NSMakeRange(result.range.location+7, result.range.length-8)] intValue];
        if (index < self.allEmojis.count) {
            UIImage *image = [GCModuleService imageNamed:self.allEmojis[index].imageName];
            if (image) {
                NSTextAttachment *attachment = [NSTextAttachment new];
                attachment.image = image;
                attachment.bounds = CGRectMake(0, -4, font.lineHeight, font.lineHeight);
                NSAttributedString *attrImageStr = [NSAttributedString attributedStringWithAttachment:attachment];
                [attributeString replaceCharactersInRange:result.range withAttributedString:attrImageStr];
            }
        }
    }
    return attributeString;
}


#pragma mark - 将含有emoji表情的字符串编码成可以传输的内容
+ (NSString *)encodeEmojiString:(NSString *)text {
    __block NSMutableString *result = [NSMutableString string];
    if (!_allEmojisString) [self allEmojis];
    [text enumerateSubstringsInRange:NSMakeRange(0, text.length) options:NSStringEnumerationByComposedCharacterSequences usingBlock:^(NSString *substring, NSRange substringRange, NSRange enclosingRange, BOOL *stop) {
        if ([_allEmojisString containsString:substring]) {
            for (QX9_GCEmoji_MY7 *emoji in self.allEmojis) {
                if ([emoji.code isEqualToString:substring]) {
                    [result appendString:emoji.key];
                    break;
                }
            }
        } else {
            [result appendString:substring];
        }
   }];
    return result;
}



#pragma mark - 获取所有的Emoji表情图片
+ (NSMutableArray <QX9_GCEmoji_MY7 *> *)allEmojis {
    if (!_allEmojis) {
        _allEmojis = NSMutableArray.array;
        NSArray *emojiArray = @[
                @"emoji_1f603",
                @"emoji_1f60d",
                @"emoji_1f612",
                @"emoji_1f633",
                @"emoji_1f601",
                @"emoji_1f618",
                @"emoji_1f609",
                @"emoji_1f620",
                @"emoji_1f61e",
                @"emoji_1f625",
                @"emoji_1f62d",
                @"emoji_1f61d",
                @"emoji_1f621",
                @"emoji_1f623",
                @"emoji_1f614",
                @"emoji_1f604",
                @"emoji_1f637",
                @"emoji_1f61a",
                @"emoji_1f613",
                @"emoji_1f602",
                @"emoji_1f60a",
                @"emoji_1f622",
                @"emoji_1f61c",
                @"emoji_1f628",
                @"emoji_1f630",
                @"emoji_1f632",
                @"emoji_1f60f",
                @"emoji_1f631",
                @"emoji_1f62a",
                @"emoji_1f616",
                @"emoji_1f60c",
                @"emoji_1f47f",
                @"emoji_1f47b",
                @"emoji_1f385",
                @"emoji_1f467",
                @"emoji_1f466",
                @"emoji_1f469",
                @"emoji_1f468",
                @"emoji_1f436",
                @"emoji_1f431",
                @"emoji_1f44d",
                @"emoji_1f44e",
                @"emoji_1f44a",
                @"emoji_270a",
                @"emoji_270c",
                @"emoji_1f4aa",
                @"emoji_1f44f",
                @"emoji_1f448",
                @"emoji_1f446",
                @"emoji_1f449",
                @"emoji_1f447",
                @"emoji_1f44c",
                @"emoji_2764",
                @"emoji_1f494",
                @"emoji_1f64f",
                @"emoji_2600",
                @"emoji_1f319",
                @"emoji_1f31f",
                @"emoji_26a1",
                @"emoji_2601",
                @"emoji_2614",
                @"emoji_1f341",
                @"emoji_1f33b",
                @"emoji_1f343",
                @"emoji_1f457",
                @"emoji_1f380",
                @"emoji_1f444",
                @"emoji_1f339",
                @"emoji_2615",
                @"emoji_1f382",
                @"emoji_1f559",
                @"emoji_1f37a",
                @"emoji_1f50d",
                @"emoji_1f4f1",
                @"emoji_1f697",
                @"emoji_1f381",
                @"emoji_26bd",
                @"emoji_1f4a3",
                @"emoji_1f48e",
              ];

        NSArray *codeArr = @[
            @(0x1f603),
            @(0x1f60d),
            @(0x1f612),
            @(0x1f633),
            @(0x1f601),
            @(0x1f618),
            @(0x1f609),
            @(0x1f620),
            @(0x1f61e),
            @(0x1f625),
            @(0x1f62d),
            @(0x1f61d),
            @(0x1f621),
            @(0x1f623),
            @(0x1f614),
            @(0x1f604),
            @(0x1f637),
            @(0x1f61a),
            @(0x1f613),
            @(0x1f602),
            @(0x1f60a),
            @(0x1f622),
            @(0x1f61c),
            @(0x1f628),
            @(0x1f630),
            @(0x1f632),
            @(0x1f60f),
            @(0x1f631),
            @(0x1f62a),
            @(0x1f616),
            @(0x1f60c),
            @(0x1f47f),
            @(0x1f47b),
            @(0x1f385),
            @(0x1f467),
            @(0x1f466),
            @(0x1f469),
            @(0x1f468),
            @(0x1f436),
            @(0x1f431),
            @(0x1f44d),
            @(0x1f44e),
            @(0x1f44a),
            @(0x270a),
            @(0x270c),
            @(0x1f4aa),
            @(0x1f44f),
            @(0x1f448),
            @(0x1f446),
            @(0x1f449),
            @(0x1f447),
            @(0x1f44c),
            @(0x2764),
            @(0x1f494),
            @(0x1f64f),
            @(0x2600),
            @(0x1f319),
            @(0x1f31f),
            @(0x26a1),
            @(0x2601),
            @(0x2614),
            @(0x1f341),
            @(0x1f33b),
            @(0x1f343),
            @(0x1f457),
            @(0x1f380),
            @(0x1f444),
            @(0x1f339),
            @(0x2615),
            @(0x1f382),
            @(0x1f559),
            @(0x1f37a),
            @(0x1f50d),
            @(0x1f4f1),
            @(0x1f697),
            @(0x1f381),
            @(0x26bd),
            @(0x1f4a3),
            @(0x1f48e),
        ];
        NSMutableArray *arr = NSMutableArray.array;
        _allEmojisString = NSMutableString.string;
        for (int i = 0; i < emojiArray.count; i++) {
            QX9_GCEmoji_MY7 *emoji = QX9_GCEmoji_MY7.new;
            int code = [codeArr[i] intValue];
            int symbol = ((((0x808080F0 | (code & 0x3F000) >> 4) | (code & 0xFC0) << 10) | (code & 0x1C0000) << 18) | (code & 0x3F) << 24);
            NSString *emojiString = [[NSString alloc] initWithBytes:&symbol length:sizeof(symbol) encoding:NSUTF8StringEncoding];
            if (!emojiString) emojiString = [NSString stringWithFormat:@"%C", (unichar)code];
            [_allEmojisString appendString:emojiString];
            emoji.code = emojiString;
            emoji.key = [NSString stringWithFormat:@"[emoji_%d]", i];
            emoji.imageName = emojiArray[i];
            if (emojiString) {
                [_allEmojis addObject:emoji];
            } else {
                [arr addObject:@(code)];
//                [_allEmojis addObject:emoji];
            }
        }
        NSLog(@"-------------------------- 结束：--------------------------");
    }
    return _allEmojis;
}




@end
