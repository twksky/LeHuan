//
//  GCChatPresenter.m
//  GCIM
//
//  Created by alfie on 2022/1/12.
//

#import "GCChatPresenter.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCFamilyDetailModel.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <GCPublic/GCGiftModel.h>

#import "GCChatPresenter+AirDrop.h"
#import "GCChatPresenter+Message.h"
#import "GCChatPresenter+Browser.h"
#import "GCChatPresenter+Menu.h"
#import "GCChatPresenter+Navigation.h"
#import "GCChatPresenter+ChatBar.h"
#import "GCChatPresenter+Card.h"
#import "GCChatPresenter+User.h"
#import "QX9_GCChatTopMsgView_MY7.h"
#import "QX9_GCPushTipView_MY7.h"
#import "QX9_GCChatAtTipView_MY7.h"

//#import "QX9_GCChatVideoBrowser_MY7.h"
#import "QX9_GCVideoScollViewController_MY7.h"
#import "UIButton+Extension.h"
#import "UIView+SDCorner.h"
#import "QX9_GCDataUtils_MY7.h"

#import "QX9_GCIntimacyToastView_MY7.h"
#import "MWCache+Memory.h"
#import "MWCache+Disk.h"

@interface GCChatPresenter ()<GCChatNavigationViewDelegate>

@property (nonatomic, strong) UIImageView *backgroudImageView;
@property(nonatomic, strong) UIVisualEffectView *effectView;
@property (nonatomic, weak) QX9_GCChatAtTipView_MY7 *atTipsView;
@property (nonatomic ,strong)AFBrowserVideoItem *videoItem;

//@property (nonatomic, strong)QX9_GCChatVideoBrowser_MY7 *videoBrowser;

@end

@implementation GCChatPresenter
- (void)dealloc {
    if(_horseRaceLampView){
        [_horseRaceLampView stopAnimation];
    }
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    MWLog(@"-------------------------- 🌹🌹GCChatPresenter释放 --------------------------");
}

#pragma mark - Getter
/// api转发给控制器
- (GCApi *)api {
    return self.viewController.api;
}

/// chatBar
- (QX9_GCChatBar_MY7 *)chatBar {
    
    if (self.chatVm.conversation.conversationId == MWCache.globalConfig.helper.userId ||
        self.chatVm.conversation.conversationId == MWCache.globalConfig.secretary.userId) {
        return nil;
    }
    if (!_chatBar) {
        _chatBar = QX9_GCChatBar_MY7.new;
        _chatBar.chatVm = self.chatVm;
        _chatBar.delegate = self;
        _chatBar.tag = GGChatViewLevel_ChatBar;
        
        [self.viewController.view addSubview:_chatBar];
    }
    return _chatBar;
}

/// 头部卡片
- (QX9_GCChatCardView_MY7 *)cardView {
    if (!_cardView) {
        _cardView = [[QX9_GCChatCardView_MY7 alloc] initWithFrame:(CGRectMake(0, 0, Screen_W, 10+ 162 + 20))];
        _cardView.delegate = self;
    }
    return _cardView;
}

/// 礼物动效
- (GCGiftVapView *)vapView {
    if (!_vapView) {
        _vapView = [[GCGiftVapView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H)];
        _vapView.userInteractionEnabled = NO;
        NSInteger insertIdx = self.viewController.view.subviews.count -1;
        for (NSInteger i = self.viewController.view.subviews.count -1; i > 0 ; i --) {
            UIView *subV = self.viewController.view.subviews[i];
            if (subV.tag > GCChatViewLevel_VapView) {
                insertIdx = MAX(0, i);
            }
        }
        [self.viewController.view insertSubview:_vapView atIndex:insertIdx];
    }
    return _vapView;
}

/// 破冰提示
- (QX9_GCChatBottomIceBreakView_MY7 *)iceBreakView {
    if (!_iceBreakView) {
        _iceBreakView = [[QX9_GCChatBottomIceBreakView_MY7 alloc] init];
        [self.viewController.view addSubview:_iceBreakView];
        [_iceBreakView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(self.viewController.view);
            make.height.mas_equalTo(28);
            make.bottom.equalTo(self.chatBar.mas_top).offset(-10);
        }];
    }
    return _iceBreakView;
}

- (GCShitiBannerView *)shitiView {
    WeakSelf(self)
    if (!_shitiView) {
        _shitiView = [[GCShitiBannerView alloc] init];
        _shitiView.bannerTapBlock = ^{
            NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_recommendation_click rtcExt:ext targetId:weakself.chatVm.conversation.user.userId];
            [GCGiftModuleService showWithReciverId:weakself.chatVm.conversation.conversationId conversationId:weakself.chatVm.conversation.conversationId conversationType:weakself.chatVm.conversation.type roomId:1 familyMembers:weakself.chatVm.conversation.family.members inView:weakself.viewController.view];
        };
        [self.viewController.view addSubview:_shitiView];
        [_shitiView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(self.viewController.view);
            make.height.mas_equalTo([GCShitiBannerView viewHeight]);
            make.bottom.equalTo(self.chatBar.mas_top).offset(0);
        }];
    }
    return _shitiView;
}

/// 空投悬浮窗
- (QX9_GCAirDropFloatView_MY7 *)airDropFloatView {
    if (!_airDropFloatView) {
        _airDropFloatView = QX9_GCAirDropFloatView_MY7.new;
        _airDropFloatView.delegate = self;
        [self.viewController.view addSubview:_airDropFloatView];
        [_airDropFloatView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-5);
            make.top.offset(self.chatVm.chat_navi_H);
            make.width.offset(50);
            make.height.offset(36);
        }];
    }
    return _airDropFloatView;
}

/// 活动浮窗
- (QX9_GCChatActivityFloatView_MY7 *)activityFloatView {
    if (!_activityFloatView) {
        _activityFloatView = QX9_GCChatActivityFloatView_MY7.new;
        _activityFloatView.bottomSpacing = 4;
        _activityFloatView.showCloseBtn = YES;
        _activityFloatView.delegate = self;
        [self.viewController.view insertSubview:_activityFloatView belowSubview:self.chatBar];
        [_activityFloatView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-12.5);
            make.size.mas_equalTo(CGSizeMake(70, 104));
            make.bottom.mas_equalTo(-(SafeArea_H+166));
        }];
    }
    return _activityFloatView;
}

- (UIView *)comboAnimationView {
    if (!_comboAnimationView) {
        _comboAnimationView = [GCGiftModuleService getComboAnimationViewWithPositionY:324.0/812.0 *Screen_H itemMaxCount:2 conversationId:self.chatVm.conversation.conversationId conversationType:self.chatVm.conversation.type];
        [self.viewController.view addSubview:_comboAnimationView];
    }
    return _comboAnimationView;
}

- (NSMutableArray *)addedIndexPaths {
    if (!_addedIndexPaths) {
        _addedIndexPaths = [NSMutableArray new];
    }
    return _addedIndexPaths;
}

- (QX9_GCChatHotestAudioRoomView_MY7 *)hotRoomView {
    if (!_hotRoomView) {
        _hotRoomView = [QX9_GCChatHotestAudioRoomView_MY7 new];
        [self.viewController.view addSubview:_hotRoomView];
        [_hotRoomView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-(414-360));
            make.top.offset(NaviBar_H - 8);
            make.height.mas_greaterThanOrEqualTo(29);
        }];
        
        _hotRoomView.clickHandler = ^(int64_t roomId) {
            [GCRoomModuleService enterAudioRoom:roomId mode:GCRoomModeFamily completion:nil];
        };
    }
    return _hotRoomView;
}

- (UIImageView *)floatVipImg
{
    if(!_floatVipImg){
        _floatVipImg = UIImageView.new;
        _floatVipImg.userInteractionEnabled = YES;
        _floatVipImg.image = [GCMineModuleService imageNamed:@"vip_chat_entry"];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(openVip)];
        [_floatVipImg addGestureRecognizer:tap];
        
        
        //添加手势
        UIPanGestureRecognizer * panGestureRecognizer = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(doMoveVipViewAction:)];
        [_floatVipImg addGestureRecognizer:panGestureRecognizer];
        
    }
    return _floatVipImg;
}



- (UIButton *)unreadMessageBtn
{
    if(!_unreadMessageBtn){
        _unreadMessageBtn = UIButton.new;
        [_unreadMessageBtn setTitle:@" 下一条未读" forState:UIControlStateNormal];
        _unreadMessageBtn.titleLabel.font = GCFont(13);
        _unreadMessageBtn.backgroundColor = UIColor.whiteColor;
        [_unreadMessageBtn setTitleColor:[UIColor colorWithHexString:@"#F4428C"] forState:UIControlStateNormal];
        
        UIImage *image = [GCModuleService imageNamed:@"icon_arrow_next_msg"];
        [_unreadMessageBtn setImage:image forState:UIControlStateNormal];
        
        [_unreadMessageBtn addTarget:self action:@selector(nextMsgActions) forControlEvents:UIControlEventTouchUpInside];
        
    }
    return _unreadMessageBtn;
}






- (void)openVip
{
    UIViewController *vc = [GCMineModuleService getNobleCenterViewController];
    [self.viewController.navigationController pushViewController:vc animated:YES];
}

- (UIView *)playerContainer
{
    if(!_playerContainer){
        _playerContainer = UIView.new;
        _playerContainer.clipsToBounds = YES;
        _playerContainer.layer.cornerRadius = 6;
        [_playerContainer addSubview:self.playerView];
        
        CGFloat btnHeight = 20;
        UIButton *bottomBtn = UIButton.new;
        [bottomBtn setTitle:@"与她视频" forState:UIControlStateNormal];
        bottomBtn.backgroundColor = GCColor_Main;
        bottomBtn.titleLabel.font = GCFont_Regular(12);
        [bottomBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_playerContainer addSubview:bottomBtn];
        
        UIView *coverView = UIView.new;
        coverView.backgroundColor = UIColor.clearColor;
        [_playerContainer addSubview:coverView];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(browserVideo)];
        [coverView addGestureRecognizer:tap];
        
        [bottomBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(_playerContainer.mas_bottom);
            make.left.equalTo(_playerContainer.mas_left);
            make.right.equalTo(_playerContainer.mas_right);
            make.height.equalTo(@(btnHeight));
        }];
        
        [self.playerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_playerContainer.mas_top);
            make.right.equalTo(_playerContainer.mas_right);
            make.left.equalTo(_playerContainer.mas_left);
            make.bottom.equalTo(bottomBtn.mas_top);
        }];
        
        [coverView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(_playerContainer);
        }];
        
        //添加手势
        UIPanGestureRecognizer * panGestureRecognizer = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(doMovePlayerViewAction:)];
        [_playerContainer addGestureRecognizer:panGestureRecognizer];
        
    }
    return _playerContainer;
}

- (AFPlayerView *)playerView
{
    if(!_playerView){
        // 播放器
        _playerView = [AFPlayerView playerViewWithSharePlayer:NO];
        _playerView.userInteractionEnabled = YES;
        // _playerView.layer.cornerRadius = 6;
        //  [self addSubview:_playerView];
        
        //        CGFloat imgWidth = 90;
        //        CGFloat imgH =  imgWidth + 35;
        //        UIView *coverView = UIView.new;
        //        coverView.backgroundColor = UIColor.clearColor;
        //        coverView.frame = CGRectMake(0, 0, imgWidth, imgH);
        //        [_playerView addSubview:coverView];
        
        //        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(browserVideo)];
        //        [coverView addGestureRecognizer:tap];
    }
    return _playerView;
}


- (AFBrowserVideoItem *)videoItem
{
    if(!_videoItem){
        _videoItem = [AFBrowserVideoItem itemWithVideo:self.chatVm.userDetail.videoLink coverImage:self.chatVm.userDetail.videoPhoto duration:0 width:0 height:0];
        _videoItem.loop = YES;
        _videoItem.videoControlEnable = NO;
        _videoItem.playBtnEnable = YES;
        _videoItem.backgroundColor = UIColor.blackColor;
        _videoItem.muteOption = AFPlayerMuteOptionAlways;
        _videoItem.coverContentMode = UIViewContentModeScaleAspectFill;
        //_videoItem.videoContentScale = 1;
        _videoItem.videoGravity = AVLayerVideoGravityResizeAspectFill;
        
        [GoChat.downloadService preloadingVideo:self.chatVm.userDetail.videoLink];
        [self.playerView prepareVideoItem:self.videoItem active:NO];
    }
    return _videoItem;
}

//- (QX9_GCChatVideoBrowser_MY7 *)videoBrowser
//{
//    if(!_videoBrowser){
//        _videoBrowser = [[QX9_GCChatVideoBrowser_MY7 alloc] init];
//        _videoBrowser.transView = _playerView;
//        WeakSelf(self)
//        _videoBrowser.didDismiss = ^{
//            [weakself playerVideo];
//        };
//        _videoBrowser.videoCallHandler = ^{
//            [weakself rtcActionOnChatBar:nil];
//        };
//    }
//    return _videoBrowser;
//}



- (void)playerVideo
{
    if(_playerView){
        [_playerView playVideoItem:self.videoItem completion:^(NSError *error) {
            
        }];
    }
    
}

- (void)pauseVideo
{
    if(_playerView){
        [_playerView pause];
    }
}

- (void)browserVideo
{
    [self pauseVideo];
    
    QX9_GCVideoListModel_MY7 *videoList = QX9_GCVideoListModel_MY7.new;
    videoList.userId = self.chatVm.userDetail.user.userId;
    videoList.videoUrl = self.chatVm.userDetail.videoLink;
    videoList.videoPic = self.chatVm.userDetail.videoPhoto;
    videoList.name = self.chatVm.userDetail.user.nickname;
    videoList.icon = self.chatVm.userDetail.user.avatar;
    videoList.coin = self.chatVm.userDetail.videoCoin;
    
    QX9_GCVideoScollViewController_MY7 *vc = [[QX9_GCVideoScollViewController_MY7  alloc] init];
    vc.firstVideo = videoList;
    [self.viewController.navigationController pushViewController:vc animated:YES];
    
    //[self.videoBrowser browserVideoLink:self.chatVm.userDetail.videoLink pic:self.chatVm.userDetail.videoPhoto currentIndex:0];
}

#pragma mark - UI配置
/// 配置UI
- (void)configSubViews {
    
    // 检查推送提示
    //    [self checkShowPushTips]; //1.1.2版本去除显示
    
    // tableView
    self.tableView.separatorColor = [UIColor clearColor];
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.tag = GGChatViewLevel_TableView;
    self.tableView.tableHeaderView = [[UIView alloc] initWithFrame:(CGRectMake(0, 0, Screen_W, 16))];
    self.tableView.frame = CGRectMake(0, self.chatVm.chat_navi_H+ self.chatVm.chat_report_H, Screen_W, self.chatVm.chat_H - self.chatVm.chat_navi_H - self.chatBar.chatBarHeader_H - SafeArea_H-self.chatVm.chat_report_H);
    __weak typeof(self) weakSelf = self;
    //    self.tableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
    //        [weakSelf getLocalMessageWithDirection:GCSearchDirectionTimeDown];
    //    }];
    [self.tableView attachRefreshHeaderBlock:^{
        [weakSelf getLocalMessageWithDirection:GCSearchDirectionTimeDown];
    }];
    
    // 导航栏配置
    [self configNavigationView];
    
    // 跑马灯效果
    [self configHorseRaceLampView];
    
    // 配置聊天背景
    [self configBackGroupView];
    
    // 监听家族
    [self addObserverFamily];
    
    //[self addObserverConversionUser];
    
    
    // 更新空投浮窗
    [self updateAirDropFloatView];
    
    [self configAtMeTipView];
    
    //音视频体验卡
    // [self showVideoCardTips];
    
    // 认证提示
    //[self alertAuthentication];
    
    if(![self.chatVm.conversation isSystemConversation]){
        [self.viewController.view addSubview:self.floatVipImg];
        [self.viewController.view bringSubviewToFront:self.floatVipImg];
        
        [self.viewController.view addSubview:self.unreadMessageBtn];
        [self.viewController.view bringSubviewToFront:self.unreadMessageBtn];
        
        [self updateFloatVipImg];
    }
    
    // 自动弹出礼物界面
    [self autoShowSendGiftView];
    [self addObserveNotification];
    
    
}

- (void)updateFloatVipImg
{
    if(![self.chatVm.conversation isSystemConversation]){
        CGFloat vipImgH = 60;
        CGFloat offsetY = 100;
        CGFloat rightX = 15;
        self.floatVipImg.frame = CGRectMake(Screen_W-vipImgH-rightX, self.chatBar.origin.y-offsetY-vipImgH-8, vipImgH, vipImgH);
        
        CGFloat unreadMessageBtnW = 100;
        CGFloat unreadMessageBtnH = 30;
        self.unreadMessageBtn.frame = CGRectMake(Screen_W-100, self.chatBar.origin.y-70-unreadMessageBtnH, unreadMessageBtnW, unreadMessageBtnH);
        
        [_unreadMessageBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleRight imageTitleSpace:5];
        [_unreadMessageBtn viewAnyCorner:UIRectCornerTopLeft |  UIRectCornerBottomLeft Radius:30/2.0f borderColor:nil];
        
        [self updatePlayerImgView];
    }
    
}

- (void)configPlayerView
{
    if([self.chatVm.conversation isSystemConversation]){
        return;
    }
    if(self.chatVm.userDetail.videoLink && self.chatVm.userDetail.videoPhoto){
        [self.viewController.view addSubview:self.playerContainer];
        [self updatePlayerImgView];
        [self playerVideo];
    }
}

- (void)updatePlayerImgView
{
    if(!_playerView){
        return;
    }
    
    CGFloat imgWidth = 80;
    CGFloat btnH = 20;
    CGFloat imgH =  imgWidth + 20 + btnH;
    CGFloat rightX = 15;
    _playerContainer.frame = CGRectMake(Screen_W-imgWidth-rightX, CGRectGetMinY(self.floatVipImg.frame)-imgH-10, imgWidth, imgH);
}

/// 配置聊天背景
- (void)configBackGroupView {
    if ([self.chatVm.conversation isSystemConversation]) {
        self.viewController.view.backgroundColor = GCColorFromString(@"#F3F3F5");
        return;
    }
    if (!self.effectView) {
        self.effectView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect mwui_effectWithBlurRadius:20]];
        [self.viewController.view insertSubview:self.effectView atIndex:0];
        self.backgroudImageView = [[UIImageView alloc] initWithFrame:self.viewController.view.bounds];
        self.backgroudImageView.contentMode = UIViewContentModeScaleAspectFill;
        self.backgroudImageView.clipsToBounds = YES;
        [self.viewController.view insertSubview:self.backgroudImageView atIndex:0];
        self.effectView.frame = self.backgroudImageView.frame;
        UIView *coverView = [[UIView alloc] initWithFrame:self.backgroudImageView.bounds];
        coverView.backgroundColor = [UIColor.blackColor colorWithAlphaComponent:0.2];
        [self.backgroudImageView addSubview:coverView];
    }
    
    NSString *avatar = nil;
    switch (self.chatVm.conversation.type) {
        case GCConversationTypeChat: {
            avatar = self.chatVm.conversation.user.avatar;
        }
            break;
        case GCConversationTypeGroupChat:
            avatar = self.chatVm.conversation.family.avatar;
            
            break;
        default:
            break;
    }
    if (avatar.length) {
        [self.backgroudImageView sd_setImageWithURL:[NSURL URLWithString:[avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_UserAvatar];
    }
}

/// 配置导航栏
- (void)configNavigationView {
    int style = 0;
    if ([self.chatVm.conversation isSystemConversation]) {
        style = 1;
        self.viewController.statusBarStyle = MWStatusBarStyleDarkContent;
    }
    _navigationView = [[QX9_GCChatNavigationView_MY7 alloc] initWithFrame:(CGRectMake(0, 0, Screen_W, self.chatVm.chat_navi_H)) style:style];
    _navigationView.delegate = self;
    [_navigationView attachViewModel:self.chatVm];
    [self.viewController.view addSubview:_navigationView];
}


/// 配置跑马灯
-(void)configHorseRaceLampView
{
    //CGFloat viewHeight = 35;
    
    _horseRaceLampView = [[HorseRaceLampView alloc] initWithFrame:CGRectMake(0, NaviBar_H, Screen_W, self.chatVm.chat_report_H)];
    
    
    _horseRaceLampView.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
    [self.viewController.view addSubview:_horseRaceLampView];
    
    HorseRaceLampModel *model = [[HorseRaceLampModel alloc] init];
    model.title = @"一切以 投资、理财、炒币、炒股 等赚钱理由，要求加微信或下载其他软件，均为诈骗，请 立即举报";
    [_horseRaceLampView setItems:@[model]];
    [self.viewController.view bringSubviewToFront:_horseRaceLampView];
    
    [_horseRaceLampView startAnimation];
    __weak typeof(self) weakself = self;
    
    _horseRaceLampView.linkBlock = ^(NSInteger index) {
        
        [weakself reportActions];
    };
    
    
}

- (void)addObserverFamily {
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
        [self.KVOController unobserveAll];
        __weak typeof(self) weakSelf = self;
        [self.KVOController observe:self.chatVm.conversation.family keyPaths:@[@"name",@"avatar"] options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, GCFamilyModel *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
            [weakSelf.navigationView attachViewModel:weakSelf.chatVm];
            [weakSelf.backgroudImageView sd_setImageWithURL:[NSURL URLWithString:object.avatar] placeholderImage:[GCIMModuleService imageNamed:@"icon_family_head"]];
        }];
    }
}

- (void)addObserverConversionUser
{
    if (self.chatVm.conversation.type != GCConversationTypeChat) return;
    
    [self.KVOController unobserveAll];
    __weak typeof(self) weakSelf = self;
    
    [self.KVOController observe:self.chatVm.conversation.user keyPaths:@[@"intimacy"] options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, GCUserModel*  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf.navigationView attachViewModel:weakSelf.chatVm];
    }];
    
}

/// 展示头部卡片
- (void)showCardView {
    // 非单聊 不展示
    if (self.chatVm.conversation.type != GCConversationTypeChat) return;
    // 过滤小助手小秘书
    if (self.chatVm.conversation.conversationId == MWCache.globalConfig.helper.userId ||
        self.chatVm.conversation.conversationId == MWCache.globalConfig.secretary.userId) return ;
    if (!self.chatVm.conversation.user) return;
    // 仅登录用户性别为男性时才展示
    if (MWCache.user.gender != GCGenderTypeMale) return;
    // 注销用户不展示
    if (self.chatVm.conversation.user.revoked == GCAccountRevokedStatusRevoked) return;
    [self.cardView attachData:self.chatVm.conversation.user];
    self.tableView.tableHeaderView = self.cardView;
    
    // 监听注销状态
    WeakSelf(self);
    [MWDataSync removeObserver:self object:self.chatVm.conversation.user];
    [MWDataSync addObserver:self object:self.chatVm.conversation.user syncBlock:^(GCUserModel * object, NSArray<NSString *> *properties, MWDataSyncOption option) {
        StrongSelf(self);
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.chatVm.conversation.user.userId == object.userId && self.chatVm.conversation.user.revoked == GCAccountRevokedStatusRevoked) {
                self.tableView.tableHeaderView = nil;
            }
        });
    }];
}


- (void)updateCardView:(NSArray *)pic
{
    //[self.cardView updateAlbum:pic];
}

/// 展示置顶消息
- (void)showTopMsgWithMsg:(GCMessage *)msg {
    
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        NSArray *array = [response.data valueForKey:@"members"];
        if (array.count > 0) {
            NSDictionary *dic = array[0];
            GCFamilyMemberModel *member = [GCFamilyMemberModel yy_modelWithJSON:dic];
            if (member) {
                [QX9_GCChatTopMsgView_MY7 showWithMsg:msg memberRole:member.role inView:weakself.viewController.view];
                [weakself bringAirDropFloatViewToFront];
            }
            return;
        }
        [QX9_GCChatTopMsgView_MY7 showWithMsg:msg memberRole:0 inView:weakself.viewController.view];
        [weakself bringAirDropFloatViewToFront];
    }] getGroupMemberWithFamilyId:self.chatVm.conversation.conversationId memberIds:@[@(msg.fromId)]];
}

- (void)configShitiView {
    //判断当天有没有显示
    //如果当天没有显示就是YES，当天显示过了就是NO
    //判断
    //MWCache.lastShitiTime(时间戳（日）是不是今天)，MWCache.lastShitiTime是一个string
    //判断当天有没有显示
        //如果当天没有显示就是YES，当天显示过了就是NO
        
        // 获取今天的日期字符串（格式：YYYY-MM-DD）
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        formatter.dateFormat = @"yyyy-MM-dd";
        NSString *todayString = [formatter stringFromDate:[NSDate date]];
        
        // 获取上次显示的时间戳（日）
        NSString *lastShitiTime = MWCache.lastShitiTime;
        
        // 判断：如果lastShitiTime为空或与今天不同，说明当天没有显示过（YES）
        BOOL shouldShow = (lastShitiTime == nil || lastShitiTime.length == 0 || ![lastShitiTime isEqualToString:todayString]);
        
        if (shouldShow) {
            // 当天没有显示过，可以显示
            // 在这里添加显示视图的逻辑
            [self.shitiView showWithConversationTypeinView:self.viewController.view];
        } else {
            // 当天已经显示过了，不显示
            // 在这里添加不显示或隐藏视图的逻辑
        }
    
    
//    if (self.chatVm.conversation.type == GCConversationTypeChat && (MWCache.user.isNew || MWCache.user.ut == GCUserTypeMember)) {
        
//    [self.shitiView showWithConversationTypeinView:self.viewController.view];
    
//        self.tableView.contentInset = UIEdgeInsetsMake(0, 0, [GCShitiBannerView viewHeight], 0);
//        if (self.chatVm.data.count - self.tableView.indexPathsForVisibleRows.lastObject.row <= 6) {
//            if ([self.tableView numberOfRowsInSection:0] > 0) {
//                NSIndexPath *indexPath = [NSIndexPath indexPathForRow:([self.tableView numberOfRowsInSection:0]-1) inSection:0];
//                [self.tableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
//            }
//        }
//    }
}

/// 展示破冰提示
- (void)configIceBreakView {
    if (self.chatVm.conversation.conversationId == MWCache.globalConfig.helper.userId ||
        self.chatVm.conversation.conversationId == MWCache.globalConfig.secretary.userId ||
        !self.chatBar) {
        return;
    }
//    if (self.chatVm.conversation.type == GCConversationTypeChat && (MWCache.user.isNew || MWCache.user.ut == GCUserTypeMember)) {
        [self.iceBreakView showWithConversationType:self.chatVm.conversation.type conversation:self.chatVm.conversation inView:self.viewController.view];
        self.tableView.contentInset = UIEdgeInsetsMake(0, 0, 38, 0);
        if (self.chatVm.data.count - self.tableView.indexPathsForVisibleRows.lastObject.row <= 6) {
            if ([self.tableView numberOfRowsInSection:0] > 0) {
                NSIndexPath *indexPath = [NSIndexPath indexPathForRow:([self.tableView numberOfRowsInSection:0]-1) inSection:0];
                [self.tableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
            }
        }
//    }
}




/// 展示推送提示
- (void)checkShowPushTips {
    if (![self.viewController isEqual:[GoChat currentVc]]) {
        return;
    }
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Push];
    float newNaviH = NaviBar_H;
    if (!permission) {
        //newNaviH = NaviBar_H + 60;
        newNaviH = NaviBar_H;
    } else {
        newNaviH = NaviBar_H;
    }
    if (newNaviH == self.chatVm.chat_navi_H) {
        return;
    }
    self.chatVm.chat_navi_H = newNaviH;
    self.tableView.frame = CGRectMake(0, self.chatVm.chat_navi_H + self.chatVm.chat_report_H, Screen_W, self.chatVm.chat_H - self.chatVm.chat_navi_H - self.chatBar.chatBarHeader_H - SafeArea_H-self.chatVm.chat_report_H);
    self.navigationView.frame = (CGRectMake(0, 0, Screen_W, self.chatVm.chat_navi_H));
}

- (void)configAtMeTipView {
    if (self.chatVm.conversation.type != GCConversationTypeGroupChat) {
        return;
    }
    GCMessage *msg = [GCDatabase getFirstAtMessageWithConversationId:self.chatVm.conversation.conversationId type:self.chatVm.conversation.type];
    if (msg) {
        [self showAtTipWithMsg:msg];
    }
}

/// 展示@ 提示
- (void)showAtTipWithMsg:(GCMessage *)msg {
    if (!msg || msg.isSender || self.atTipsView) {
        return;
    }
    WeakSelf(self);
    self.atTipsView = [QX9_GCChatAtTipView_MY7 showWithAtMessage:msg inView:self.viewController.view complete:^(GCMessage * _Nonnull atMsg) {
        [weakself.chatVm.data removeAllObjects];
        weakself.chatVm.indexMsg = atMsg;
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakself getLocalMessageWithDirection:GCSearchDirectionTimeDown];
        });
    }];
}

- (void)receiveStartSendGiftCombo:(NSNotification *)noti {
    GCGiftSendReqModel *reqModel = noti.object;
    if (reqModel && reqModel.conversationType == self.chatVm.conversation.type && reqModel.conversationId == self.chatVm.conversation.conversationId && !self.comboView) {
        self.comboView = [GCGiftModuleService showGiftComboViewWithReqModel:reqModel frame:CGRectMake(Screen_W - 74 - 20, Screen_H - self.chatBar.chatBar_H - 74 -18, 74, 74) inView:self.viewController.view complete:^(BOOL isSuccess) {
            
        }];
    }
}

- (void)hideHotAudioRoom {
    if (_hotRoomView) {
        [_hotRoomView removeFromSuperview];
        _hotRoomView = nil;
    }
}

///判断是否需要直接拨打语音通话
- (void)checkCallAudioEnter {
    if (self.chatVm.conversation.type == GCConversationTypeChat && MWCache.callAudioEnterChat == self.chatVm.conversation.conversationId) {
        MWCache.callAudioEnterChat = 0;
        WeakSelf(self);
        [GCRtcModuleService startCallWithType:GCCallTypeAudio remoteUserId:self.chatVm.conversation.conversationId entrance:GCRtcEntranceTips rtcInfo:nil completion:^(MWResponseModel *response) {
            switch (response.code) {
                case GCResponseCodeOperationSendGift:
                    // 送礼物
                    [weakself giftActionOnChatBar:weakself.chatBar];
                    break;
                case GCResponseCodeOperationTextChat:
                    // 文字聊
                    weakself.chatBar.chatBarStatus = GCChatBarStatusKeyboard;
                    break;
                default:
                    break;
            }
        }];
    }
}

#pragma mark - 刷新UI
/// 获取到数据后更新UI
- (void)updateSubViews {
    // 展示用户信息卡片
    [self showCardView];
}

- (void)reloadTableView {
    MWSafePerformOnMainThead(^{
        [self.tableView reloadData];
    });
}

- (void)reloadTableView:(NSNotification *)notification {
    MWSafePerformOnMainThead(^{
        GCMessage *msg = notification.object;
        NSLog(@"XXXXXXXexpireTime-%lld",msg.expireTime);
        NSUInteger index = [self.chatVm.data.reverseObjectEnumerator.allObjects indexOfObjectPassingTest:^BOOL(GCMessage *message, NSUInteger idx, BOOL *stop) {
            NSLog(@"XXXXXXXexpireTimeMSGcontent-%@",msg.content.contentId);
            NSLog(@"XXXXXXXexpireTimeMessagecontent-%@",message.content.contentId);
            return (message.msgId == msg.msgId);
        }];

        if (index != NSNotFound) {
            // 注意：因为是倒序数组，需要转换真实索引
            NSUInteger realIndex = self.chatVm.data.count - 1 - index;
            if ([self.chatVm.data isKindOfClass:[NSMutableArray class]]) {
                [self.chatVm.data replaceObjectAtIndex:realIndex withObject:msg];
                NSLog(@"XXXXXXXexpireNSNotFound-%zd",realIndex);
            } else {
                NSMutableArray *mutableData = [self.chatVm.data mutableCopy];
                [mutableData replaceObjectAtIndex:realIndex withObject:msg];
                self.chatVm.data = mutableData;
                NSLog(@"XXXXXXXexpireMutableData-%zd",realIndex);
            }
        }
        
        [self.tableView reloadData];
    });
}

- (void)addCellWithIdx:(NSInteger)index {
    @try {
        MWSafePerformOnMainThead(^{
            [self.tableView beginUpdates];
            [self.tableView insertRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:index inSection:0]] withRowAnimation:UITableViewRowAnimationBottom];
            [self.tableView endUpdates];
        });
    } @catch (NSException *exception) {
        MWSafePerformOnMainThead(^{
            [self.tableView reloadData];
        });
    } @finally {
        
    }
}

- (void)addCellWithIndexPaths:(NSArray <NSIndexPath *>*)indexPaths {
    @try {
        MWSafePerformOnMainThead(^{
            [self.tableView beginUpdates];
            [self.tableView insertRowsAtIndexPaths:indexPaths withRowAnimation:UITableViewRowAnimationBottom];
            [self.tableView endUpdates];
        });
    } @catch (NSException *exception) {
        MWSafePerformOnMainThead(^{
            [self.tableView reloadData];
        });
    } @finally {
        
    }
}


- (void)updateCellWithIndex:(NSInteger)index {
    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:index inSection:0];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
       //tablview先添加数据后0.2轮询刷新，可能tableview上还未加载出来
        @try {
            MWSafePerformOnMainThead(^{
                [self.tableView beginUpdates];
                [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
                [self.tableView endUpdates];
            });
        } @catch (NSException *exception) {
            MWSafePerformOnMainThead(^{
                [self.tableView reloadData];
            });
        } @finally {
            
        }
    });
}


#pragma mark - 结束编辑
- (void)endEditing {
    _chatBar.chatBarStatus = GCChatBarStatusNormal;
//    [_chatBar resignFirstResponder];
}



#pragma mark - reportActions

- (void)reportActions
{
    [GCReportModuleService showReportReasonListWithCurrentVC:self.viewController targetType:GCReportTargetTypeUser targetId:self.chatVm.conversation.user.userId beReportedUserId:self.chatVm.conversation.user.userId message:nil reportResulltBlock:^(BOOL isSuccess) {
        if (isSuccess) {
            GCLog(@"用户举报成功");
            [GCDatabase deleteConversation:self.chatVm.conversation.conversationId type:self.chatVm.conversation.type isDeleteMessages:YES];
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedDeleteConversation object:self.chatVm.conversation];
            [self.viewController.navigationController popToRootViewControllerAnimated:YES];
        }
        else{
            GCLog(@"用户举报失败");
        }
    }];
}

#pragma -mark 自动弹出礼物界面

- (void)autoShowSendGiftView
{
    if(self.chatVm.fromType == ChatViewFromType_WeChatAlert ||
       self.chatVm.fromType == ChatViewFromType_GuardAngel ||
       self.chatVm.fromType == ChatViewFromType_WeChatIntimal){
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self giftActionOnChatBar:self.chatBar];
        });
    }
}



- (void)addObserveNotification
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(showGiftView) name:GCNotification_ShowChatViewGiftView object:nil];
}

- (void)showGiftView
{
    [self giftActionOnChatBar:self.chatBar];
}

#pragma mark -

// 充值成功再次打开视频界面
//- (void)receiveVideoChatRechargeSuccess:(NSNotification *)note
//{
//    // 发起音视频通话
//    WeakSelf(self)
//    [GCRtcModuleService startCallWithType:GCCallTypeVideo remoteUserId:self.chatVm.conversation.conversationId entrance:(GCRtcEntranceChatBar) rtcInfo:nil completion:^(MWResponseModel *response) {
//        switch (response.code) {
//            case GCResponseCodeOperationSendGift:
//                // 送礼物
//                [weakself giftActionOnChatBar:weakself.chatBar];
//                break;
//            case GCResponseCodeOperationTextChat:
//                // 文字聊
//                weakself.chatBar.chatBarStatus = GCChatBarStatusKeyboard;
//                break;
//            default:
//                break;
//        }
//    }];
//}

#pragma mark - 可拖动

- (void)doMovePlayerViewAction:(UIPanGestureRecognizer *)recognizer
{
    UIView *tapView = recognizer.view;
    
    UIEdgeInsets safeInsets = UIEdgeInsetsMake(0, 10, 10, 0);
    UIView *parentView = tapView.superview;
    
    //1、手势在self.view坐标系中移动的位置
    CGPoint translation = [recognizer translationInView:parentView];
    CGPoint newCenter = CGPointMake(recognizer.view.center.x + translation.x,
                                    recognizer.view.center.y + translation.y);

    //2、限制屏幕范围：
    
    //上边界的限制
    newCenter.y = MAX(recognizer.view.frame.size.height/2 + safeInsets.top, newCenter.y);
    
    //下边界的限制
    newCenter.y = MIN(parentView.frame.size.height - safeInsets.bottom- recognizer.view.frame.size.height/2, newCenter.y);
    
    //左边界的限制
    newCenter.x = MAX(recognizer.view.frame.size.width/2, newCenter.x);
    
     //右边界的限制
    newCenter.x = MIN(parentView.frame.size.width - recognizer.view.frame.size.width/2,newCenter.x);
    
    //设置中心点范围
   // recognizer.view.center = newCenter;
    [tapView setCenter:newCenter];
    
    //3、将手势坐标点归0、否则会累加
    [recognizer setTranslation:CGPointZero inView:parentView];
}


- (void)doMoveVipViewAction:(UIPanGestureRecognizer *)recognizer
{
    UIView *tapView = recognizer.view;
    
    UIEdgeInsets safeInsets = UIEdgeInsetsMake(0, 10, 10, 0);
    UIView *parentView = tapView.superview;
    
    //1、手势在self.view坐标系中移动的位置
    CGPoint translation = [recognizer translationInView:parentView];
    CGPoint newCenter = CGPointMake(recognizer.view.center.x + translation.x,
                                    recognizer.view.center.y + translation.y);

    //2、限制屏幕范围：
    
    //上边界的限制
    newCenter.y = MAX(recognizer.view.frame.size.height/2 + safeInsets.top, newCenter.y);
    
    //下边界的限制
    newCenter.y = MIN(parentView.frame.size.height - safeInsets.bottom- recognizer.view.frame.size.height/2, newCenter.y);
    
    //左边界的限制
    newCenter.x = MAX(recognizer.view.frame.size.width/2, newCenter.x);
    
     //右边界的限制
    newCenter.x = MIN(parentView.frame.size.width - recognizer.view.frame.size.width/2,newCenter.x);
    
    //设置中心点范围
   // recognizer.view.center = newCenter;
    [tapView setCenter:newCenter];
    
    //3、将手势坐标点归0、否则会累加
    [recognizer setTranslation:CGPointZero inView:parentView];
}

#pragma mark -nextMsg
//completion:(void (^)(UIImage *image))completion
- (void)getNextMsgConversionId:(void (^)(int64_t nextId))completion
{
    WeakSelf(self);
    
    NSArray *markMsgs = GCDatabase.getAllUnReadMsgs;
    if(markMsgs.count <= 0){
        dispatch_async(dispatch_get_main_queue(), ^{
            !completion ?: completion(0);
        });
        return;
    }
    int64_t conversionid = 0;
    for (GCMessage *message in markMsgs) {
        if(weakself.chatVm.conversation.conversationId != message.fromId){
            conversionid = message.fromId;
            break;
        }
    }
    
    !completion ?: completion(conversionid);

}

- (void)nextMsgActions
{
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_Next_Message_Click];
    
    WeakSelf(self);
    [self getNextMsgConversionId:^(int64_t nextId) {
        if(nextId == 0){
            MWToast.show(@"当前列表消息已经处理完了");
            return;
        }
        [weakself.viewController.navigationController popViewControllerAnimated:NO];
        UIViewController *vc = [GCIMModuleService getChatViewControllerWithConversationId:nextId type:GCConversationTypeChat];
        [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
        
    }];
    
}

- (void)showNextLevelTips
{
    
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    NSString *lastDateString = [dateFormatter stringFromDate:[NSDate dateWithTimeIntervalSince1970:ServerTimestamp/1000]];

    if ([lastDateString isEqualToString:MWCache.lastIntimacyToastTime]) {
       
        return;
    }
    MWCache.lastIntimacyToastTime = lastDateString;
    float nextLevelExp  = (float)self.chatVm.userDetail.user.intiLevel.nextLevelExp;
    NSString *nextLevelName = self.chatVm.userDetail.user.intiLevel.nextLevelName;
    NSLog(@"%lf",nextLevelExp);
    NSString *tips = [NSString stringWithFormat:@"还差%@度达到%@",@(ceil(nextLevelExp/100)),nextLevelName];
    
    [QX9_GCIntimacyToastView_MY7 showMsg:tips];
}

@end



