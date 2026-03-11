//
//  GCQuestionMessageTableViewCell.m
//  GCIM
//
//  Created by 轻风 on 2022/1/28.
//

#import "QX9_GCQuestionMessageTableViewCell_MY7.h"
#import <GCPublic/GCMsgQuestionModel.h>



@interface QX9_GCQuestionMessageTableViewCell_MY7 ()

/** 文本内容 */
@property (nonatomic, strong) UILabel            *textLb;

///问答消息标识
@property (nonatomic, strong) UIImageView *qaSign;
/// 回答背景
@property (nonatomic, strong) UIView *answerBgView;

@end

@implementation QX9_GCQuestionMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.qaSign = [UIImageView new];//问答消息标识
        self.qaSign.image = [GCIMModuleService imageNamed:@"im_chat_message_QASign"];
        [self.boxView addSubview:self.qaSign];
//        [self.qaSign mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.left.top.offset(0);
//            make.width.height.mas_equalTo(20);
//        }];
        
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

        self.answerBgView = [UIView new];
        self.answerBgView.backgroundColor = GCColorFromStringA(@"#2F2F31", 0.3);
        [self.answerBgView roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [self.contentView addSubview:self.answerBgView];
        
    }
    return self;
}

- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    
    GCQuestionAnswerMessageContent *content = data.content;
    _textLb.text = content.desc;
    
    
    CGFloat btnBg_H = 10 + 34 * content.answers.count + (content.answers.count - 1) *12 + 10;

    CGFloat content_W = UIScreen.mainScreen.bounds.size.width - 187;
    CGFloat text_H = [_textLb sizeThatFits:CGSizeMake(content_W, CGFLOAT_MAX)].height;
    text_H = fmax(text_H + 20, 42);
    [self.boxView mas_updateConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(ceilf(text_H));
//        make.bottom.offset(content.answerToMsgId > 0 ? -20 : -btnBg_H-20 - 10);
    }];

    
    [self createAnswerBtn:content];

    if (content.answerToMsgId > 0) {
//        btnBg_H = 0;
    }
    if (data.isSender) {
        _textLb.textColor = UIColor.whiteColor;
      
        self.qaSign.image = [GCIMModuleService imageNamed:@"im_chat_message_QASign"];
        [self.qaSign mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.top.offset(0);
            make.width.height.mas_equalTo(20);
        }];

        [self.answerBgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.boxView.mas_right);
            make.top.equalTo(self.boxView.mas_bottom).offset(10);
            make.left.offset(38);
            make.height.mas_equalTo(btnBg_H);
        }];

    } else {
        _textLb.textColor = GCColor_Text3;
        
        self.qaSign.image = [GCIMModuleService imageNamed:@"im_chat_message_QASign_r"];
        [self.qaSign mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.top.offset(0);
            make.width.height.mas_equalTo(20);
        }];
        
        [self.answerBgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.boxView.mas_left);
            make.top.equalTo(self.boxView.mas_bottom).offset(10);
            make.right.offset(-38);
            make.height.mas_equalTo(btnBg_H);
        }];
    }

}

- (void)createAnswerBtn:(GCQuestionAnswerMessageContent *)content {

    for (UIButton *btn in self.answerBgView.subviews) {
        [btn removeFromSuperview];
    }
//    self.answerBgView.hidden = content.answerToMsgId > 0;
    if (content.answerToMsgId > 0) {
//        return;
    }
    
    NSArray *arrayAnswer = [NSArray yy_modelArrayWithClass:GCMsgQuestionAnswerModel.class json:content.answers];

    
    for (int i = 0; i < arrayAnswer.count; i ++) {
        GCMsgQuestionAnswerModel * model = arrayAnswer[i];

        UIButton *btn = [UIButton new];
        [btn setTitle:model.answer forState:UIControlStateNormal];
        [btn setTitleColor:content.answerToMsgId > 0 ? [UIColor colorWithHexString:@"#DBDBDD"] : GCColor_Text1 forState:UIControlStateNormal];
        btn.titleLabel.font = GCFont_Regular(14);
        btn.backgroundColor = GCColorFromString(@"#F7F7F8");
        btn.tag = 10000 +i;
        btn.enabled = (content.answerToMsgId <= 0);
        [btn addTarget:self action:@selector(chooseAnswer:) forControlEvents:UIControlEventTouchUpInside];
        [btn roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [self.answerBgView addSubview:btn];
        if (i == content.answers.count -1) {
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(10);
                make.right.offset(-10);
                make.height.mas_equalTo(34);
                make.bottom.offset(-10);
            }];
        } else if (i == 0) {
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(10);
                make.right.offset(-10);
                make.height.mas_equalTo(34);
                make.top.offset(10);
            }];
        } else {
            UIButton *preBtn = [self.answerBgView viewWithTag:10000+i-1];
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(10);
                make.right.offset(-10);
                make.height.mas_equalTo(34);
                make.top.equalTo(preBtn.mas_bottom).offset(12);
            }];
        }
    }
}

#pragma mark - action

- (void)chooseAnswer:(UIButton *)sender {

    
    if ([self.delegate respondsToSelector:@selector(messageCell:didSelectedQuestionAnswerIndex:)]) {
        [self.delegate messageCell:self didSelectedQuestionAnswerIndex:(int32_t)sender.tag - 10000];
    }
}

@end
