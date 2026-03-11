//
//  GCLinkTextMessageTableViewCell.m
//  GCIM
//
//  Created by xqh on 2022/3/8.
//

#import "QX9_GCLinkTextMessageTableViewCell_MY7.h"

@implementation QX9_GCLinkTextMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        //文本
        _textLb = [YYLabel new];
        _textLb.frame = CGRectMake(0, 32, UIScreen.mainScreen.bounds.size.width, 16);
        _textLb.textVerticalAlignment = YYTextVerticalAlignmentTop;
        _textLb.textAlignment = NSTextAlignmentLeft;
        _textLb.numberOfLines = 0;
        _textLb.textColor = UIColor.whiteColor;
        _textLb.font = GCFont_Regular(16);
        [self.boxView addSubview:_textLb];

        //布局
        [_textLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(14);
            make.right.offset(-14);
            make.top.offset(10);
            make.bottom.offset(-10);
        }];
        [self.boxView removeGestureRecognizer:self.boxTap];
    }
    return self;
}


- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    
    [super attachData:data atIndexPath:indexPath];
    
    GCSystemMessageContent *content = data.content;
    if (content.attributeText.length) {
        self.textLb.text = nil;
        self.textLb.attributedText = content.attributeText;
        __weak typeof(self) weakSelf = self;
        content.tapLinkTypeAction = ^(GCServiceTipMessageModel *model) {
            if ([weakSelf.delegate respondsToSelector:@selector(messageCell:tapActionAtServiceTipsModel:)]) {
                [weakSelf.delegate messageCell:weakSelf tapActionAtServiceTipsModel:model];
            }
        };
    } else {
        self.textLb.attributedText = nil;
        self.textLb.textColor = GCColor_Text1;
        self.textLb.font = GCFont_Regular(16);
        self.textLb.text = content.text;
    }

}


@end
