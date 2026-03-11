//
//  GCTextMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "QX9_GCTextMessageTableViewCell_MY7.h"

@implementation QX9_GCTextMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.topSign = [UIImageView new];//问答消息标识
        self.topSign.image = [GCIMModuleService imageNamed:@"im_chat_message_topSign_l"];
        self.topSign.hidden = YES;
        [self.boxView addSubview:self.topSign];

        //文本
        _textLb = UILabel.new;
        _textLb.numberOfLines = 0;
        _textLb.font = GCFont_Regular(14);
        _textLb.lineBreakMode = NSLineBreakByCharWrapping;
        [_textLb setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisHorizontal)];
        [self.boxView addSubview:_textLb];

        //布局
        [_textLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(14);
            make.right.offset(-14);
            make.top.offset(10);
            make.bottom.offset(-10);
        }];
    }
    return self;
}


- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    
    [super attachData:data atIndexPath:indexPath];
    
    GCTextMessageContent *content = data.content;
    _textLb.text = content.text;
    self.topSign.hidden = !content.top;
    
    if (data.isSender) {
        _textLb.textColor = UIColor.whiteColor;
        
        self.topSign.image = [GCIMModuleService imageNamed:@"im_chat_message_topSign_l"];
        [self.topSign mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.top.offset(0);
            make.width.height.mas_equalTo(20);
        }];

    } else {
        _textLb.textColor = GCColor_Text1;
        
        self.topSign.image = [GCIMModuleService imageNamed:@"im_chat_message_topSign_r"];
        [self.topSign mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.top.offset(0);
            make.width.height.mas_equalTo(20);
        }];

    }
}


@end
