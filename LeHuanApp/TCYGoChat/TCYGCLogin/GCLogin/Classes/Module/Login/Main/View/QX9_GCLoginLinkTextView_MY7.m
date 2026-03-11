//
//  GCLoginLinkTextView.m
//  GCLogin
//
//  Created by pst on 2022/1/15.
//

#import "QX9_GCLoginLinkTextView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCLoginLinkTextView_MY7 ()<UITextViewDelegate>
@property (nonatomic, strong, readonly) NSArray<GCLoginLinkTextModel *> *linkTextModels;
@end

@implementation QX9_GCLoginLinkTextView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupViews];
    }
    return self;
}

#pragma mark -- UI

- (void)setupViews {
    self.backgroundColor = [UIColor clearColor];
    self.editable = NO;
    self.scrollEnabled = YES;
    self.delegate = self;
    self.selectable = YES; // 默认YES，如果为NO，会导致点击链接的文本无响应
}



#pragma mark - UITextViewDelegate
- (BOOL)textView:(UITextView *)textView shouldInteractWithURL:(nonnull NSURL *)URL inRange:(NSRange)characterRange interaction:(UITextItemInteraction)interaction  API_AVAILABLE(ios(10.0)){
    return [self __clickTextView:textView shouldInteractWithURL:URL inRange:characterRange];
}

#pragma mark - action

/**
 *  设置链接文本
 *  @param fullText ：全文本内容
 *  @param fullTextAttributes ：文本设置
 *  @param linkTextModels ：链接model
 *  @param linkTextAttributes ：链接文本设置
 */
- (void)setFullText:(NSString *)fullText
 fullTextAttributes:(nullable NSDictionary *)fullTextAttributes
     linkTextModels:(NSArray<GCLoginLinkTextModel *> *)linkTextModels
 linkTextAttributes:(NSDictionary *)linkTextAttributes{
    _linkTextModels = linkTextModels;
    
    NSMutableAttributedString *fullAttributedString = [[NSMutableAttributedString alloc] initWithString:fullText];
    [fullAttributedString addAttributes:fullTextAttributes
                                  range:NSMakeRange(0, fullAttributedString.length)];
    
    // 需要链接的文本
    for (GCLoginLinkTextModel *linkTextModel in linkTextModels) {
        [self getLinkTextRangeArrWithFullText:fullText linkText:linkTextModel.linkText];
        NSRange linkRange = [fullText rangeOfString:linkTextModel.linkText];// 链接字符串的范围
        NSString *linkUrl = linkTextModel.linkUrl;                          //
        if ([linkUrl isEqualToString:@"loginPrivacy3"] || [linkUrl isEqualToString:@"loginPrivacy4"]) {
            linkRange.length = linkRange.length - 1;
        }
        NSMutableDictionary *lastLinkTextAttributes = [NSMutableDictionary dictionaryWithDictionary:linkTextAttributes];
        [lastLinkTextAttributes setValue:linkUrl forKey:NSLinkAttributeName];
        [fullAttributedString addAttributes:lastLinkTextAttributes
                                      range:linkRange];
    }
    self.attributedText = fullAttributedString;
    //设置被点击字体颜色
    self.linkTextAttributes = linkTextAttributes;
}

// 链接文本设置
- (BOOL)__clickTextView:(UITextView *)textView shouldInteractWithURL:(nonnull NSURL *)URL inRange:(NSRange)characterRange {
    NSAssert(URL != nil, @"请检查你的链接的linkUrl是不是中文，如果是请修改");
    NSString *clickText = [textView.text substringWithRange:characterRange];
    NSString *clickUrl = [URL absoluteString];
    
    for (GCLoginLinkTextModel *linkTextModel in self.linkTextModels) {
        NSString *linkText = linkTextModel.linkText;
        NSString *linkUrl = linkTextModel.linkUrl;
        
        if ([clickText isEqualToString:linkText]) {
            if ([clickUrl isEqualToString:linkUrl] == NO) {
                GCLog(@"Error:链接出错，请确认(点击的文本是%@,却对应到了%@文本的链接地址)", clickText, linkText);
            }
            !linkTextModel.linkBlock ?: linkTextModel.linkBlock(linkText, linkUrl);
        }
    }
    
    return NO;  //这里返回NO可以避免长按连接弹出actionSheet框
}

// 获取链接文本range数组
-(NSMutableArray *)getLinkTextRangeArrWithFullText:(NSString *)fullText linkText:(NSString *)linkText{
    NSMutableArray *array = [NSMutableArray array];
    NSInteger i = 0;
    while (i < fullText.length && i + linkText.length < fullText.length) {
        NSString *tpString = [fullText substringWithRange:NSMakeRange(i, linkText.length)];
        if ([tpString isEqualToString:linkText]) {
//            NSRange tpRange = NSMakeRange(i, linkText.length);
            [array addObject:@(i)];
            i = i + linkText.length;
        }
        else {
            i = i + 1;
        }
    }
    return array;
}
@end

@implementation TCYGCLoginLinkTextModel

- (instancetype)initWithLinkText:(NSString *)linkText
                         linkUrl:(NSString *)linkUrl
                       linkBlock:(void(^)(NSString *bLinkText, NSString *bLinkUrl))linkBlock
{
    self = [super init];
    if (self) {
        _linkText = linkText;
        _linkUrl = linkUrl;
        _linkBlock = linkBlock;
    }
    return self;
}

@end
