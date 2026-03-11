//
//  GCGiftGroupMessageTableViewCell.m
//  GCIM
//
//  Created by xqh on 2022/2/28.
//

#import "QX9_GCGiftGroupMessageTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDataBase.h>
#import <GCPublic/GCGiftModel.h>
#import <GCPublic/MWDataSync+Extension.h>

@interface QX9_GCGiftGroupMessageTableViewCell_MY7 ()

///盲盒标识
@property (nonatomic, strong) UIButton *blindBtn;
///礼物名
@property (nonatomic, strong) UILabel *giftNameLab;
///礼物数
@property (nonatomic, strong) UILabel *giftCountLab;
///金币数 (盲盒菜显示)
@property (nonatomic, strong) UIButton *coinBtn;
///继续送礼/回赠礼物/我也要送
@property (nonatomic, strong) UIButton *sendGiftBtn;

/** 礼物图片 */
@property (nonatomic, strong) UIButton *giftBtn;
///接受礼物人的头像名称
@property (nonatomic, strong) GCGiftGroupMessageTitleView *titleView;

@end

@implementation QX9_GCGiftGroupMessageTableViewCell_MY7


#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
            
    }
    return self;
}

- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    
    GCGiftMessageContent *content = data.content;
    GCGiftModel *giftModel = [GCGiftModel yy_modelWithJSON:content.gift];
    GCGiftModel *realGift =  giftModel.type == GCGiftTypeBindBox ? giftModel.realGift : giftModel;

    //标题
    NSString *avatar = [content.receiver.avatar gc_imageUrlWithQuality:20];
    [self.titleView attachWithAvatar:avatar nickname:content.receiver.disPlayName isSender:data.isSender];
    [self addUserChangeObserverWithUser:content.receiver];
    
    //礼物图标
    [self.giftBtn sd_setImageWithURL:[NSURL URLWithString:realGift.staticSrc] forState:UIControlStateNormal];
    
    //礼物名
    self.giftNameLab.text = realGift.name;
    self.giftCountLab.text = [NSString stringWithFormat:@"x%d",content.num];
    
    //盲盒标识
    if (giftModel.type == GCGiftTypeBindBox) {
        self.coinBtn.hidden = self.blindBtn.hidden = NO;
        [self.coinBtn setTitle:@(realGift.coin/100).stringValue forState:UIControlStateNormal];
        if (data.isSender) {
            [self.blindBtn roundCornerRadius:@[@4,@0,@4,@0]];
        } else {
            [self.blindBtn roundCornerRadius:@[@0,@4,@0,@4]];
        }
        
        [self.blindBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            if (data.isSender) {
                make.left.offset(0);
            } else {
                make.right.offset(0);
            }
            make.top.offset(0);
            make.width.mas_equalTo(56);
            make.height.mas_equalTo(18);
        }];
        
        [self.giftNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.titleView.mas_left).offset(0);
            make.top.equalTo(self.titleView.mas_bottom);
            make.height.mas_equalTo(22);
        }];

        [self.giftCountLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.giftNameLab.mas_right).offset(4);
            make.centerY.equalTo(self.giftNameLab.mas_centerY);
            make.height.mas_equalTo(22);
        }];

        [self.coinBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.giftNameLab.mas_centerY);
            make.right.equalTo(self.titleView.mas_right).offset(-3);
            make.left.equalTo(self.giftCountLab.mas_right);
        }];

        
    } else {
        if (_blindBtn) {
            _blindBtn.hidden = YES;
        }
        if (_coinBtn) {
            _coinBtn.hidden = YES;
        }
        
        if (data.isSender) {
            [self.giftCountLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.right.equalTo(self.titleView.mas_right).offset(0);
                make.centerY.equalTo(self.giftNameLab.mas_centerY);
                make.height.mas_equalTo(22);
            }];

            [self.giftNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.right.equalTo(self.giftCountLab.mas_left).offset(-4);
                make.top.equalTo(self.titleView.mas_bottom);
                make.height.mas_equalTo(22);
            }];
        } else {
            [self.giftNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.titleView.mas_left).offset(0);
                make.top.equalTo(self.titleView.mas_bottom);
                make.height.mas_equalTo(22);
            }];

            [self.giftCountLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.giftNameLab.mas_right).offset(4);
                make.centerY.equalTo(self.giftNameLab.mas_centerY);
                make.height.mas_equalTo(22);
            }];
        }
    }

    if (data.isSender) {
        
        [self.titleView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-14);
            make.top.offset(10);
            make.left.offset(80);
            make.height.mas_equalTo(22);
        }];
        
        [self.giftBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(60);
            make.top.offset(15);
            make.bottom.offset(-15);
            make.left.offset(16);
            make.right.offset(-152);
        }];
        
        [self.sendGiftBtn setBackgroundColor:[UIColor.whiteColor colorWithAlphaComponent:0.2]];
        [self.sendGiftBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [self.sendGiftBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(60);
            make.height.mas_equalTo(22);
            make.right.offset(-14);
            make.bottom.offset(-10);
        }];
        
        self.giftNameLab.textColor = UIColor.whiteColor;
        self.giftCountLab.textColor = UIColor.whiteColor;
        [self.coinBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];

    } else {
        
        [self.titleView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(14);
            make.top.offset(10);
            make.right.offset(-70);
            make.height.mas_equalTo(22);
        }];

        [self.giftBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(60);
            make.top.offset(15);
            make.bottom.offset(-15);
            make.right.offset(-16);
            make.left.offset(152);

        }];
        
        [self.sendGiftBtn setBackgroundColor:[GCColor_Red colorWithAlphaComponent:0.1]];
        [self.sendGiftBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
        [self.sendGiftBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(60);
            make.height.mas_equalTo(22);
            make.left.offset(14);
            make.bottom.offset(-10);
        }];
        
        self.giftNameLab.textColor = GCColor_Text3;
        self.giftCountLab.textColor = GCColor_Text3;
        [self.coinBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
    }
    
    //赠送按钮
    NSString *sendBtnTitle = @"我也要送";
    if (data.fromId == MWCache.user.userId) {
        sendBtnTitle = @"继续送礼";
    } else {
        sendBtnTitle = content.userId == MWCache.user.userId ? @"回赠礼物" : @"我也要送";
    }
    [self.sendGiftBtn setTitle:sendBtnTitle forState:UIControlStateNormal];


}


#pragma mark - MWDataSync监听
///监听user变化
- (void)addUserChangeObserverWithUser:(GCUserModel *)user {
    WeakSelf(self);
    [MWDataSync addObserver:self object:user syncBlock:^(GCUserModel * object, NSArray<NSString *> *properties, MWDataSyncOption option) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (user.userId == object.userId) {
                NSString *avatar = [object.avatar gc_imageUrlWithQuality:20];
                [weakself.titleView attachWithAvatar:avatar nickname:object.disPlayName isSender:weakself.data.isSender];
            }
        });
    }];
}


#pragma mark - lazy

- (GCGiftGroupMessageTitleView *)titleView {
    if (!_titleView) {
        _titleView = [GCGiftGroupMessageTitleView new];
        [self.boxView addSubview:_titleView];
    }
    return _titleView;
}

- (UIButton *)giftBtn {
    if (!_giftBtn) {
        _giftBtn = [UIButton new];
        [_giftBtn addTarget:self action:@selector(clickGift) forControlEvents:UIControlEventTouchUpInside];
        [self.boxView addSubview:_giftBtn];
    }
    return _giftBtn;
}

- (UIButton *)sendGiftBtn {
    if (!_sendGiftBtn) {
        _sendGiftBtn = [UIButton new];
        _sendGiftBtn.titleLabel.font = GCFont_Regular(12);
        _sendGiftBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 6, 0, 6);
        [_sendGiftBtn roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [_sendGiftBtn addTarget:self action:@selector(clickGift2:) forControlEvents:UIControlEventTouchUpInside];
        [self.boxView addSubview:_sendGiftBtn];
    }
    return _sendGiftBtn;
}

- (UIButton *)coinBtn {
    if (!_coinBtn) {
        _coinBtn = [UIButton new];
//        [_coinBtn setImageEdgeInsets:UIEdgeInsetsMake(0, 0, 0, 0)];
//        [_coinBtn setTitleEdgeInsets:UIEdgeInsetsMake(0, 4, 0, 0)];
        [_coinBtn setImage:[GCIMModuleService imageNamed:@"im_chat_gift_gold"] forState:UIControlStateNormal];
        _coinBtn.titleLabel.font = GCFont_GilroyBold(12);
        [_coinBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        _coinBtn.userInteractionEnabled = NO;
        _coinBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
        [_coinBtn setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        [self.boxView addSubview:_coinBtn];
    }
    return _coinBtn;
}

- (UILabel *)giftCountLab {
    if (!_giftCountLab) {
        _giftCountLab = [UILabel new];
        _giftCountLab.font = GCFont_GilroyBold(12);
        _giftCountLab.textColor = UIColor.whiteColor;
        [self.boxView addSubview:_giftCountLab];

    }
    return _giftCountLab;
}


- (UILabel *)giftNameLab {
    if (!_giftNameLab) {
        _giftNameLab = [UILabel new];
        _giftNameLab.font = GCFont_Regular(12);
        _giftNameLab.textColor = UIColor.whiteColor;
        [_giftNameLab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        [self.boxView addSubview:_giftNameLab];
    }
    return _giftNameLab;
}

- (UIButton *)blindBtn {
    if (!_blindBtn) {
        _blindBtn = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 56, 18)];
        _blindBtn.contentEdgeInsets = UIEdgeInsetsMake(2, 8, 2, 8);
        [_blindBtn setTitle:@"盲盒礼物" forState:UIControlStateNormal];
        [_blindBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _blindBtn.titleLabel.font = GCFont_Regular(10);
        _blindBtn.backgroundColor = GCColor_Yellow;
        _blindBtn.userInteractionEnabled = NO;
        [self.boxView addSubview:_blindBtn];
    }
    return _blindBtn;
}



- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}


#pragma mark - action

- (void)clickGift {
    if ([self.delegate respondsToSelector:@selector(didSelectedGiftOnMessageCell:isShowGiftView:)]) {
        [self.delegate didSelectedGiftOnMessageCell:self isShowGiftView:NO];
    }

}
- (void)clickGift2:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(didSelectedGiftOnMessageCell:isShowGiftView:)]) {
        [self.delegate didSelectedGiftOnMessageCell:self isShowGiftView:YES];
    }
    
    NSString *sendBtnTitle = @"我也要送礼物";
    if (self.data.fromId == MWCache.user.userId) {
        sendBtnTitle = @"继续赠送礼物";
    } else {
        GCGiftMessageContent *content = self.data.content;
        sendBtnTitle = content.userId == MWCache.user.userId ? @"回赠礼物" : @"我也要送礼物";
    }

}



@end


@implementation GCGiftGroupMessageTitleView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
    UILabel *lab = [UILabel new];
    lab.tag = 10000;
    lab.text = @"送给";
    lab.font = GCFont_Regular(16);
    lab.textColor = GCColor_Text3;
    [self addSubview:lab];
    
    UILabel *nickNameLab = [UILabel new];
    nickNameLab.tag = 10001;
    nickNameLab.font = GCFont_Regular(16);
    nickNameLab.textColor = GCColor_Text3;
    [self addSubview:nickNameLab];

    UIImageView *imgV = [UIImageView new];
    imgV.tag = 10002;
    [imgV roundCornerRadius:9 borderWidth:0 borderColor:nil];
    [self addSubview:imgV];
    
    [lab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [lab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    
    [lab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.offset(0);
        make.right.equalTo(imgV.mas_left).offset(-4);
    }];
    
    [nickNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.offset(0);
        make.left.equalTo(imgV.mas_right).offset(4);
        make.right.offset(0);
    }];
    
    [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.height.width.mas_equalTo(18);
        make.right.equalTo(nickNameLab.mas_left).offset(-4);
    }];
    
}

- (void)attachWithAvatar:(NSString *)avatar nickname:(NSString *)nickname isSender:(BOOL)isSender {
    UILabel *lab = [self viewWithTag:10000];
    lab.textColor = isSender ? UIColor.whiteColor : GCColor_Text3;
    
    UILabel *nicknameLab = [self viewWithTag:10001];
    nicknameLab.text = nickname;
    nicknameLab.textColor = isSender ? UIColor.whiteColor : GCColor_Text3;

    UIImageView *imgV = [self viewWithTag:10002];
    [imgV sd_setImageWithURL:[NSURL URLWithString:avatar]];
    
}

@end
