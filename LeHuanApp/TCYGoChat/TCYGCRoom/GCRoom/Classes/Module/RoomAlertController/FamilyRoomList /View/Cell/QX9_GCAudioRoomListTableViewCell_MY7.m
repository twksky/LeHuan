//
//  GCAudioRoomListTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/4/25.
//

#import "QX9_GCAudioRoomListTableViewCell_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCAudioRoomListOnMicUserView_MY7.h"
#import "QX9_GCRoomModel_MY7.h"


@interface QX9_GCAudioRoomListTableViewCell_MY7()

/* 背景图 */
@property(nonatomic,strong)UIView *bgView;
/* 封面头像 */
@property(nonatomic,strong)UIImageView *coverImg;
/* 麦上用户列表 */
@property (nonatomic, strong) MWAnimationView *voiceAniView;
/* 渐变色背景 */
@property(nonatomic,strong)UIImageView *typeBgImg;
/* 房间名 */
@property(nonatomic,strong)UILabel *nameLab;
/* 房间权限状态 */
@property(nonatomic,strong)UIButton *accessBtn;
/* 热度 */
@property(nonatomic,strong)UIButton *hotBtn;
/* 麦上用户列表 */
@property(nonatomic,strong)QX9_GCAudioRoomListOnMicUserView_MY7 *userListView;

@end

@implementation QX9_GCAudioRoomListTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data

-(void)setModel:(QX9_GCRoomModel_MY7 *)model{
    _model = model;
    
    // 封面头像
    [self.coverImg sd_setImageWithURL:[NSURL URLWithString:[model.coverUrl gc_imageUrlWithQuality:40]]];
    
    // 房间名
    self.nameLab.text = model.name;
        
    // 房间状态
    self.accessBtn.hidden = model.permission == GCRoomPermissionNone ? YES : NO;// 加固
    BOOL isOpen = model.permission == GCRoomPermissionOpen ? YES : NO;// 是否公开
    [self.accessBtn setTitle:isOpen ? @"公开" : @"仅家族" forState:UIControlStateNormal];
    [self.accessBtn setTitleColor:isOpen ? GCColorFromStringA(@"7B3AF6", 0.5) : GCColor_Text4 forState:UIControlStateNormal];
    [self.accessBtn setBackgroundColor:isOpen ? GCColorFromStringA(@"7B3AF6", 0.1) : GCColorFromStringA(@"F7F7F8", 1)];
    // 热度
    self.hotBtn.hidden = model.hot > 0 ? NO : YES;// 热度大于0
    [self.hotBtn setTitle:[NSString gc_momentCountStrWithCount:model.hot/100] forState:0];
    [self.hotBtn setImage:[GCRoomModuleService imageNamed:@"room_list_hot"] forState:0];
    [self.hotBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:0];
    
    // 麦上用户头像
    self.userListView.userUrlArr = model.onMicAvatars;
}

#pragma mark - UI

-(void)configSubview{
    self.contentView.backgroundColor = UIColor.clearColor;
    self.backgroundColor = UIColor.clearColor;
    // 背景
    [self.contentView addSubview:self.bgView];
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.mas_equalTo(self.contentView);
        make.bottom.mas_equalTo(-12);
    }];
    // 封面头像
    [self.bgView addSubview:self.coverImg];
    [self.coverImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(60, 60));
        make.left.mas_equalTo(2);
        make.centerY.offset(0);
    }];
    // 渐变色
    [self.coverImg addSubview:self.typeBgImg];
    [self.typeBgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self.coverImg);
        make.height.mas_equalTo(20);
    }];
    // lottie
    [self.coverImg addSubview:self.voiceAniView];
    [self.voiceAniView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self.coverImg);
        make.height.mas_equalTo(20);
    }];
    [self.voiceAniView playWithCompletion:nil];
    // 房间名
    [self.bgView addSubview:self.nameLab];
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.coverImg.mas_right).mas_offset(14);
        make.top.mas_equalTo(9);
        make.height.mas_equalTo(22);
    }];
    // 房间权限状态
    [self.bgView addSubview:self.accessBtn];
    [self.bgView addSubview:self.hotBtn];
    [self.accessBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab.mas_right).mas_offset(2);
        make.centerY.equalTo(self.nameLab.mas_centerY);
        make.height.mas_equalTo(16);
        make.right.mas_lessThanOrEqualTo(self.hotBtn.mas_left).mas_offset(-2);
    }];
    // 热度
    [self.hotBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(12);
        make.right.mas_equalTo(-12);
        make.centerY.equalTo(self.nameLab.mas_centerY);
    }];
    [self.hotBtn setImage:[GCRoomModuleService imageNamed:@"room_list_hot"] forState:0];
    [self.hotBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:0];
    // 麦上用户
    [self.bgView addSubview:self.userListView];
    [self.userListView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab.mas_left);
        make.height.mas_equalTo(16);
        make.bottom.mas_equalTo(-9);
        make.right.mas_equalTo(-12);
    }];
}

#pragma mark - lazy

-(UIView *)bgView{
    if (!_bgView) {
        _bgView = [UIView new];
        _bgView.backgroundColor = [UIColor whiteColor];
        GCViewRadius(_bgView, 10);
    }
    return _bgView;
}

-(UIImageView *)coverImg{
    if (!_coverImg) {
        _coverImg = [UIImageView new];
        _coverImg.contentMode = UIViewContentModeScaleAspectFill;
        _coverImg.clipsToBounds = YES;
        GCViewRadius(_coverImg, 8);
    }
    return _coverImg;
}
-(UIImageView *)typeBgImg{
    if (!_typeBgImg) {
        _typeBgImg = [UIImageView new];
        _typeBgImg.contentMode = UIViewContentModeScaleAspectFill;
        _typeBgImg.image = [GCRoomModuleService imageNamed:@"room_list_chat_green"];
    }
    return _typeBgImg;
}


- (MWAnimationView *)voiceAniView {
    if (!_voiceAniView) {
        _voiceAniView = [[MWAnimationView alloc] initWithFrame:CGRectZero];
        [_voiceAniView setBackgroundBehavior:MWLottieBackgroundBehaviorPauseAndRestore];
        [_voiceAniView setContentMode:UIViewContentModeScaleAspectFit];
        [_voiceAniView attachFileName:@"room_list_wave" bundle:[GCRoomModuleService assetsBundle]];
        _voiceAniView.loopAnimationCount = -1;
        _voiceAniView.renderEngine = MWLottieRenderEngineCoreAnimation;
        _voiceAniView.backgroundColor = [UIColor clearColor];
        _voiceAniView.userInteractionEnabled = NO;
    }
    return _voiceAniView;
}

-(UILabel *)nameLab{
    if (!_nameLab) {
        _nameLab = [UILabel new];
        _nameLab.textColor = GCColor_Text1;
        _nameLab.font = GCFont_Regular(14);
    }
    return _nameLab;
}
-(UIButton *)accessBtn{
    if (!_accessBtn) {
        _accessBtn = [UIButton new];
//        _accessBtn.titleEdgeInsets = UIEdgeInsetsMake(0, 6, 0, 6);
        [_accessBtn setContentEdgeInsets:UIEdgeInsetsMake(0, 6, 0, 6)];
        GCViewRadius(_accessBtn, 8);
        _accessBtn.titleLabel.font = GCFont_Regular(10);
        _accessBtn.userInteractionEnabled = NO;
    }
    return _accessBtn;
}
-(UIButton *)hotBtn{
    if (!_hotBtn) {
        _hotBtn = [UIButton new];
        [_hotBtn setTitleColor:GCColorFromString(@"F2BCC9") forState:UIControlStateNormal];
        _hotBtn.titleLabel.font = GCFont_GilroyBold(11);
        _hotBtn.userInteractionEnabled = NO;
    }
    return _hotBtn;
}

-(QX9_GCAudioRoomListOnMicUserView_MY7 *)userListView{
    if (!_userListView) {
        _userListView = [QX9_GCAudioRoomListOnMicUserView_MY7 new];
    }
    return _userListView;
}
@end
