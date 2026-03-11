//
//  GCUserInfoPopView.m
//  AFBrowser
//
//  Created by xqh on 2022/4/13.
//

#import "GCUserInfoPopView.h"
#import "QX9_GCUserInfoPopLevelView_MY7.h"
#import "QX9_GCUserInfoPopViewModel_MY7.h"
#import <QX9_GCUserInfoPopViewBottom_MY7.h>

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCSignView_MY7.h>
#import <GCPublic/GCUserAvatarView.h>
#import <GCPublic/MWDataSync+Extension.h>


@interface GCUserInfoPopView ()<QX9_GCUserInfoPopViewBottomDelegate_MY7>

@property (nonatomic, strong) UIView *containView;

@property (nonatomic, strong) UIScrollView *scrollView;

@property (nonatomic, strong) GCUserAvatarView *avatarView;

@property (nonatomic, strong) UILabel *nameLab;
@property (nonatomic, strong) QX9_GCSignView_MY7 *sexAgeView;

///粉丝数
@property (nonatomic, strong) UILabel *fansLab;
///关注数
@property (nonatomic, strong) UILabel *attentionLab;

@property (nonatomic, strong) QX9_GCUserInfoPopLevelView_MY7 *levelView;

@property (nonatomic, strong) QX9_GCUserInfoPopViewBottom_MY7 *bottomView;

///家族背景视图
@property (nonatomic, strong) UIView *familyBgView;
@property (nonatomic, strong) UIImageView *familyAvatarImgV;
@property (nonatomic, strong) UILabel *familyNameLab;
@property (nonatomic, strong) UIImageView *familyLevImgV;///<家族等级
@property (nonatomic, strong) UILabel *familyTipLab;
@property (nonatomic, strong) UIImageView *infoCoverImageV;
@property (nonatomic, strong) UILabel *infoTipLab;
@property (nonatomic, strong) UIView *infoBgView;
@property (nonatomic, strong) UIButton *auctionHistoryBtn; //拍拍成绩
@property (nonatomic, strong) UIButton *adminBtn;          //管理员设置

@property (nonatomic, strong) QX9_GCUserInfoPopViewModel_MY7 *viewModel;
@end


@implementation GCUserInfoPopView

- (UIButton *)adminBtn {
    if (!_adminBtn) {
        _adminBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_adminBtn setTitle:@"设为管理员" forState:UIControlStateNormal];
        [_adminBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _adminBtn.titleLabel.font = GCFont_Regular(11);
        _adminBtn.backgroundColor = GCColor_Text7;
        _adminBtn.layer.cornerRadius = 6.0f;
        _adminBtn.hidden = YES;
        [_adminBtn addTarget:self action:@selector(adminSettingAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _adminBtn;
}

- (UIButton *)auctionHistoryBtn {
    if (!_auctionHistoryBtn) {
        _auctionHistoryBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_auctionHistoryBtn setTitle:@"拍拍成绩" forState:UIControlStateNormal];
        [_auctionHistoryBtn setTitleColor:GCColorFromString(@"#7B3AF6") forState:UIControlStateNormal];
        _auctionHistoryBtn.titleLabel.font = GCFont_Regular(11);
        _auctionHistoryBtn.backgroundColor = GCColorFromStringA(@"#7B3AF6", 0.1);
        _auctionHistoryBtn.layer.cornerRadius = 6.0f;
        _auctionHistoryBtn.hidden = YES;
        [_auctionHistoryBtn setImage:[GCRoomModuleService imageNamed:@"room_icon_right_indicator"] forState:UIControlStateNormal];
        [_auctionHistoryBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleRight imageTitleSpace:1];
        [_auctionHistoryBtn addTarget:self action:@selector(auctionHistoryAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _auctionHistoryBtn;
}

- (QX9_GCSignView_MY7 *)sexAgeView {
    if (!_sexAgeView) {
        _sexAgeView = [[QX9_GCSignView_MY7 alloc] init];
        [self.scrollView addSubview:_sexAgeView];
    }
    return _sexAgeView;
}

- (QX9_GCUserInfoPopViewBottom_MY7 *)bottomView {
    if (!_bottomView) {
        _bottomView = [QX9_GCUserInfoPopViewBottom_MY7 new];
        _bottomView.delegate = self;
        _bottomView.backgroundColor = UIColor.whiteColor;
        [self addSubview:_bottomView];
    }
    return _bottomView;
}

- (UIScrollView *)scrollView {
    if (!_scrollView) {
        _scrollView = [[UIScrollView alloc] init];
        _scrollView.showsVerticalScrollIndicator = NO;
        _scrollView.showsHorizontalScrollIndicator = NO;
        [self.containView addSubview:_scrollView];
    }
    return _scrollView;
}

- (UIImageView *)infoCoverImageV {
    if (!_infoCoverImageV) {
        _infoCoverImageV = [UIImageView new];
        UIImage *imageBg = [UIImage mwui_imageWithGradientColors:@[GCColorFromStringA(@"#FFFFFF", 0.0),GCColorFromStringA(@"#FFFFFF", 1.0)] type:MWUIImageGradientTypeVertical locations:nil size:CGSizeMake(Screen_W, 22) cornerRadiusArray:nil];
        _infoCoverImageV.image = imageBg;
        _infoCoverImageV.hidden = YES;
        [self.containView addSubview:_infoCoverImageV];
        [_infoCoverImageV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.offset(0);
            make.height.mas_equalTo(22);
            make.bottom.equalTo(self.scrollView.mas_bottom);
        }];
    }
    return _infoCoverImageV;
}

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.viewModel = QX9_GCUserInfoPopViewModel_MY7.new;
        [self configSubViews];
    }
    return self;
}

- (void)configSubViews {
    
    self.containView = [[UIView alloc] initWithFrame:CGRectMake(0, 36, self.bounds.size.width, self.bounds.size.height - 36 + SafeArea_H)];
    self.containView.backgroundColor = [UIColor whiteColor];
    [self.containView roundCornerRadius:@[@20,@0,@0,@20]];
    [self addSubview:self.containView];
    [self.containView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(36);
        make.left.right.bottom.offset(0);
    }];
    
    //名片框
    
    //头像
    self.avatarView = [GCUserAvatarView new];
    [self.avatarView roundCornerRadius:25 borderWidth:2 borderColor:UIColor.whiteColor];
    self.avatarView.userInteractionEnabled = YES;
    [self addSubview:self.avatarView];
    UITapGestureRecognizer *avatarViewTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(goUserDetail)];
    [self.avatarView addGestureRecognizer:avatarViewTap];
    
    [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(18);
        make.top.equalTo(self.containView.mas_top).offset(-28);
        make.width.height.mas_equalTo(50);
    }];
    
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(26);
        make.left.right.offset(0);
        make.bottom.equalTo(self.bottomView.mas_top).offset(-8);
    }];
    
    UIImageView *infoCoverImageV = [UIImageView new];
    UIImage *imageBg = [UIImage mwui_imageWithGradientColors:@[GCColorFromStringA(@"#FFFFFF", 0.0),GCColorFromStringA(@"#FFFFFF", 1.0)] type:MWUIImageGradientTypeVertical locations:nil size:CGSizeMake(Screen_W, 22) cornerRadiusArray:nil];
    infoCoverImageV.image = imageBg;
    [self.scrollView addSubview:infoCoverImageV];
    [infoCoverImageV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.offset(0);
        make.height.mas_equalTo(22);
    }];

    [self.scrollView addSubview:self.adminBtn];
    [self.scrollView addSubview:self.auctionHistoryBtn];
    [self.adminBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(67, 22));
        make.right.mas_equalTo(-16);
        make.top.mas_equalTo(0);
    }];
    [self.auctionHistoryBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(67, 22));
        make.right.mas_equalTo(-87);
        make.top.mas_equalTo(0);
    }];
    //昵称 、年龄性别
    self.nameLab = [UILabel new];
    self.nameLab.textColor = GCColor_Text1;
    self.nameLab.font = GCFont_Semibold(16);
    self.nameLab.userInteractionEnabled = YES;
    [self.scrollView addSubview:self.nameLab];
    UITapGestureRecognizer *nameLabTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(goUserDetail)];
    [self.nameLab addGestureRecognizer:nameLabTap];

    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.offset(0);
        make.height.mas_equalTo(22);
    }];
    
    [self.sexAgeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab.mas_right).offset(4);
        make.centerY.equalTo(self.nameLab.mas_centerY);
    }];
    
    //关注、 粉丝
    
    self.attentionLab = [UILabel new];
    [self.scrollView addSubview:self.attentionLab];
    
    self.fansLab = [UILabel new];
    [self.scrollView addSubview:self.fansLab];

    [self.attentionLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.equalTo(self.nameLab.mas_bottom).offset(2);
    }];
    [self.fansLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.attentionLab.mas_right).offset(12);
        make.top.equalTo(self.nameLab.mas_bottom).offset(2);
    }];

    
    //等级
    self.levelView = [[QX9_GCUserInfoPopLevelView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W-32, 44)];
    [self.scrollView addSubview:self.levelView];
    [self.levelView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.height.mas_equalTo(56);
        make.top.equalTo(self.nameLab.mas_bottom).offset(28);
    }];
    
    
    //家族
    self.familyBgView = [UIView new];
    self.familyBgView.clipsToBounds = YES;
    [self.scrollView addSubview:self.familyBgView];
    [self.familyBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.levelView.mas_bottom).offset(0);
        make.left.right.offset(0);
        make.height.mas_equalTo(52+12);//没有家族时为0
    }];
    
    UITapGestureRecognizer *tapFamily = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(clickFamily:)];
    [self.familyBgView addGestureRecognizer:tapFamily];
    
    
    self.familyTipLab = [UILabel new];
    self.familyTipLab.textColor = GCColor_Text4;
    self.familyTipLab.font = GCFont_Regular(11);
    [self.familyBgView addSubview:self.familyTipLab];
    [self.familyTipLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.offset(0);
        make.height.mas_equalTo(22);
    }];
    
    self.familyAvatarImgV = [UIImageView new];
    [self.familyAvatarImgV roundCornerRadius:14 borderWidth:0 borderColor:nil];
    [self.familyBgView addSubview:self.familyAvatarImgV];
    [self.familyAvatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.equalTo(self.familyTipLab.mas_bottom);
        make.width.height.mas_equalTo(28);
    }];
    
    self.familyNameLab = [UILabel new];
    self.familyNameLab.textColor = GCColor_Text1;
    self.familyNameLab.font = GCFont_Regular(12);
    [self.familyBgView addSubview:self.familyNameLab];
    [self.familyNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.familyAvatarImgV.mas_right).offset(4);
        make.centerY.equalTo(self.familyAvatarImgV.mas_centerY);
    }];
    
    self.familyLevImgV = [UIImageView new];
    [self.familyBgView addSubview:self.familyLevImgV];
    [self.familyLevImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.familyNameLab.mas_right).offset(4);
        make.centerY.equalTo(self.familyAvatarImgV.mas_centerY);
        make.width.height.mas_equalTo(28);
    }];
    
    UIImageView *familyArrow = [UIImageView new];
    familyArrow.image = [GCModuleService imageNamed:@"icon_arrow_list_12"];
    [self.familyBgView addSubview:familyArrow];
    [familyArrow mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.equalTo(self.familyLevImgV.mas_centerY);
        make.width.height.mas_equalTo(12);
    }];
    
    
    self.infoTipLab = [UILabel new];
    self.infoTipLab.textColor = GCColor_Text4;
    self.infoTipLab.font = GCFont_Regular(11);
    [self.scrollView addSubview:self.infoTipLab];
    [self.infoTipLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.equalTo(self.familyBgView.mas_bottom);
        make.height.mas_equalTo(22);
    }];

    self.infoBgView = [UIView new];
    [self.scrollView addSubview:self.infoBgView];
    [self.infoBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.top.equalTo(self.infoTipLab.mas_bottom).offset(2);
        make.bottom.offset(0);
    }];

    
    [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.infoBgView.mas_bottom).offset(8);
        make.left.right.offset(0);
        make.bottom.offset(-8 -SafeArea_H);
    }];
    
}


- (void)attachViewModel:(QX9_GCUserInfoPopViewModel_MY7 *)viewModel functionTypeArray:(NSArray *)array {
    self.viewModel = viewModel;
    if (viewModel.adminBtnStyle == GCRoomUserInfoAdminBtnStyleNone) {
        self.adminBtn.hidden = YES;
    } else {
        self.adminBtn.hidden = NO;
        NSString *title = viewModel.adminBtnStyle == GCRoomUserInfoAdminBtnStyleAdd ? @"设为管理员" : @"取消管理员";
        [self.adminBtn setTitle:title forState:UIControlStateNormal];
    }
    if (viewModel.showAuctionHistoryBtn) {
        self.auctionHistoryBtn.hidden = NO;
        if (self.adminBtn.hidden == YES) {
            [self.auctionHistoryBtn mas_updateConstraints:^(MASConstraintMaker *make) {
                make.right.mas_equalTo(-16);
            }];
        }
    } else {
        self.auctionHistoryBtn.hidden = YES;
    }
    [self attachData:viewModel.user functionTypeArray:array];
}

- (void)attachData:(GCUserModel *)user functionTypeArray:(NSArray *)array {
    self.viewModel.user = user;
    
    [self addObserver];
    
    self.avatarView.avatar = [user.avatar gc_imageUrlWithQuality:40];
    self.nameLab.text = user.disPlayName;
    self.nameLab.textColor = user.getRedNameRights ? GCColor_Red : GCColor_Text1;
    
    GCSignViewType ageType = user.gender == GCGenderTypeMale ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale;
    NSString *age = [NSDate getAgeWithTimeStap:user.birthDay];
    [self.sexAgeView setDataWithType:ageType level:age iconUrl:@""];

    self.infoTipLab.text = user.gender == GCGenderTypeMale ? @"他的资料" : @"她的资料";

    if (user.family.familyId > 0) {
        [self.familyBgView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(52+12);//没有家族时为0
        }];
        
        self.familyTipLab.text = user.gender == GCGenderTypeMale ? @"他的家族" : @"她的家族";
        self.familyNameLab.text = user.family.name;
        [self.familyAvatarImgV sd_setImageWithURL:[NSURL URLWithString:user.family.avatar]];
        self.familyLevImgV.image = [GCIMModuleService imageNamed:[NSString stringWithFormat:@"level%d",user.family.level.level]];

    } else {
        [self.familyBgView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(0);//没有家族时为0
        }];
    }
    
    if (user.privacy.hideWealth && user.noble.nobleId <= 0 && user.userId != MWCache.user.userId) {
        [self.levelView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(0);//
        }];
    } else {
        [self.levelView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(56);//
        }];
    }
    [self.levelView attachData:user];

    if (self.infoBgView.subviews.count) {
        [self.infoBgView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    }
    
    NSArray *infos = [QX9_GCUserInfoPopViewModel_MY7 getBaseInfoArrWithUserInfo:user];
    __block float maxX = 16;
    __block int line = 0;
    [infos enumerateObjectsUsingBlock:^(NSString  *obj, NSUInteger idx, BOOL * _Nonnull stop) {
        CGFloat content_W = self.bounds.size.width-32;
        UIButton *btn = [UIButton new];
        btn.contentEdgeInsets = UIEdgeInsetsMake(5, 6, 5, 6);
        btn.backgroundColor = GCColorFromString(@"#F7F7F8");
        [btn roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [btn setTitle:obj forState:UIControlStateNormal];
        [btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        btn.titleLabel.font = GCFont_Regular(11);
        CGSize size = [btn sizeThatFits:CGSizeMake(content_W, 22.0)];
        CGFloat btnw = ceilf(size.width);
        
        if ((maxX + btnw + 6) > content_W) {
            line += 1;
            maxX = 16;
        }
        [self.infoBgView insertSubview:btn atIndex:0];
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(maxX);
            make.height.mas_equalTo(22);
            make.top.equalTo(self.infoTipLab.mas_bottom).offset(28*line);
            if (idx == infos.count - 1) {
                make.bottom.equalTo(self.infoBgView.mas_bottom);
            }
        }];
        maxX += (btnw + 6);
    }];

    if (line > 1) {
        self.infoCoverImageV.hidden = NO;
        [self.infoCoverImageV.superview bringSubviewToFront:self.infoCoverImageV];
    }
    [self.bottomView loadFuncTypeArrayData:array gender:user.gender];
}


- (void)addObserver {
    
    WeakSelf(self);
    [self.KVOController unobserve:self.viewModel];
    [MWDataSync removeObserver:self object:self.viewModel.user];

    
    [self.KVOController observe:self.viewModel keyPath:GCKeyPath(self.viewModel, fans) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakself setLabTitle:@" 粉丝" value:weakself.viewModel.fans lab:weakself.fansLab];
    }];
    [self.KVOController observe:self.viewModel keyPath:GCKeyPath(self.viewModel, follow) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakself setLabTitle:@" 关注" value:weakself.viewModel.follow lab:weakself.attentionLab];
    }];
    [self.KVOController observe:self.viewModel keyPath:GCKeyPath(self.viewModel, showAuctionHistoryBtn) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        if (weakself.viewModel.showAuctionHistoryBtn) {
            weakself.auctionHistoryBtn.hidden = NO;
            if (weakself.adminBtn.hidden == YES) {
                [weakself.auctionHistoryBtn mas_updateConstraints:^(MASConstraintMaker *make) {
                    make.right.mas_equalTo(-16);
                }];
            }
        } else {
            weakself.auctionHistoryBtn.hidden = YES;
        }
    }];
    [self.KVOController observe:self.viewModel keyPath:GCKeyPath(self.viewModel, adminBtnStyle) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        if (weakself.viewModel.adminBtnStyle == GCRoomUserInfoAdminBtnStyleNone) {
            weakself.adminBtn.hidden = YES;
        } else {
            weakself.adminBtn.hidden = NO;
            NSString *title = weakself.viewModel.adminBtnStyle == GCRoomUserInfoAdminBtnStyleAdd ? @"设为管理员" : @"取消管理员";
            [weakself.adminBtn setTitle:title forState:UIControlStateNormal];
        }
    }];
    [MWDataSync addObserver:self.viewModel object:self.viewModel.user syncBlock:^(GCUserModel * object, NSArray<NSString *> *properties, MWDataSyncOption option) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSMutableArray *arrayNew = weakself.bottomView.funcTypeArray.mutableCopy;
            if (object.liked && [weakself.bottomView.funcTypeArray containsObject:@(GCUserInfoFuncType_Accost)]) {
                NSInteger idx = [arrayNew indexOfObject:@(GCUserInfoFuncType_Accost)];
                [arrayNew replaceObjectAtIndex:idx withObject:@(GCUserInfoFuncType_Chat)];
            }
            if (object.isAttention && [weakself.bottomView.funcTypeArray containsObject:@(GCUserInfoFuncType_Attention)]) {
                [arrayNew removeObject:@(GCUserInfoFuncType_Attention)];
            }
            if (object.userId != MWCache.user.userId && !object.isAttention && ![weakself.bottomView.funcTypeArray containsObject:@(GCUserInfoFuncType_Attention)]) {
                [arrayNew addObject:@(GCUserInfoFuncType_Attention)];
            }
            
            [weakself.bottomView loadFuncTypeArrayData:arrayNew.copy gender:object.gender];
        });
    }];

    
}


/// 设置按钮的多属性文本
/// @param title 标题
/// @param value 值
/// @param lab 按钮
- (void)setLabTitle:(NSString *)title value:(int64_t)value lab:(UILabel *)lab {
    NSString * titleStr = title;

    NSString * valueStr =  [NSString getNumWithNum:value];
    NSString * str = [NSString stringWithFormat:@"%@%@",valueStr,titleStr];
    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text3, NSFontAttributeName:GCFont_GilroyBold(11)} range:NSMakeRange(0, valueStr.length)];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text4, NSFontAttributeName:GCFont_Regular(10)} range:NSMakeRange(valueStr.length, str.length - valueStr.length)];
    lab.attributedText = attStr;
}


- (void)clickFamily:(UITapGestureRecognizer *)tap {
    if (tap.state == UIGestureRecognizerStateEnded) {
        if ([self.delegate respondsToSelector:@selector(userInfoPopView:didClickFamily:)]) {
            [self.delegate userInfoPopView:self didClickFamily:self.viewModel.user.family.familyId];
        }
    }
}

- (void)goUserDetail {
    if ([self.delegate respondsToSelector:@selector(userInfoPopView:didClickGoUserDetail:)]) {
        [self.delegate userInfoPopView:self didClickGoUserDetail:self.viewModel.user.userId];
    }
}

+ (int)userBaseInfoLineWithUser:(GCUserModel *)user {
    NSArray *infos = [QX9_GCUserInfoPopViewModel_MY7 getBaseInfoArrWithUserInfo:user];
    __block float maxX = 16;
    __block int line = 0;
    [infos enumerateObjectsUsingBlock:^(NSString  *obj, NSUInteger idx, BOOL * _Nonnull stop) {
        CGFloat content_W = Screen_W-32;
        UIButton *btn = [UIButton new];
        btn.contentEdgeInsets = UIEdgeInsetsMake(5, 6, 5, 6);
        btn.backgroundColor = GCColorFromString(@"#F7F7F8");
        [btn roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [btn setTitle:obj forState:UIControlStateNormal];
        [btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        btn.titleLabel.font = GCFont_Regular(11);
        CGSize size = [btn sizeThatFits:CGSizeMake(content_W, 22.0)];
        CGFloat btnw = ceilf(size.width);
        
        if ((maxX + btnw + 6) > content_W) {
            line += 1;
            maxX = 16;
        }
        if (line > 1) {//不能超过两行
//            *stop = YES;
        } else {
            maxX += (btnw + 6);
        }
    }];
    return line;
}

- (void)adminSettingAction {
    BOOL isRevoke = GCRoomUserInfoAdminBtnStyleCancel == self.viewModel.adminBtnStyle;
    [self.viewModel changeAdminRole:isRevoke];
}

- (void)auctionHistoryAction {
    if (self.delegate && [self.delegate respondsToSelector:@selector(userInfoPopView:didClickAuctionHistory:)]) {
        [self.delegate userInfoPopView:self didClickAuctionHistory:self.viewModel.user.userId];
    }
}

#pragma mark -  GCUserInfoPopViewBottomDelegate

- (void)didClickFunctionType:(GCUserInfoFuncType)funcType {
    
    if ([self.delegate respondsToSelector:@selector(userInfoPopView:didClickFunctionType:)]) {
        [self.delegate userInfoPopView:self didClickFunctionType:funcType];
    }
}


//+ (void)showWithData:(GCUserDetailModel *)userDetail functionTypeArray:(NSArray *)array inView:(UIView *)view {
//
//}

@end
