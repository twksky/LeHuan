//
//  GCAnswerMessageTableViewCell.m
//  GCIM
//
//  Created by 轻风 on 2022/1/28.
//

#import "QX9_GCAnswerMessageTableViewCell_MY7.h"


@interface QX9_GCAnswerMessageTableViewCell_MY7 ()

/** 文本内容 */
@property (nonatomic, strong) UILabel            *textLb;

///问答消息标识
@property (nonatomic, strong) UIImageView *qaSign;


@end

@implementation QX9_GCAnswerMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.qaSign = [UIImageView new];//问答消息标识
        self.qaSign.image = [GCIMModuleService imageNamed:@"im_chat_message_QASign"];
        [self.boxView addSubview:self.qaSign];
        
        //文本
        _textLb = UILabel.new;
        _textLb.numberOfLines = 0;
        _textLb.font = GCFont_Regular(16);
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
    
    GCQuestionAnswerMessageContent *content = data.content;

    _textLb.text = [NSString stringWithFormat:@"问:%@\n答:%@",content.desc,content.answerString];
    if (data.isSender) {
        _textLb.textColor = UIColor.whiteColor;
        
        self.qaSign.image = [GCIMModuleService imageNamed:@"im_chat_message_QASign"];
        [self.qaSign mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.top.offset(0);
            make.width.height.mas_equalTo(20);
        }];

    } else {
        _textLb.textColor = GCColor_Text3;
        
        self.qaSign.image = [GCIMModuleService imageNamed:@"im_chat_message_QASign_r"];
        [self.qaSign mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.top.offset(0);
            make.width.height.mas_equalTo(20);
        }];

    }
}


@end
