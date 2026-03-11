//
//  GCReplyMessageTableViewCell.m
//  GCIM
//
//  Created by xqh on 2022/2/8.
//

#import "QX9_GCReplyMessageTableViewCell_MY7.h"
#import <GCPublic/GCDataBase.h>

@interface QX9_GCReplyMessageTableViewCell_MY7 ()

///被回复背景
@property (nonatomic, strong) UIView  *byReplyBgView;
///被回复内容
@property (nonatomic, strong) UILabel *byReplyLab;
///回复内容
@property (nonatomic, strong) UILabel *textLab;

///置顶消息标识
@property (nonatomic, strong) UIImageView *topSign;

@end

@implementation QX9_GCReplyMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.topSign = [UIImageView new];//问答消息标识
        self.topSign.image = [GCIMModuleService imageNamed:@"im_chat_message_topSign_l"];
        self.topSign.hidden = YES;
        [self.boxView addSubview:self.topSign];

        
        self.byReplyBgView = UIView.new;
        [self.byReplyBgView roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [self.boxView addSubview:self.byReplyBgView];
        
        self.byReplyLab = UILabel.new;
        self.byReplyLab.font = GCFont_Regular(12);
        self.byReplyLab.numberOfLines = 2;
        [self.byReplyBgView addSubview:self.byReplyLab];
        
        self.textLab = UILabel.new;
        self.textLab.font = GCFont_Regular(14);
        self.textLab.numberOfLines = 0;
        [self.boxView addSubview:self.textLab];
        
        [self.byReplyBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(10);
            make.right.offset(-10);
            make.top.offset(10);
        }];
        
        [self.byReplyLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.byReplyBgView).insets(UIEdgeInsetsMake(6, 8, 6, 8));
        }];
        
        [self.textLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.byReplyBgView.mas_bottom).offset(12);
            make.left.offset(16);
            make.right.offset(-16);
            make.bottom.offset(-12);
        }];
        
    }
    return self;
}

- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    
    GCReplyMessageContent *content = data.content;
    if (content.replyType == GCMessageType_Text ||
        content.replyType == GCMessageType_At) {
        GCTextMessageContent *textContent = [GCTextMessageContent yy_modelWithJSON:content.sendContent];
        GCUserModel *sender = [GCDatabase getUserWithId:content.senderId];
        NSString *byReplyString = [NSString stringWithFormat:@"%@:%@", sender? sender.disPlayName : @"",textContent.text];
        self.byReplyLab.text = byReplyString;
    }
    if (content.sendType == GCMessageType_Text ||
        content.sendType == GCMessageType_At) {
        GCTextMessageContent *textContent = [GCTextMessageContent yy_modelWithJSON:content.replyContent];
        self.textLab.text = textContent.text;
//        self.textLab.text = body.replyContent;
    }
    
    self.topSign.hidden = !content.top;

    if (data.isSender) {
        self.byReplyBgView.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:.2];
        self.byReplyLab.textColor = [[UIColor whiteColor] colorWithAlphaComponent:.8];
        self.textLab.textColor = [UIColor whiteColor];
        
        self.topSign.image = [GCIMModuleService imageNamed:@"im_chat_message_topSign_l"];
        [self.topSign mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.top.offset(0);
            make.width.height.mas_equalTo(20);
        }];

    } else {
        self.byReplyBgView.backgroundColor = GCColor_Background;
        self.byReplyLab.textColor = [GCColor_Text3 colorWithAlphaComponent:.7];
        self.textLab.textColor = GCColor_Text1;
        
        self.topSign.image = [GCIMModuleService imageNamed:@"im_chat_message_topSign_r"];
        [self.topSign mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.top.offset(0);
            make.width.height.mas_equalTo(20);
        }];

    }
    
}



@end
