//
//  GCChatSearchMoreMsgCell.m
//  GCIM
//
//  Created by xqh on 2022/2/16.
//

#import "QX9_GCChatSearchMoreMsgCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMessage.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCChatSearchMoreMsgCell_MY7 ()

@property (nonatomic, strong) UIImageView *avatarImg;
@property (nonatomic, strong) UILabel *nameLab;
@property (nonatomic, strong) UILabel *messageLab;
@property (nonatomic, strong) UILabel *timeLab;

@end

@implementation QX9_GCChatSearchMoreMsgCell_MY7


#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.contentView.backgroundColor = UIColor.whiteColor;
        [self setUI];
    }
    return self;
}

- (void)setUI {
    [self.avatarImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.mas_equalTo(0);
        make.left.mas_equalTo(16);
        make.height.width.mas_equalTo(36);
    }];
    
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatarImg.mas_right).offset(12);
        make.height.mas_equalTo(22);
//        make.right.equalTo(self.contentView.mas_right).offset(-10);
        make.centerY.equalTo(self.avatarImg.mas_centerY).offset(-11);
    }];
    
    [self.messageLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatarImg.mas_right).offset(12);
        make.top.equalTo(self.nameLab.mas_bottom).offset(4);
        make.right.equalTo(self.contentView.mas_right).offset(-10);
    }];
    
    [self.timeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.equalTo(self.nameLab.mas_centerY);
        make.left.equalTo(self.nameLab.mas_right);
    }];
    
}


- (void)updateWithMessageModel:(GCMessage *)msg {
    [self.avatarImg sd_setImageWithURL:[NSURL URLWithString:[self.user.avatar gc_imageUrlWithQuality:20]]];
    self.nameLab.text = self.user.disPlayName;
    self.nameLab.textColor = self.user.getRedNameRights ? GCColor_Red : GCColor_Text4;
    self.messageLab.attributedText = [self setupHighLightLabelShow:msg.displayContent label:self.messageLab];
    self.timeLab.text = msg.timestamp > 0 ? [NSDate stringFromTimeInterval:msg.timestamp dateFormat:GCDateFormatConversation] : @"";

}

- (NSMutableAttributedString *)setupHighLightLabelShow:(NSString *)content label:(UILabel *)label {
    
    float maxWidth = Screen_W - 88;
    
    float width = [content sizeThatFits:CGSizeMake(MAXFLOAT, MAXFLOAT) font:label.font lineBreakMode:label.lineBreakMode].width;
    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:content];
    
    NSString *finalStr = content;
    NSRange highRange = [finalStr rangeOfString:self.keyword];
    
    if (ceilf(width) > maxWidth) {
        NSString *subStr = [content substringToIndex:highRange.location+highRange.length];
         width = [subStr sizeThatFits:CGSizeMake(MAXFLOAT, MAXFLOAT) font:label.font lineBreakMode:label.lineBreakMode].width;
        if (ceilf(width) > maxWidth) {//关键词位置大于显示宽度
            NSString *subStr = [content substringFromIndex:highRange.location];
            width = [subStr sizeThatFits:CGSizeMake(MAXFLOAT, MAXFLOAT) font:label.font lineBreakMode:label.lineBreakMode].width;
            if (ceilf(width) > maxWidth) {//关键词位置大于显示宽度,且后面还有一个显示宽度,
                finalStr = [NSString stringWithFormat:@"...%@",subStr];
            } else {
                finalStr = [NSString stringWithFormat:@"...%@",[content substringFromIndex:highRange.location - 3]];
            }
        }
    }
    attr = [[NSMutableAttributedString alloc] initWithString:finalStr];
    highRange = [finalStr rangeOfString:self.keyword];
    [attr addAttribute:NSForegroundColorAttributeName value:GCColor_Red range:highRange];
    return attr;
}



#pragma mark - lazy

- (UILabel *)nameLab {
    if (!_nameLab) {
        _nameLab = [UILabel new];
        _nameLab.textColor = GCColor_Text4;
        _nameLab.font = GCFont_Regular(12);
        [self.contentView addSubview:_nameLab];
    }
    return _nameLab;
}

- (UIImageView *)avatarImg {
    if (!_avatarImg) {
        _avatarImg = [UIImageView new];
        _avatarImg.contentMode = UIViewContentModeScaleAspectFill;
        _avatarImg.layer.masksToBounds = YES;
        _avatarImg.clipsToBounds = YES;
        _avatarImg.layer.cornerRadius = 8;
        _avatarImg.backgroundColor = [UIColor lightGrayColor];
        [self.contentView addSubview:_avatarImg];
    }
    return _avatarImg;
}

- (UILabel *)messageLab {
    if (!_messageLab) {
        _messageLab = [UILabel new];
        _messageLab.textColor = GCColor_Text1;
        _messageLab.font = GCFont_Regular(12);
        [self.contentView addSubview:_messageLab];
    }
    return _messageLab;
}

- (UILabel *)timeLab {
    if (!_timeLab) {
        _timeLab = [UILabel new];
        _timeLab.textColor = GCColor_Text4;
        _timeLab.font = GCFont_Regular(12);
        _timeLab.textAlignment = NSTextAlignmentRight;
        [self.contentView addSubview:_timeLab];
    }
    return _timeLab;
}


@end
