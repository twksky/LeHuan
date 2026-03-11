//
//  GCLinkLabel.m
//  GCMine
//
//  Created by Yufei on 2022/1/21.
//

#import "QX9_GCLinkLabel_MY7.h"

#import <YYText/YYText.h>

#import <GCPublic/GCPublic.h>

@interface QX9_GCLinkLabel_MY7 ()

@property (nonatomic, strong) UIFont * font;
@property (nonatomic, strong) UIFont * fontLink;

@property (nonatomic, strong) UIColor * textColor;
@property (nonatomic, strong) UIColor * textLinkColor;

@property (nonatomic, strong) YYLabel * yyLabel;
@property (nonatomic, strong) YYTextContainer * container;

@property (nonatomic, copy) YYTextAction highlightTapAction;

@end

@implementation QX9_GCLinkLabel_MY7

+ (QX9_GCLinkLabel_MY7 *)shareInstanceWithFont:(UIFont *)font
                         linkFont:(UIFont *)linkFont
                        textColor:(UIColor *)textColor
                    textLinkColor:(UIColor *)textLinkColor {
    
    QX9_GCLinkLabel_MY7 * util = [[QX9_GCLinkLabel_MY7 alloc] initUnique];
    util.font = font;
    util.fontLink = linkFont;
    util.textColor = textColor;
    util.textLinkColor = textLinkColor;
    [util addSubview:util.yyLabel];
    
    [util.yyLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(util);
        
    }];
    return util;
}


- (instancetype)initUnique {
    self = [super init];
    return self;
}

- (void)setText:(NSString *)text linkStr:(NSString *)linkStr hightTapAction:(YYTextAction)highTapAction {
    
    [self setText:text linkReg: [NSString stringWithFormat:@"%@",linkStr]];
    self.highlightTapAction = highTapAction;
    
}

- (void)setText:(NSString *)text hightTapAction:(YYTextAction)highTapAction {
    
    self.highlightTapAction = highTapAction;
    //电话 网址
    NSString * reg = @"((http[s]{0,1}|ftp)://[a-zA-Z0-9\\.\\-]+\\.([a-zA-Z]{2,4})(:\\d+)?(/[a-zA-Z0-9\\.\\-~!@#$%^&*+?:_/=<>]*)?)|(www.[a-zA-Z0-9\\.\\-]+\\.([a-zA-Z]{2,4})(:\\d+)?(/[a-zA-Z0-9\\.\\-~!@#$%^&*+?:_/=<>]*)?)";
    [self setText:text linkReg:reg];
    
    
}

- (void)setText:(NSString *)text linkReg:(NSString *)linkReg {
    
    NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:text];
    
    [attrStr addAttributes:@{NSFontAttributeName:self.font,NSForegroundColorAttributeName:self.textColor} range:NSMakeRange(0, text.length)];
    
    // 匹配条件
    NSString *regulaStr = linkReg;
    NSError *error = NULL;
    // 根据匹配条件，创建了一个正则表达式
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:regulaStr options:NSRegularExpressionCaseInsensitive error:&error];
    
    if (!regex) {
        NSLog(@"正则创建失败error！= %@", [error localizedDescription]);
    } else {
        NSArray *allMatches = [regex matchesInString:attrStr.string options:NSMatchingReportCompletion range:NSMakeRange(0, attrStr.string.length)];
        for (NSTextCheckingResult *match in allMatches) {
            NSString *substrinsgForMatch2 = [attrStr.string substringWithRange:match.range];
            NSMutableAttributedString *one = [[NSMutableAttributedString alloc] initWithString:substrinsgForMatch2];
            // 利用YYText设置一些文本属性
            one.yy_font = self.fontLink;
            one.yy_underlineStyle = NSUnderlineStyleNone;//NSUnderlineStyleSingle;
            one.yy_color = self.textLinkColor;
            YYTextBorder *border = [YYTextBorder new];
            border.cornerRadius = 3;
            border.insets = UIEdgeInsetsMake(-2, -1, -2, -1);
            //设定颜色则点击的时候，点击链接的时候链接颜色不会变
            // border.fillColor = [UIColor greenColor];
            YYTextHighlight *highlight = [YYTextHighlight new];
            [highlight setFont:self.fontLink];
            [highlight setBorder:border];
            [highlight setColor:[self.textLinkColor colorWithAlphaComponent:0.7]];
            [one yy_setTextHighlight:highlight range:one.yy_rangeOfAll];
            // 根据range替换字符串
            [attrStr replaceCharactersInRange:match.range withAttributedString:one];
        }
    }
    self.yyLabel.attributedText = attrStr;
//    //  获得YYLabel的布局信息
//    YYTextContainer *container = [YYTextContainer containerWithSize:CGSizeMake(Screen_W -10*2, MAXFLOAT)];
//    YYTextLayout *textLayout = [YYTextLayout layoutWithContainer:container text:attrStr];
//    self.yyLabel.textLayout = textLayout;
//    CGFloat yyLabelHeight = textLayout.textBoundingSize.height;
//    NSLog(@"height is");
 
    __weak typeof(self) weakSelf = self;
    self.yyLabel.highlightTapAction = ^(UIView *containerView, NSAttributedString *text, NSRange range, CGRect rect) {
//        NSLog(@"点击链接%@",[text.string substringWithRange:range]);
        !weakSelf.highlightTapAction?:weakSelf.highlightTapAction(containerView,text,range,rect);
    };
    
}

- (void)layoutSubviews {
    self.yyLabel.preferredMaxLayoutWidth = self.bounds.size.width;
}

#pragma mark- Getting
- (YYLabel *)yyLabel {
    if (!_yyLabel) {
        _yyLabel = [[YYLabel alloc] init];
        _yyLabel.numberOfLines = 0;
        _yyLabel.preferredMaxLayoutWidth = Screen_W;
    }
    return _yyLabel;
}


- (YYTextContainer *)container {
    if (!_container) {
        _container = [[YYTextContainer alloc] init];
    }
    return _container;
}

@end
