//
//  GCAudioRoomHeaderView.m
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//

#import "QX9_GCAudioRoomHeaderView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "GCRoomTopThreeRankModel.h"
#import "NSString+Extension.h"

@interface QX9_GCAudioRoomHeaderView_MY7 ()

/** 容器 */
@property (nonatomic, strong) UIView            *contentView;

/** 房间名称 */
@property (nonatomic, strong) UILabel           *nameLb;

///房间头像
@property (nonatomic, strong) UIImageView       *avatarImgV;

/** 热度 */
@property (nonatomic, strong) UIButton          *hotBtn;

/** 公告 */
@property (nonatomic, strong) UIButton          *announcementBtn;

/** 收起按钮 */
@property (nonatomic, strong) UIButton          *backBtn;

/** 在线人数按钮 */
@property (nonatomic, strong) UIButton          *onlineBtn;

/** 榜单 */
@property (nonatomic, strong) UIView            *rankView;

/** GCAudioRoomViewModel */
@property (nonatomic, strong) GCAudioRoomViewModel  *data;

@property (nonatomic, assign) GCRoomMode roomModel;
@end


@implementation QX9_GCAudioRoomHeaderView_MY7


- (instancetype)initWithFrame:(CGRect)frame roomModel:(GCRoomMode)model {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = UIColor.clearColor;
        _roomModel = model;
        [self configSubviews];
    }
    return self;
}


- (void)configSubviews {
    
    switch (self.roomModel) {
        case GCRoomModeFamily:
            [self configFamilyRoomSubviews];
            break;
        case GCRoomModeAuction:
        case GCRoomModeMatchMaking:
            [self configPlayRoomSubviews];
            break;
        default:
            break;
    }
}

- (UILabel *)nameLb {
    if (!_nameLb) {
        _nameLb = [[UILabel.new makeTextColor:[UIColor colorWithWhite:1 alpha:0.9]] makeFont:GCFont_Semibold(16)];
    }
    return _nameLb;
}

///热度按钮
- (UIButton *)hotBtn {
    if (!_hotBtn) {
        _hotBtn = [[[[[UIButton.new makeImage:[GCRoomModuleService imageNamed:@"room_header_hot"]] makeTitle:@""] makeTitleFont:GCFont_GilroyMedium(10)] makeTitleColor:[UIColor.whiteColor colorWithAlphaComponent:0.9]] makeBackgroundColor:[UIColor.whiteColor colorWithAlphaComponent:0.1]];
        [_hotBtn setContentEdgeInsets:UIEdgeInsetsMake(1, 3, 1, 3)];
        _hotBtn.layer.cornerRadius = 10;
        _hotBtn.layer.masksToBounds = YES;
        _hotBtn.userInteractionEnabled = NO;
    }
    return _hotBtn;
}

- (UIButton *)backBtn {
    if (!_backBtn) {
        _backBtn = [UIButton.new makeImage:[GCRoomModuleService imageNamed:@"room_back"]];
        [_backBtn addTarget:self action:@selector(backAction) forControlEvents:(UIControlEventTouchUpInside)];
    }
    return _backBtn;
}

- (void)configFamilyRoomSubviews {
    _contentView = [UIView new];
    [self addSubview:_contentView];
    [_contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.offset(0);
        make.height.mas_equalTo(44);
        make.width.mas_equalTo(Screen_W);
    }];

    //名称
    [_contentView addSubview:self.nameLb];
    [self.nameLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(14);
        make.centerY.offset(0);
        make.right.offset(-145);
    }];

    // 热度按钮
    [self addSubview:self.hotBtn];
    [_hotBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.top.equalTo(self.contentView.mas_bottom).offset(0);
        make.width.offset(44);
        make.height.offset(20);
        make.bottom.offset(0);
    }];

    ///公告
    [self addSubview:self.announcementBtn];
    [_announcementBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        // 扩大点击热区
        make.left.equalTo(self.hotBtn.mas_right).offset(0);
        make.top.equalTo(self.contentView.mas_bottom).offset(-10);
        make.width.offset(48);
        make.height.offset(40);
    }];

    [self configRightViews];
}

- (void)configPlayRoomSubviews {
    
    _contentView = [UIView new];
    [self addSubview:_contentView];
    [_contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.offset(0);
        make.height.mas_equalTo(44);
        make.width.mas_equalTo(Screen_W);
        make.bottom.offset(0);
    }];

    [self.contentView addSubview:self.avatarImgV];
    [_avatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.top.offset(6);
        make.bottom.offset(-6);
        make.width.equalTo(_avatarImgV.mas_height);
    }];

    [self.contentView addSubview:self.nameLb];
    self.nameLb.font = GCFont_Semibold(14);
    [self.nameLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatarImgV.mas_right).offset(5);
        make.top.equalTo(self.avatarImgV.mas_top);
    }];

    [self.contentView addSubview:self.hotBtn];
    [[self.hotBtn makeImage:[GCRoomModuleService imageNamed:@"room_header_hot_alpha"]] makeTitleColor:[UIColor.whiteColor colorWithAlphaComponent:0.4]];
    self.hotBtn.layer.cornerRadius = 5;
    self.hotBtn.titleLabel.font = GCFont_GilroyMedium(8);
    [self.hotBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.nameLb.mas_bottom).offset(4);
        make.left.equalTo(self.avatarImgV.mas_right).offset(5);
        make.height.mas_equalTo(10);
    }];

    [self configRightViews];
}

- (void)configRightViews {
    // 返回按钮
    [_contentView addSubview:self.backBtn];
    [_backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        
        make.centerY.right.offset(0);
        make.width.offset(50);
        make.height.offset(44);
    }];

    // 在线人数按钮
    UIView *onlineBackgroundView = UIView.new;
    [onlineBackgroundView roundCornerRadius:13 borderWidth:2 borderColor:[UIColor colorWithWhite:1 alpha:0.1]];
    [_contentView addSubview:onlineBackgroundView];

    _onlineBtn = [[[UIButton.new makeTitle:@"0"] makeTitleColor:[UIColor colorWithWhite:1 alpha:0.4]] makeTitleFont:GCFont_GilroyBold(9)];
    [_onlineBtn addTarget:self action:@selector(onlineAction) forControlEvents:(UIControlEventTouchUpInside)];
    [_contentView addSubview:_onlineBtn];
    
    // 榜单头像
    _rankView = UIView.new;
//        [_rankView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(rankListAction)]];
    [_contentView addSubview:_rankView];
    [self createImageView:3];
    [self createImageView:2];
    [self createImageView:1];
    
    // 布局
    [onlineBackgroundView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.right.offset(-48);
        make.width.height.offset(26);
    }];
    
    [_onlineBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        
        make.centerY.offset(0);
        make.right.offset(-44);
        make.width.offset(34);
        make.height.offset(44);
    }];
    
    [_rankView mas_makeConstraints:^(MASConstraintMaker *make) {
        
        make.right.equalTo(self.onlineBtn.mas_left).offset(10);
        make.top.bottom.offset(0);
        make.width.offset(66);
    }];

}

/// 创建imageView
- (UIImageView *)createImageView:(NSInteger)tag {
    UIImageView *imageView = UIImageView.new;
    imageView.tag = tag;
    imageView.contentMode = UIViewContentModeScaleAspectFill;
    imageView.userInteractionEnabled = YES;
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(rankListAction)];
    [imageView addGestureRecognizer:tapGesture];
    [_rankView addSubview:imageView];
    switch (tag) {
        case 1: {
            [imageView roundCornerRadius:13 borderWidth:1.5 borderColor:GCColor_Yellow];
            [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.centerY.offset(0);
                make.width.height.offset(26);
            }];
        }
            break;
        case 2: {
            [imageView roundCornerRadius:13 borderWidth:1.5 borderColor:GCColor_LightBlue];
            [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.center.offset(0);
                make.width.height.offset(26);
            }];
        }
            break;
        case 3: {
            [imageView roundCornerRadius:13 borderWidth:1.5 borderColor:GCColor_LightBrown];
            [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.right.centerY.offset(0);
                make.width.height.offset(26);
            }];
        }
            break;
        default:
            break;
    }
    return imageView;
}


#pragma mark - lazy

- (UIButton *)announcementBtn {
    if (!_announcementBtn) {
        // 公告按钮
        _announcementBtn = [UIButton.new makeImage:[GCRoomModuleService imageNamed:@"room_announcement"]];
        [_announcementBtn addTarget:self action:@selector(announcementAction) forControlEvents:(UIControlEventTouchUpInside)];
    }
    return _announcementBtn;
}

- (UIImageView *)avatarImgV {
    if (!_avatarImgV) {
        _avatarImgV = [UIImageView new];
        _avatarImgV.image = PlaceholderImage_Default;
        _avatarImgV.contentMode = UIViewContentModeScaleAspectFill;
        [_avatarImgV roundCornerRadius:8 borderWidth:0 borderColor:nil];
    }
    return _avatarImgV;
}


#pragma mark - 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data {
    if (data.room.mode != self.roomModel) {
        _roomModel = data.room.mode;
        [self.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
        [self configSubviews];
    }
    self.data = data;
    self.nameLb.text = data.room.name;
    if (_avatarImgV) {
        [self.avatarImgV sd_setImageWithURL:[NSURL URLWithString:data.owner.user.avatar]];
    }
    NSString *hotStr = [NSString gc_momentCountStrWithCount:data.room.hot/100];
    [_hotBtn setTitle:hotStr.length ? hotStr : @"0" forState:(UIControlStateNormal)];
    [_onlineBtn setTitle:[NSString stringWithFormat:@"%d", data.room.rankInfos.roomUserNum] forState:UIControlStateNormal];
    [self updateRankList];
    [self addKVO];
}


#pragma mark - KVO
/// 监听KVO
- (void)addKVO {
    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    QX9_GCRoomModel_MY7 *room = self.data.room;
    // 监听名称
    [self.KVOController observe:room keyPath:MWProperty(room, name) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateRoomName];
    }];
    // 监听热度
    [self.KVOController observe:room keyPath:MWProperty(room, hot) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateRoomHot];
    }];
    // 监听在线人数
    [self.KVOController observe:room.rankInfos keyPath:MWProperty(room.rankInfos, roomUserNum) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateMemberCount];
    }];
    // 监听送礼榜单
    [self.KVOController observe:room.rankInfos keyPath:MWProperty(room.rankInfos, topThree) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, QX9_GCRoomModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateRankList];
    }];
}

/// 更新房间名称
- (void)updateRoomName {
    self.nameLb.text = self.data.room.name;
}

/// 更新房间热度
- (void)updateRoomHot {
    NSString *hotStr = [NSString gc_momentCountStrWithCount:self.data.room.hot/100];
    [self.hotBtn setTitle:hotStr.length ? hotStr : @"0" forState:(UIControlStateNormal)];
}

/// 更新在线人数
- (void)updateMemberCount {
    [self.onlineBtn setTitle:[NSString stringWithFormat:@"%d", self.data.room.rankInfos.roomUserNum] forState:UIControlStateNormal];
}

/// 更新送礼榜单
- (void)updateRankList {
    int rankCount = (int)self.data.room.rankInfos.topThree.count;
    int offset = 3 - rankCount;
    for (int i = 0; i < 3; i++) {
        UIImageView *imageView = [self.rankView viewWithTag:i+1];
        imageView.hidden = YES;
    }
    [self.data.room.rankInfos.topThree enumerateObjectsUsingBlock:^(GCAudioRoomRankItem * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        UIImageView *imageView = [self.rankView viewWithTag:idx+1+offset];
        [imageView sd_setImageWithURL:[NSURL URLWithString:[obj.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_UserAvatar];
        imageView.hidden = NO;
        if (idx > 2) {
            return;
        }
        imageView.layer.borderColor = ((UIColor *)@[[UIColor colorWithHexString:@"#FFDF6F"], [UIColor colorWithHexString:@"#8297B7"], [UIColor colorWithHexString:@"#8A6A57"]][idx]).CGColor;
    }];
}


#pragma mark - 事件
/// 点击公告
- (void)announcementAction {
    if ([self.delegate respondsToSelector:@selector(announcementActionOnHeaderView:)]) {
        [self.delegate announcementActionOnHeaderView:self];
    }
}

/// 点击收起按钮
- (void)backAction {
    if ([self.delegate respondsToSelector:@selector(backActionOnHeaderView:)]) {
        [self.delegate backActionOnHeaderView:self];
    }
}

/// 点击在线人数
- (void)onlineAction {
    if ([self.delegate respondsToSelector:@selector(onlineNumActionOnHeaderView:)]) {
        [self.delegate onlineNumActionOnHeaderView:self];
    }
}

/// 点击榜单
- (void)rankListAction {
    if ([self.delegate respondsToSelector:@selector(rankListActionOnHeaderView:)]) {
        [self.delegate rankListActionOnHeaderView:self];
    }
}


@end
