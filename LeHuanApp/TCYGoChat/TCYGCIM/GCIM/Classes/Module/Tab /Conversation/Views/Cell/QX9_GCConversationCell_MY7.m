//
//  GCConversationCell.m
//  GCIM
//
//  Created by 轻风 on 2022/1/17.
//
// 消息-消息列表cell

#import "QX9_GCConversationCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/MWDataSync+Extension.h>
#import <GCPublic/GCDataSource.h>

#import <YYCategories/NSString+YYAdd.h>

@interface QX9_GCConversationCell_MY7 ()

@property (nonatomic, strong) UIImageView *avatarImg;///<头像
@property (nonatomic, strong) UIButton *ntypeBtn;///<新人标识
@property (nonatomic, strong) UIButton *badgeBtn;///<角标
@property (nonatomic, strong) UILabel *nameLab;///<昵称
@property (nonatomic, strong) UIButton *highQualityTagBtn;///<高匹配标签
@property (nonatomic, strong) UILabel *messageLab;///<消息
@property (nonatomic, strong) UILabel *timeLab;///<时间
@property (nonatomic, strong) UIButton *signBtn;///<好友/官方标识
//@property (nonatomic, strong) UIImageView *nobilityImgV;///<贵族标识 、群聊财富标识
@property (nonatomic, strong) GCConversationCellRightView *rightView;

/** 头像高斯模糊 */
@property (nonatomic, strong) UIVisualEffectView   *effectView;

// 离线、在线标识
@property (nonatomic, strong) UIImageView *onlineImg;
@property (nonatomic, strong) UILabel *videoLabel;

// vip标识
@property (nonatomic, strong) UIImageView *vipImgView;

@end

@implementation QX9_GCConversationCell_MY7


#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.backgroundColor = UIColor.clearColor;
        self.contentView.backgroundColor = UIColor.clearColor;
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        UILongPressGestureRecognizer *longGes = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longGes:)];
        [self.contentView addGestureRecognizer:longGes];

        [self.avatarImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(16);
            make.height.width.mas_equalTo(50);
        }];
        
        [self.onlineImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.avatarImg.mas_bottom);
            make.right.equalTo(self.avatarImg.mas_right);
            make.height.width.equalTo(@(12));
        }];
        
        [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.avatarImg.mas_right).offset(12);
            make.top.mas_equalTo(12);
            make.height.mas_equalTo(22);
        }];

        [self.highQualityTagBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nameLab.mas_right).offset(6);
            make.centerY.equalTo(self.nameLab.mas_centerY);
            make.width.mas_equalTo(0);
            make.height.mas_equalTo(16);
        }];
        
        [self.messageLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.avatarImg.mas_right).offset(12);
            make.bottom.equalTo(self.contentView.mas_bottom).offset(-12);
        }];
        
        [self.timeLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.contentView.mas_right).offset(-16);
            make.left.greaterThanOrEqualTo(self.messageLab.mas_right).offset(5);
            make.bottom.equalTo(self.contentView.mas_bottom).offset(-12);
        }];
        [self.timeLab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        [self.timeLab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        
        [self.vipImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.highQualityTagBtn.mas_right).offset(2);
            make.centerY.equalTo(self.nameLab.mas_centerY);
            make.width.mas_equalTo(28);
            make.height.mas_equalTo(14);
        }];
        
        [self.signBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.vipImgView.mas_right).offset(2);
            make.width.mas_equalTo(28);
            make.height.mas_equalTo(14);
            make.centerY.equalTo(self.nameLab.mas_centerY);
        }];
        


        self.rightView = [GCConversationCellRightView new];
        //self.rightView.backgroundColor = UIColor.redColor;
        
        [self.contentView addSubview:self.rightView];
        [self.rightView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.contentView.mas_right).offset(-16);
            make.left.greaterThanOrEqualTo(self.signBtn.mas_right).offset(2);
            make.centerY.equalTo(self.nameLab.mas_centerY);
            make.height.mas_equalTo(22);
        }];
        
        [self.contentView addSubview:self.videoLabel];
        [self.videoLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            //make.left.equalTo(self.signBtn.mas_right).offset(2);
           // make.right.equalTo(self.rightView.mas_left).offset(-5);
            make.right.equalTo(self.contentView.mas_right).offset(-60);
            make.width.mas_equalTo(35);
            make.height.mas_equalTo(14);
            make.centerY.equalTo(self.nameLab.mas_centerY);
        }];
    }
    return self;
}

#pragma mark - Getter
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
        _avatarImg.backgroundColor = [[UIColor lightGrayColor] colorWithAlphaComponent:.5];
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


- (UILabel *)timeLab {
    if (!_timeLab) {
        _timeLab = [UILabel new];
        _timeLab.textColor = GCColor_Text4;
        _timeLab.font = GCFont_Regular(11);
        _timeLab.textAlignment = NSTextAlignmentRight;
        [self.contentView addSubview:_timeLab];
    }
    return _timeLab;
}

- (UIButton *)ntypeBtn {
    if (!_ntypeBtn) {
        _ntypeBtn = [UIButton new];
        [_ntypeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        _ntypeBtn.titleLabel.font = GCFont_Semibold(9);
        [self.contentView addSubview:_ntypeBtn];
    }
    return _ntypeBtn;
}

- (UIButton *)highQualityTagBtn {
    if (!_highQualityTagBtn) {
        _highQualityTagBtn = [UIButton new];
        [_highQualityTagBtn setTitle:@"高匹配" forState:UIControlStateNormal];
        [_highQualityTagBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _highQualityTagBtn.titleLabel.font = GCFont_GilroyMedium(8);
        [_highQualityTagBtn setBackgroundImage:[QX9_GCConversationCell_MY7 highQualityTagBackgroundImage] forState:UIControlStateNormal];
        _highQualityTagBtn.hidden = YES;
        [self.contentView addSubview:_highQualityTagBtn];
    }
    return _highQualityTagBtn;
}

- (UIButton *)badgeBtn {
    if (!_badgeBtn) {
        _badgeBtn = [UIButton new];
        _badgeBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 5, 0, 5);
        [_badgeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        _badgeBtn.backgroundColor = GCColor_Red;
        _badgeBtn.titleLabel.font = GCFont_GilroyMedium(9);
        _badgeBtn.hidden = YES;
        _badgeBtn.layer.cornerRadius = 8;
        _badgeBtn.layer.borderColor = UIColor.whiteColor.CGColor;
        _badgeBtn.layer.borderWidth = 2;
        _badgeBtn.layer.masksToBounds = true;
        [self.contentView addSubview:_badgeBtn];
    }
    return _badgeBtn;
}

- (UIButton *)signBtn {
    if (!_signBtn) {
        _signBtn = [UIButton new];
        _signBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 6, 0, 6);
        [_signBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        _signBtn.titleLabel.font = GCFont_GilroyBold(8);
        _signBtn.hidden = YES;
        _signBtn.layer.cornerRadius = 7;
        _signBtn.layer.masksToBounds = true;
        [self.contentView addSubview:_signBtn];
    }
    return _signBtn;
}

//- (UIImageView *)nobilityImgV {
//    if (!_nobilityImgV) {
//        _nobilityImgV = [UIImageView new];
//        [self.contentView addSubview:_nobilityImgV];
//    }
//    return _nobilityImgV;
//}

/// 头像高斯模糊
- (UIVisualEffectView *)effectView {
    if (!_effectView) {
        _effectView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect mwui_effectWithBlurRadius:4]];
        [self.avatarImg addSubview:_effectView];
        [_effectView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _effectView;
}

///新人标识背景图片
+(UIImage *)newSignImage {
    static UIImage *_newSignImg;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray *colors = @[GCColorFromStringA(@"#F53A67", 1.0),GCColorFromStringA(@"#FF82A0", 0.9)];
        _newSignImg = [UIImage mwui_imageWithGradientColors:colors type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(25, 12) cornerRadiusArray:@[@0,@0,@6,@6]];
    });

    return _newSignImg;
}

///高匹配标签背景图片
+(UIImage *)highQualityTagBackgroundImage {
    static UIImage *_highQualityImg;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray *colors = @[GCColorFromStringA(@"#E9608C", 1.0),
                            GCColorFromStringA(@"#EE969F", 1.0)];
        _highQualityImg = [UIImage mwui_imageWithGradientColors:colors
                                                           type:MWUIImageGradientTypeHorizontal
                                                      locations:nil
                                                           size:CGSizeMake(36, 16)
                                              cornerRadiusArray:@[@8,@8,@8,@8]];
    });
    return _highQualityImg;
}

///我的家族标识背景图片
+(UIImage *)myFamilySignImage {
    static UIImage *_newSignImg;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray *colors = @[GCColorFromStringA(@"#7B3AF6", 1.0),GCColorFromStringA(@"#C882FF", 0.9)];
        _newSignImg = [UIImage mwui_imageWithGradientColors:colors type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(40, 12) cornerRadiusArray:@[@6,@0,@8,@0]];
    });

    return _newSignImg;
}

- (UIImageView *)onlineImg
{
    if(!_onlineImg){
        _onlineImg = [UIImageView new];
        [self.contentView addSubview:_onlineImg];
        _onlineImg.clipsToBounds = YES;
        _onlineImg.layer.cornerRadius = 6;
        _onlineImg.layer.borderColor = UIColor.whiteColor.CGColor;
        _onlineImg.layer.borderWidth = 2;
        _onlineImg.backgroundColor = [UIColor colorWithHexString:@"00c6ab"];
    }
    return _onlineImg;
}

- (UILabel *)videoLabel
{
    if(!_videoLabel){
        _videoLabel = UILabel.new;
        _videoLabel.backgroundColor = GCColor_Main;
        _videoLabel.text = @"视频秀";
        _videoLabel.textColor = UIColor.whiteColor;
        _videoLabel.font = GCFont_Regular(10);
        _videoLabel.textAlignment = NSTextAlignmentCenter;
        _videoLabel.clipsToBounds = YES;
        _videoLabel.layer.cornerRadius = 3.0f;
    }
    return _videoLabel;
}

- (UIImageView *)vipImgView
{
    if(!_vipImgView){
        _vipImgView = UIImageView.new;
        _vipImgView.image = [GCMineModuleService imageNamed:@"vip_label_title"];
        [self.contentView addSubview:_vipImgView];
    }
    return _vipImgView;
}

#pragma mark - 绑定数据
- (void)attachData:(GCConversation *)conversation {
    _conversation = conversation;
    
    // 置顶背景
    self.contentView.backgroundColor = conversation.isTop ? GCColorFromString(@"#F7F7F8") : [UIColor clearColor];
    // 未读数
    [self updateBadge];
    // 新人标签
    [self updateNewSign];
    // 贵族、群聊财富
    [self updateNobility];
    // 官方、好友标签
    [self updateSign];
    // rightView
    [self updateRightView];
    // 消息
    [self updateMsg];
    // 时间
    [self updateTime];
    // KVO
    [self addKVO];
    // 用户信息
    [self updateUser];
    
    //更新在线状态
    [self updateOnlineView];
    
    
    [self updateVideoLabel];
    // 高匹配标签
    [self updateHighQualityTag];
   // self.videoLabel.hidden = ![self.conversation.user hasVideoShow];
    
}


#pragma mark - KVO
/// 添加KVO监听
- (void)addKVO {
    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    // 监听未读数
    [self.KVOController observe:self.conversation keyPath:MWProperty(self.conversation, unreadMessagesCount) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateBadge];
        });
    }];
    // 监听时间
    [self.KVOController observe:self.conversation keyPath:MWProperty(self.conversation, timestamp) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateTime];
        });
    }];
    // 监听消息
    [self.KVOController observe:self.conversation keyPath:MWProperty(self.conversation, latestMessage) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateMsg];
            [weakSelf updateTime];
            // 谁看过我，更新头像
            //if (weakSelf.conversation.conversationId == GCConversationId_Visitor) {
               // [weakSelf updateUserAvatar];
            //}
        });
    }];
    // 谁看过我
    if (self.conversation.conversationId == GCConversationId_Visitor) return;
    if (self.conversation.type == GCConversationTypeGroupChat) {
        // 群聊，监听家族
        [self.KVOController observe:self.conversation.family keyPath:MWProperty(self.conversation.family, name) options:(NSKeyValueObservingOptionNew) block:^(id observer, GCFamilyModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
            MWSafePerformOnMainThead(^{
                [weakSelf updateRightView];
               
            });
        }];
    } else {
        // 单聊，监听用户信息
        [self.KVOController observe:self.conversation keyPath:MWProperty(self.conversation, user) options:(NSKeyValueObservingOptionNew) block:^(id observer, GCConversation *object, NSDictionary<NSString *,id> * _Nonnull change) {
            MWSafePerformOnMainThead(^{
                [weakSelf attachData:weakSelf.conversation];
            });
        }];
    }
}

/// 添加消息的KVO监听
- (void)addMsgKVO {
    if (self.conversation.conversationId == GCConversationId_Visitor) return;
    if (!self.conversation.latestMessage) return;
    [self.KVOController unobserve:self.conversation.latestMessage];
    if (self.conversation.latestMessage.isRead) return;
    __weak typeof(self) weakSelf = self;
    [self.KVOController observe:self.conversation.latestMessage keyPath:MWProperty(self.conversation.latestMessage, isRead) options:(NSKeyValueObservingOptionNew) block:^(id observer, GCMessage *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateMsg];
        });
    }];
}

/// 添加用户信息的KVO监听
- (void)addUserKVO {
    if (self.conversation.conversationId == GCConversationId_Visitor) return;
    if (!self.conversation.user) return;
    [self.KVOController unobserve:self.conversation.user];
    __weak typeof(self) weakSelf = self;
    [self.KVOController observe:self.conversation.user keyPath:MWProperty(self.conversation.user, avatar) options:(NSKeyValueObservingOptionNew) block:^(id observer, GCUserModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateUserAvatar];
        });
    }];
    [self.KVOController observe:self.conversation.user keyPath:MWProperty(self.conversation.user, highQuality) options:(NSKeyValueObservingOptionNew) block:^(id observer, GCUserModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateHighQualityTag];
        });
    }];
    [self.KVOController observe:self.conversation.user keyPath:MWProperty(self.conversation.user, nickname) options:(NSKeyValueObservingOptionNew) block:^(id observer, GCUserModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateUserNickname];
        });
    }];
    [self.KVOController observe:self.conversation.user keyPath:MWProperty(self.conversation.user, noble) options:(NSKeyValueObservingOptionNew) block:^(id observer, GCUserModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateNobility];
        });
    }];
    [self.KVOController observe:self.conversation.user keyPath:MWProperty(self.conversation.user, intiLevel) options:(NSKeyValueObservingOptionNew) block:^(id observer, GCUserModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateRightView];
            
        });
    }];
}


#pragma mark - UI更新

- (void)updateOnlineView
{
    if(self.conversation.conversationId >0 ){
        self.onlineImg.hidden = NO;
        
        BOOL online = NO;
        if(self.conversation.onlineItem){
            online = [self.conversation.onlineItem isOnline];
        }
        if(online){
            self.onlineImg.backgroundColor = [UIColor colorWithHexString:@"00c6ab"];
        }else{
            self.onlineImg.backgroundColor = [UIColor colorWithHexString:@"8e8988"];
        }
        self.onlineImg.hidden = !online;
        
    }else{
        self.onlineImg.hidden = YES;
    }
}

/// 更新时间
- (void)updateTime {
    self.timeLab.text = self.conversation.timestamp > 0 ? [NSDate stringFromTimeInterval:self.conversation.timestamp dateFormat:GCDateFormatConversation] : @"";
}

/// 更新用户信息
- (void)updateUser {
    if (self.conversation.type != GCConversationTypeChat) return;
    [self updateUserAvatar];
    [self updateUserNickname];
    [self addUserKVO];
}

/// 更新用户头像
- (void)updateUserAvatar {
    // 谁看过我
    /*
    if (self.conversation.conversationId == GCConversationId_Visitor) {
        GCSystemMessageContent *content = self.conversation.latestMessage.content;
        NSString *avatar = content.payload[@"avatar"];
        [self.avatarImg sd_setImageWithURL:MWURL([avatar gc_imageUrlWithQuality:20]) placeholderImage:PlaceholderImage_Default];
        self.effectView.hidden = NO;
        return;
    }*/
    
    _effectView.hidden = YES;
    [self.avatarImg sd_setImageWithURL:MWURL([self.conversation.user.avatar gc_imageUrlWithQuality:20]) placeholderImage:PlaceholderImage_Default];
}

/// 更新用户昵称
- (void)updateUserNickname {
    // 谁看过我
    /*
    if (self.conversation.conversationId == GCConversationId_Visitor) {
        self.nameLab.text = @"谁看过我";
        self.nameLab.textColor = GCColor_Text1;
        return;
    }*/
    
    self.nameLab.text = self.conversation.user.disPlayName;
    self.nameLab.textColor = self.conversation.user.getRedNameRights ? GCColor_Red : GCColor_Text1;
    
    self.vipImgView.hidden = !self.conversation.user.getRedNameRights;
    
    [self updateSignBtnLayout];
}

/// 更新高匹配标签
- (void)updateHighQualityTag {
    if (!self.conversation.user) {
        self.highQualityTagBtn.hidden = YES;
        [self.highQualityTagBtn mas_updateConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(0);
        }];
        return;
    }
    
    BOOL isHighQuality = self.conversation.user.highQuality;
    self.highQualityTagBtn.hidden = !isHighQuality;
    [self.highQualityTagBtn mas_updateConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(isHighQuality ? 36 : 0);
    }];
}


/// 更新RightView
- (void)updateRightView {
    // 谁看过我
    /*
    if (self.conversation.conversationId == GCConversationId_Visitor) {
        _rightView.hidden = YES;
        return;
    }*/
    
    self.rightView.hidden = NO;
    // 群聊
    if (self.conversation.type == GCConversationTypeGroupChat) {
        [self.rightView viewWithType:GCConversationCellRightViewTypeGroup describe:[NSString stringWithFormat:@"%lld", self.conversation.family.memberNum] mute:self.conversation.family.notDisturb];
        return;
    }
    // 单聊
    GCConversationCellRightViewType rightViewType = GCConversationCellRightViewTypeLocation;
    
    GCUserModel *user = self.conversation.user;
    
    if (user.intiLevel.exp >0) {
        rightViewType = GCConversationCellRightViewTypeIntimacy;
        [self.rightView viewWithType:GCConversationCellRightViewTypeIntimacy describe:[NSString stringWithFormat:@"Lv.%.f", floorf(user.intiLevel.level)] mute:NO];
    }  else {
        rightViewType = GCConversationCellRightViewTypeLocation;
        [self.rightView viewWithType:rightViewType describe:user.loc.city mute:NO];
    }
    
    
    /*
    if (user.intiLevel.exp >= MWCache.globalConfig.showIntimacy) {
        rightViewType = GCConversationCellRightViewTypeHeart;
        [self.rightView viewWithType:rightViewType describe:nil mute:NO];
    } else if (user.intiLevel.exp >= MWCache.globalConfig.showIntimacyN) {
        rightViewType = GCConversationCellRightViewTypeIntimacy;
        [self.rightView viewWithType:GCConversationCellRightViewTypeIntimacy describe:[NSString stringWithFormat:@"%.f", floorf(user.intiLevel.exp/100.0)] mute:NO];
    } else {
        rightViewType = GCConversationCellRightViewTypeLocation;
        [self.rightView viewWithType:rightViewType describe:user.loc.city mute:NO];
    }*/
    
    /*
    if(rightViewType == GCConversationCellRightViewTypeLocation && user.loc.city.length<=0){
        
        [self.videoLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            //make.left.equalTo(self.signBtn.mas_right).offset(2);
            make.right.equalTo(self.timeLab.mas_right);
            make.width.mas_equalTo(35);
            make.height.mas_equalTo(14);
            make.centerY.equalTo(self.nameLab.mas_centerY);
        }];
        
    }else{
        
        [self.videoLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            //make.left.equalTo(self.signBtn.mas_right).offset(2);
            make.right.equalTo(self.rightView.mas_left).offset(-5);
            make.width.mas_equalTo(35);
            make.height.mas_equalTo(14);
            make.centerY.equalTo(self.nameLab.mas_centerY);
        }];
        
    }*/
    
}

/// 更新消息
- (void)updateMsg {
    self.messageLab.attributedText = self.conversation.displayAttributeText;
    [self addMsgKVO];
}

/// 更新角标
- (void)updateBadge {
    GCConversation *conversation = self.conversation;
    int64_t badge = conversation.unreadMessagesCount;
    // 没有未读
    if (badge <= 0) {
        _badgeBtn.hidden = YES;
        return;
    }
    // 有未读
    if (badge > 0) {
        // 家族免打扰
        if (conversation.type == GCConversationTypeGroupChat && conversation.family.notDisturb) {
            [self.badgeBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerY.equalTo(self.avatarImg.mas_top).offset(2);
                make.centerX.equalTo(self.avatarImg.mas_right).offset(-2);
                make.height.mas_equalTo(8);
                make.width.mas_equalTo(8);
            }];
            self.badgeBtn.hidden = NO;
            _badgeBtn.layer.borderWidth = 0;
            _badgeBtn.layer.cornerRadius = 4;
            [self.badgeBtn setTitle:@"" forState:UIControlStateNormal];
            return;
        }
        // 非免打扰
        [self.badgeBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.avatarImg.mas_top);
            make.centerX.equalTo(self.avatarImg.mas_right);
            make.height.mas_equalTo(16);
            make.width.mas_greaterThanOrEqualTo(16);
        }];
        _badgeBtn.layer.borderWidth = 2;
        _badgeBtn.layer.cornerRadius = 8;
        self.badgeBtn.hidden = NO;
        NSString *badgeStr = badge > 99 ? @"99+" : @(badge).stringValue;
        [self.badgeBtn setTitle:badgeStr forState:UIControlStateNormal];
        return;
    }
}

/// 更新标签（官方、好友）
- (void)updateSign {
    // 非单聊 || 谁看过我，隐藏
    if (self.conversation.type != GCConversationTypeChat ||
        self.conversation.conversationId == GCConversationId_Visitor) {
        _signBtn.hidden = YES;
        [_signBtn mas_updateConstraints:^(MASConstraintMaker *make) {
            make.width.offset(0);
        }];
        return;
    }
    if (self.conversation.isOfficial) {
        // 官方
        self.signBtn.hidden = NO;
        [[self.signBtn makeBackgroundColor:UIColorHex(#DBDBDD)] makeTitle:@"官方"];
        
    } else if (self.conversation.user.isFriend){
        // 好友
        self.signBtn.hidden = NO;
        [[self.signBtn makeBackgroundColor:GCColor_Text4] makeTitle:@"好友"];
    } else {
        _signBtn.hidden = YES;
    }
    
    /*
    [_signBtn mas_updateConstraints:^(MASConstraintMaker *make) {
        make.width.offset(_signBtn.hidden ? 0 : 28);
    }];*/
}


- (void)updateSignBtnLayout
{
    if (self.conversation.type != GCConversationTypeChat ||
        self.conversation.conversationId == GCConversationId_Visitor) {
        return;
    }
    CGFloat signWidth = _signBtn.hidden ? 0 : 28;
    if(self.vipImgView.hidden){
        [self.signBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nameLab.mas_right).offset(2);
            make.width.mas_equalTo(signWidth);
            make.height.mas_equalTo(14);
            make.centerY.equalTo(self.nameLab.mas_centerY);
        }];
    }else{
        [self.signBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.vipImgView.mas_right).offset(2);
            make.width.mas_equalTo(signWidth);
            make.height.mas_equalTo(14);
            make.centerY.equalTo(self.nameLab.mas_centerY);
        }];
    }
}

/// 更新新人、我的家族标签
- (void)updateNewSign {
    
    // 家族标签
    if (self.conversation.type != GCConversationTypeChat) {
        [self.ntypeBtn setTitle:@"我的家族" forState:UIControlStateNormal];
        [self.ntypeBtn setBackgroundImage:[QX9_GCConversationCell_MY7 myFamilySignImage] forState:UIControlStateNormal];
        [self.ntypeBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.bottom.equalTo(self.avatarImg);
            make.width.mas_equalTo(40);
            make.height.mas_equalTo(12);
        }];
        return;
    }
    
    // 新人标签 女用户隐藏男性新人标签
    if ([MWCache.user isMale] && self.conversation.conversationId > 0 && self.conversation.user.isNew) {
        [self.ntypeBtn setTitle:@"新人" forState:UIControlStateNormal];
        [self.ntypeBtn setBackgroundImage:[QX9_GCConversationCell_MY7 newSignImage] forState:UIControlStateNormal];
        [self.ntypeBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.avatarImg);
            make.top.mas_equalTo(5);
            make.width.mas_equalTo(25);
            make.height.mas_equalTo(12);
        }];
        return;
    }
    
    // 不展示标签
    [_ntypeBtn setTitle:@"" forState:UIControlStateNormal];
    [_ntypeBtn setBackgroundImage:nil forState:UIControlStateNormal];
    [_ntypeBtn mas_updateConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(0);
    }];
}



///显示贵族、群聊财富标识
- (void)updateNobility {
    // 谁看过我
    if (self.conversation.conversationId == GCConversationId_Visitor) {
       // [_nobilityImgV setImage:nil];
//        [_nobilityImgV mas_updateConstraints:^(MASConstraintMaker *make) {
//            make.width.mas_equalTo(0);
//        }];
        return;
    }
    // 展示群聊财富
    if (self.conversation.type == GCConversationTypeGroupChat) {
        int64_t level = self.conversation.family.level.level;
        if (level > 0) {
           // self.nobilityImgV.image = [GCIMModuleService imageNamed:[NSString stringWithFormat:@"level%lld",level]];
//            [self.nobilityImgV mas_updateConstraints:^(MASConstraintMaker *make) {
//                make.width.mas_equalTo(14);
//            }];
        } else {
//            [_nobilityImgV setImage:nil];
//            [_nobilityImgV mas_updateConstraints:^(MASConstraintMaker *make) {
//                make.width.mas_equalTo(0);
//            }];
        }
        return;
    }
    // 展示贵族
    NSString *icon = self.conversation.user.noble.icon;
    if (icon.length) {
        //[self.nobilityImgV sd_setImageWithURL:[NSURL URLWithString:icon]];
//        [self.nobilityImgV mas_updateConstraints:^(MASConstraintMaker *make) {
//            make.width.mas_equalTo(14);
//        }];
    } else {
//        [_nobilityImgV setImage:nil];
//        [_nobilityImgV mas_updateConstraints:^(MASConstraintMaker *make) {
//            make.width.mas_equalTo(0);
//        }];
    }
}

/// 更新谁看过我
- (void)updateVisitor {
//    showBadge = YES;
//    self.effectView.hidden = NO;
//    _nameLab.text = @"谁看过我";
//    GCSystemMessageContent *content = conversation.latestMessage.content;
//    NSString *avatar = content.payload[@"avatar"];
//    NSString *age = content.payload[@"age"];
//    [_headImgV sd_setImageWithURL:MWURL(avatar) placeholderImage:PlaceholderImage_UserAvatar];
//    _detailLab.text = [NSString stringWithFormat:@"最近一人，%@|%@", content.payload[@"city"], age];
}


- (void)updateVideoLabel
{
    if(self.conversation.user.videoLink && self.conversation.user.videoPhoto){
        self.videoLabel.hidden = NO;
    }else{
        self.videoLabel.hidden = YES;
    }
    
    
}

#pragma mark - 事件
/// 长按
- (void)longGes:(UILongPressGestureRecognizer *)ges {
    if (ges.state == UIGestureRecognizerStateBegan) {
        WeakSelf(self);
        
        NSString *topStatusStr = self.conversation.isTop ? @"取消置顶" : @"置顶";
        NSArray *title = @[topStatusStr,@"删除本条消息"];
        if (self.conversation.type == GCConversationTypeGroupChat) {
            title = @[topStatusStr];
        }
        [MWAlerter alertSheetTitle:@"更多" items:title itemAction:^(MWAlerter *alerter, NSInteger index) {
            switch (index) {
                case 0:
                    [weakself stickConversationAction];
                    break;
                case 1:
                    [weakself deleteConversationAction];
                    break;
                default:
                    break;
            }
        }];
    }
}

///置顶
- (void)stickConversationAction {
    if ([self.delegate respondsToSelector:@selector(pressCell:stickConversation:)]) {
        [self.delegate pressCell:self stickConversation:self.conversation];
    }
}

///删除本条消息
- (void)deleteConversationAction {
    if ([self.delegate respondsToSelector:@selector(pressCell:deleteConversation:)]) {
        [self.delegate pressCell:self deleteConversation:self.conversation];
    }
}

@end


#pragma mark - 🌺🌺GCConversationCellRightView 位置/亲密度/爱心
@interface GCConversationCellRightView ()

@property (nonatomic, strong) UILabel *descLab;//亲密度、位置
@property (nonatomic, strong) UIImageView *imgV;//爱心

@property (nonatomic, strong) UILabel *groupDescLab;//群聊人数
@property (nonatomic, strong) UIImageView *pepleImgV;//群人数图标
@property (nonatomic, strong) UIImageView *muteImgV;//静音图标

@property (nonatomic, assign) GCConversationCellRightViewType type;
@end

@implementation GCConversationCellRightView

- (void)viewWithType:(GCConversationCellRightViewType)type describe:(NSString *)desc mute:(BOOL)isMute {
    
//    if (_type != type) {
        [self configLayoutWithType:type describe:desc mute:isMute];
//    }
    _type = type;
    if (type == GCConversationCellRightViewTypeLocation || type == GCConversationCellRightViewTypeIntimacy) {
        self.descLab.text = desc;
        if (type == GCConversationCellRightViewTypeLocation) {
            self.descLab.textColor = GCColor_Text4;
        } else {
            self.descLab.textColor = GCColor_Red;
        }
    } else if (type == GCConversationCellRightViewTypeGroup) {
        self.groupDescLab.text = desc;
    }
}

- (void)configLayoutWithType:(GCConversationCellRightViewType)type describe:(NSString *)desc mute:(BOOL)isMute {
    [self removeSubviews];
    if (type == GCConversationCellRightViewTypeLocation) {
        [self.descLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self);
            make.centerY.equalTo(self);
            make.left.equalTo(self);
            make.width.mas_equalTo(([desc widthForFont:GCFont_Regular(11)] + 3));
            make.bottom.equalTo(self.mas_bottom);
        }];
    }else if(type == GCConversationCellRightViewTypeIntimacy){
        
        
        [self.descLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self);
            make.centerY.equalTo(self);
            //make.left.equalTo(self);
            make.width.mas_equalTo(([desc widthForFont:GCFont_Regular(11)] + 3));
            make.bottom.equalTo(self.mas_bottom);
        }];
        
        [self.imgV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.descLab.mas_left).offset(-2);
            make.left.equalTo(self);
            make.centerY.equalTo(self);
            make.width.mas_equalTo(16);
            make.height.mas_equalTo(16);
        }];
    }
    
    else if (type == GCConversationCellRightViewTypeHeart) {

        [self.imgV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self);
            make.left.equalTo(self);
            make.centerY.equalTo(self);
            make.width.mas_equalTo(16);
            make.height.mas_equalTo(16);
        }];
    } else if (type == GCConversationCellRightViewTypeGroup) {

        [self.groupDescLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self);
            make.centerY.equalTo(self);
            make.width.mas_equalTo(([desc widthForFont:GCFont_Regular(11)] + 3));
            make.bottom.equalTo(self.mas_bottom);
        }];
        [self.pepleImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.groupDescLab.mas_left).offset(-2);
            make.centerY.equalTo(self);
            make.width.mas_equalTo(12);
            make.height.mas_equalTo(12);
        }];

        [self.muteImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.pepleImgV.mas_left).offset(-6);
            make.left.equalTo(self);
            make.centerY.equalTo(self);
            make.width.mas_equalTo(isMute ? 12 : 0);
            make.height.mas_equalTo(12);
        }];
    }
}

- (void)removeSubviews {
    if (_descLab) {
        [_descLab removeFromSuperview];
        _descLab = nil;
    }
    if (_imgV) {
        [_imgV removeFromSuperview];
        _imgV = nil;
    }
    if (_muteImgV) {
        [_muteImgV removeFromSuperview];
        _muteImgV = nil;
    }
    if (_pepleImgV) {
        [_pepleImgV removeFromSuperview];
        _pepleImgV = nil;
    }
    if (_groupDescLab) {
        [_groupDescLab removeFromSuperview];
        _groupDescLab = nil;
    }
}

- (UILabel *)descLab {
    if (!_descLab) {
        _descLab = [UILabel new];
        _descLab.font = GCFont_Regular(11);
        [self addSubview:_descLab];
    }
    return _descLab;
}
- (UILabel *)groupDescLab {
    if (!_groupDescLab) {
        _groupDescLab = [UILabel new];
        _groupDescLab.textColor = GCColor_Text4;
        _groupDescLab.font = GCFont_Regular(11);
        [self addSubview:_groupDescLab];
    }
    return _groupDescLab;
}


- (UIImageView *)imgV {
    if (!_imgV) {
        _imgV = [UIImageView new];
        [_imgV setImage:[GCIMModuleService imageNamed:@"im_icon_redheart_16"]];
        [self addSubview:_imgV];
    }
    return _imgV;
}

- (UIImageView *)pepleImgV {
    if (!_pepleImgV) {
        _pepleImgV = [UIImageView new];
        [_pepleImgV setImage:[GCIMModuleService imageNamed:@"im_icon_group"]];
        [self addSubview:_pepleImgV];
    }
    return _pepleImgV;
}

- (UIImageView *)muteImgV {
    if (!_muteImgV) {
        _muteImgV = [UIImageView new];
        [_muteImgV setImage:[GCIMModuleService imageNamed:@"im_icon_mute"]];
        [self addSubview:_muteImgV];
    }
    return _muteImgV;
}

@end
