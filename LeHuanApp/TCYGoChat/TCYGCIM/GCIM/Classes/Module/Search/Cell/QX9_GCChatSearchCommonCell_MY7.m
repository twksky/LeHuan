//
//  GCChatSearchMessageCell.m
//  GCIM
//
//  Created by xqh on 2022/1/25.
//

#import "QX9_GCChatSearchCommonCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMessage.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/MWDataSync+Extension.h>

@interface QX9_GCChatSearchCommonCell_MY7 ()

@property (nonatomic, strong) UIImageView *avatarImg;
@property (nonatomic, strong) UILabel *nameLab;
@property (nonatomic, strong) UILabel *messageLab;

@property (nonatomic, strong) QX9_GCChatSearchModel_MY7 *model;
@end


@implementation QX9_GCChatSearchCommonCell_MY7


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
        make.height.width.mas_equalTo(50);
    }];
    
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatarImg.mas_right).offset(12);
        make.height.mas_equalTo(22);
        make.right.equalTo(self.contentView.mas_right).offset(-10);
        make.centerY.equalTo(self.avatarImg.mas_centerY);
    }];
    
    [self.messageLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatarImg.mas_right).offset(12);
        make.top.equalTo(self.nameLab.mas_bottom).offset(4);
        make.right.equalTo(self.contentView.mas_right).offset(-10);
    }];
    

}

- (void)updateWithModel:(QX9_GCChatSearchModel_MY7 *)model {
    _model = model;

    int lineCount = 1;
    if (model.type == GCChatSearchTypeMesage) {
        if (model.message.badge > 1) {//搜索返回数量
            self.messageLab.text = [NSString stringWithFormat:@"%d条相关记录",model.message.badge];
        } else {
            self.messageLab.attributedText = [self setupHighLightLabelShow:model.message.displayContent label:self.messageLab];
        }
        self.nameLab.text = model.user.disPlayName;
        self.nameLab.textColor = model.user.getRedNameRights ? GCColor_Red : GCColor_Text1;

        lineCount = 2;
    } else if (model.type == GCChatSearchTypeFriend) {
        if (model.user.remarkName.length) {
            lineCount = 2;
            self.nameLab.attributedText = [self setupHighLightLabelShow:model.user.remarkName label:self.nameLab];
            NSMutableAttributedString *attr = [self setupHighLightLabelShow:model.user.nickname label:self.messageLab];
            [attr yy_insertString:@"昵称：" atIndex:0];
            self.messageLab.attributedText =  attr;
        } else {
            lineCount = 1;
            self.nameLab.attributedText = [self setupHighLightLabelShow:model.user.nickname label:self.nameLab];
            self.messageLab.text = @"";
        }
    }
    
    [self.avatarImg sd_setImageWithURL:[NSURL URLWithString:[model.user.avatar gc_imageUrlWithQuality:20]]];

    [self.nameLab mas_updateConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.avatarImg.mas_centerY).offset(lineCount > 1 ? -11 : 0);
    }];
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

- (void)reloadUser:(GCUserModel *)user {
    [self.avatarImg sd_setImageWithURL:[NSURL URLWithString:[user.avatar gc_imageUrlWithQuality:20]]];
    if (self.model.type == GCChatSearchTypeMesage) {
        self.nameLab.text = user.disPlayName;
        self.nameLab.textColor = user.getRedNameRights ? GCColor_Red : GCColor_Text1;
    }
}


///监听user变化
- (void)addUserChangeObserverWithUser:(GCUserModel *)user {
    WeakSelf(self);
    [MWDataSync removeObserver:self object:user];
    [MWDataSync addObserver:self object:user syncBlock:^(GCUserModel * object, NSArray<NSString *> *properties, MWDataSyncOption option) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (weakself.model.user.userId == object.userId) {
                [weakself reloadUser:object];
            }
        });
    }];
}


#pragma mark - lazy

- (UILabel *)nameLab {
    if (!_nameLab) {
        _nameLab = [UILabel new];
        _nameLab.textColor = GCColor_Text1;
        _nameLab.font = GCFont_Regular(14);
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
        _messageLab.textColor = GCColor_Text4;
        _messageLab.font = GCFont_Regular(12);
        [self.contentView addSubview:_messageLab];
    }
    return _messageLab;
}


#pragma mark -

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
