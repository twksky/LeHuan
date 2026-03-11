//
//  QX9_GCVideoRecommendAlertView_MY7.m
//  GCPublic
//
//  Created by Apple on 2023/6/28.
//

#import "QX9_GCVideoRecommendAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "MWCache+MemoryAndDisk.h"
#import "GCApi+Rtc.h"
#import "GCRtcInfo.h"
#import "GCGlobalConfigModel.h"
#import "MWAudioPlayer.h"
#import "UIView+Gradient.h"
#import <AFBrowser/AFPlayerView.h>
#import "AFBrowserItem.h"
#import "UIButton+Extension.h"
#import "GCApi+Home.h"



@interface QX9_GCVideoRecommendAlertView_MY7 ()

@property (nonatomic, strong)UIView *container;
// 匹配度
@property (nonatomic, strong) UILabel *matchLabel;

//描述语句
@property (nonatomic, strong) UILabel *desLabel;

@property (nonatomic, strong) UIImageView *portraitImg;

@property (nonatomic, strong) UIImageView *bottomLabel;

/** 播放器 */
@property (nonatomic, strong) AFPlayerView      *playerView;

// 是否有视频秀
@property (nonatomic, assign)BOOL hasVideo;



@end

@implementation QX9_GCVideoRecommendAlertView_MY7



- (instancetype)init {
    if (self = [super init]) {
        self.backgroundColor = [UIColor clearColor];
       // [self setUpUIData];
    
        //[self setupUIData];
        [self setupView];
        
      //  UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(disMiss)];
       // [self addGestureRecognizer:tap];
        
    }
    return self;
}

- (void)setupView
{
    
    self.frame = [UIScreen mainScreen].bounds;
    CGFloat offsetX = 30;
    CGFloat containerW = Screen_W - 2*offsetX;
    CGFloat containerH = 1.60*containerW;
    
    
    [self addSubview:self.container];
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.height.equalTo(@(containerH));
        make.width.equalTo(@(containerW));
    }];
    
    
    float imgRate = 0.26;
    
    CGFloat addTopH = 45;
    
    CGFloat imageWidth = containerW;
    CGFloat imageHeight = imageWidth*imgRate + addTopH;
    
    // 背景图片
    UIImageView *iconImgView = UIImageView.new;
    iconImgView.userInteractionEnabled = YES;
    iconImgView.contentMode = UIViewContentModeScaleAspectFill;
    iconImgView.image = [GCModuleService imageNamed:@"alert_video_rec_bg"];
    [self.container addSubview:iconImgView];
    
    [iconImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.container.mas_top);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.equalTo(@(imageWidth));
        make.height.equalTo(@(imageHeight));
    }];
    
    
    
    // 缘分推荐
    
    //UIButton *closeBtn = UIButton.new;
    UIImageView *closeBtn = UIImageView.new;
    closeBtn.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(closeAction)];
    [closeBtn addGestureRecognizer:tap];
    closeBtn.image = [GCModuleService imageNamed:@"alertBigClose"];
    [iconImgView addSubview:closeBtn];
    
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(iconImgView.mas_top).offset(10);
        make.left.equalTo(iconImgView.mas_left).offset(10);
        make.width.height.equalTo(@(addTopH-20));
    }];
    
    
    UIButton *refreshBtn = UIButton.new;
    [iconImgView addSubview:refreshBtn];
    [refreshBtn setImage:[GCModuleService imageNamed:@"refresh_small"] forState:UIControlStateNormal];
    refreshBtn.titleLabel.font = GCFont_Regular(14);
    
    [refreshBtn setTitle:@"换一换" forState:UIControlStateNormal];
    [refreshBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:5];
    [refreshBtn addTarget:self action:@selector(refreshAction) forControlEvents:UIControlEventTouchUpInside];
    
    [refreshBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(closeBtn.mas_centerY);
        make.right.equalTo(iconImgView.mas_right).offset(-10);
        make.width.equalTo(@(80));
        make.height.equalTo(@(40));
    }];
    
    
    UILabel *titleLabel = UILabel.new;
    titleLabel.text = @"缘分推荐";
    titleLabel.textColor = [UIColor whiteColor];
    titleLabel.font = GCFont_Bold(30);
    titleLabel.textAlignment = NSTextAlignmentCenter;
    [iconImgView addSubview:titleLabel];
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(iconImgView.mas_top).offset(0+addTopH);
        make.centerX.equalTo(iconImgView.mas_centerX);
        make.height.equalTo(@(40));
    }];
    
    UIImageView *leftLineImg = UIImageView.new;
    leftLineImg.image = [GCModuleService imageNamed:@"alert_left_line"];
    [iconImgView addSubview:leftLineImg];
    
    [leftLineImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(titleLabel.mas_centerY);
        make.right.equalTo(titleLabel.mas_left).offset(-20);
        make.height.equalTo(@(5));
        make.width.equalTo(@(84));
    }];
    
    UIImageView *rightLineImg = UIImageView.new;
    rightLineImg.image = [GCModuleService imageNamed:@"alert_right_line"];
    [iconImgView addSubview:rightLineImg];
    
    [rightLineImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(titleLabel.mas_centerY);
        make.left.equalTo(titleLabel.mas_right).offset(20);
        make.height.equalTo(@(5));
        make.width.equalTo(@(84));
    }];
    
    // 匹配度
    [iconImgView addSubview:self.matchLabel];
    [self.matchLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLabel.mas_bottom).offset(5);
        make.left.equalTo(iconImgView.mas_left);
        make.right.equalTo(iconImgView.mas_right);
        make.height.equalTo(@(16));
    }];
    
    [iconImgView addSubview:self.desLabel];
    [self.desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.matchLabel.mas_bottom).offset(5);
        make.left.equalTo(iconImgView.mas_left);
        make.right.equalTo(iconImgView.mas_right);
        make.height.equalTo(@(16));
    }];
    
    
    // 头像
    [self.container addSubview:self.portraitImg];
    [self.portraitImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(iconImgView.mas_bottom);
        make.left.equalTo(iconImgView.mas_left);
        make.right.equalTo(iconImgView.mas_right);
        make.bottom.equalTo(self.container.mas_bottom);
    }];
    
    // 视频播放
    [self.container addSubview:self.playerView];
    [self.playerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.portraitImg);
    }];
    
    // 底部
    [self.container addSubview:self.bottomLabel];
    [self.bottomLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.container.mas_bottom).offset(-15);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.equalTo(@(218));
        make.height.equalTo(@(13));
    }];
    
    
   
    UIView *leftCallView = [self callView:0];
    [self.container addSubview:leftCallView];
    CGFloat viewWidth = leftCallView.frame.size.width;
    CGFloat viewHeight = leftCallView.frame.size.height;
    [leftCallView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.bottomLabel.mas_top).offset(-10);
        make.right.equalTo(self.container.mas_centerX).offset(-15);
        make.height.equalTo(@(viewHeight));
        make.width.equalTo(@(viewWidth));
    }];
    
    UIView *rightCallView = [self callView:1];
    
    //CGFloat viewWidth = rightCallView.frame.size.width;
    //CGFloat  viewHeight = rightCallView.frame.size.height;
    [self.container addSubview:rightCallView];
    
    [rightCallView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.bottomLabel.mas_top).offset(-10);
        make.left.equalTo(self.container.mas_centerX).offset(15);
        make.height.equalTo(@(viewHeight));
        make.width.equalTo(@(viewWidth));
    }];
    
    
   // [self startMp3Player];
}


- (void)setVideoUserModel:(GCVideoRecUserModel *)videoUserModel
{
    _videoUserModel = videoUserModel;
    _hasVideo = (_videoUserModel.videoUrl && _videoUserModel.videoUrl.length);
    
    if(_hasVideo){
        self.playerView.hidden = NO;
        self.portraitImg.hidden = YES;
    }else{
        self.playerView.hidden = YES;
        self.portraitImg.hidden = NO;
    }
    [self updateAlertInfo];
    [self playVideo];
    
    
}

- (void)updateAlertInfo
{
    int number = [NSString gc_getRandomNumber:91 to:98];
    self.matchLabel.text = [NSString stringWithFormat:@"匹配度%@%%",@(number)];
    [self.portraitImg sd_setImageWithURL:[NSURL URLWithString:_videoUserModel.icon ?: @""]];
    
    
   // [self.portraitImg sd_setImageWithURL:[NSURL URLWithString:MWCache.user.avatar]];
}



#pragma mark - getter

- (UIView *)container
{
    if(!_container){
        _container = UIView.new;
        _container.backgroundColor = [UIColor whiteColor];
        _container.layer.cornerRadius = 21;
        _container.clipsToBounds = YES;
    }
    return _container;
}

- (UILabel *)matchLabel
{
    if(!_matchLabel){
        _matchLabel = UILabel.new;
        _matchLabel.textColor = [UIColor whiteColor];
        _matchLabel.font = GCFont_Bold(16);
        _matchLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _matchLabel;
}

- (UILabel *)desLabel
{
    if(!_desLabel){
        _desLabel = UILabel.new;
        _desLabel.font =  GCFont_Bold(16);
        _desLabel.textColor = UIColor.whiteColor;
        _desLabel.textAlignment = NSTextAlignmentCenter;
        _desLabel.text = @"美女向你发出视频“约会”邀请";
        
    }
    return _desLabel;
}

- (UIImageView *)portraitImg
{
    if(!_portraitImg){
        _portraitImg = UIImageView.new;
        _portraitImg.contentMode = UIViewContentModeScaleAspectFill;
        _portraitImg.userInteractionEnabled = YES;
        _portraitImg.clipsToBounds = YES;
    }
    return _portraitImg;
}


- (UIImageView *)bottomLabel
{
    if(!_bottomLabel){
        _bottomLabel = UIImageView.new;
        _bottomLabel.image = [GCModuleService imageNamed:@"alert_recvideo_des"];
    }
    return _bottomLabel;
}

- (AFPlayerView *)playerView
{
    if(!_playerView){
        // 播放器
        _playerView = [AFPlayerView playerViewWithSharePlayer:YES];
        _playerView.userInteractionEnabled = YES;
       // _playerView.layer.cornerRadius = 6;
      //  [self addSubview:_playerView];
    }
    return _playerView;
}

- (AFBrowserVideoItem *)videoItem:(NSString *)videoUrl coverUrl:(NSString *)coverUrl {

    AFBrowserVideoItem * videoItem = [AFBrowserVideoItem itemWithVideo:videoUrl coverImage:coverUrl duration:0 width:0 height:0];
    videoItem.loop = YES;
    videoItem.videoControlEnable = NO;
    videoItem.playBtnEnable = YES;
    videoItem.backgroundColor = UIColor.blackColor;
    videoItem.videoControlEnable = NO;
    videoItem.playBtnEnable = YES;
    videoItem.backgroundColor = UIColor.blackColor;
    videoItem.muteOption = AFPlayerMuteOptionNever;
    videoItem.coverContentMode = UIViewContentModeScaleAspectFill;
    //_videoItem.videoContentScale = 1;
    videoItem.videoGravity = AVLayerVideoGravityResizeAspectFill;
    return videoItem;
}



- (UIView *)callView:(NSInteger)index
{
    NSString *title = nil;
    NSString *des = nil;
    NSArray *colors = nil;
    if(index == 0){
        title = @"直接撩她";
        des = @"开启摄像头监听";
        colors = @[[UIColor colorWithHexString:@"f089e5"],[UIColor colorWithHexString:@"f56285"]];
    }else{
        title = @"偷偷看她";
        des = @"关闭摄像头监听";
        //232 96 161
        colors = @[[UIColor colorWithRed:232/255.0f green:96/255.0f blue:161/255.0f alpha:1.0f],[UIColor colorWithRed:192/255.0f green:99/255.0f blue:205/255.0f alpha:1.0f]];
    }
    
    UIView *view = UIView.new;
    CGFloat spaceY = 5;
    CGFloat titleH = 18;
    CGFloat desH = 14;
    CGFloat viewH = titleH + desH + 3*spaceY;
    CGFloat viewWidth = 140;
    view.frame = CGRectMake(0, 0, viewWidth, viewH);
    view.layer.cornerRadius = viewH/2.0f;
    
    UILabel *titleLabel = UILabel.new;
    titleLabel.font = GCFont_Bold(18);
    titleLabel.textColor = UIColor.whiteColor;
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.text = title;
    [view addSubview:titleLabel];
    
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view.mas_top).offset(spaceY);
        make.centerX.equalTo(view.mas_centerX);
        make.height.equalTo(@(titleH));
        make.width.equalTo(@(viewWidth));
    }];
    
    UILabel *desLabel = UILabel.new;
    desLabel.font = GCFont_Regular(14);
    desLabel.textColor = UIColor.whiteColor;
    desLabel.textAlignment = NSTextAlignmentCenter;
    desLabel.text = des;
    [view addSubview:desLabel];
    
    [desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLabel.mas_bottom).offset(spaceY);
        make.centerX.equalTo(view.mas_centerX);
        make.height.equalTo(@(desH));
        make.width.equalTo(@(viewWidth));
    }];
    
    [view setupGradientViewLeftRightWithColors:colors];
    
    view.tag = 99999+index;
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(callAction:)];
    [view addGestureRecognizer:tap];

    return view;
    
}

#pragma mark actions

- (void)callAction:(UITapGestureRecognizer *)tap
{
    NSInteger index = tap.view.tag -99999;
    
    if(index == 0){
       // [self startVideoCall]
        [self startVideoCall:GCRtcEntranceVideoRecommend];
    }else{
       // 偷偷看她
        [self startVideoCall:GCRtcEntranceVideoRecommendSecretly];
    }
   
}


- (void)closeAction
{
    [self disMiss];
}



- (void)refreshAction
{
    [[[[GCApi.new makeDataClass:GCVideoRecUserModel.class] makeHudOption:MWProgressHudOptionOnlyMessage] makeDidSuccessHandler:^(MWResponseModel *response) {
        if(!response.isSuccess){
            return;
        }
        GCVideoRecUserModel * model = (GCVideoRecUserModel *)response.data;
        self.videoUserModel = model;
        
    }] getFateRecommendQuery];
}

#pragma mark - 视频播放
- (void)playerMedia
{
    if(_hasVideo){
        [self playVideo];
    }else{
        [self startMp3Player];
    }
}

- (void)stopMedia
{
    if(_hasVideo){
        if(!self.playerView.hidden){
            [self.playerView pause];
        }
    }else{
        [MWAudioPlayer stop];
        [MWAlerter hideAlerterId:GCAlerterId_RecommendVideo];
    }
    
    
}


- (void)playVideo
{
    
    NSString *videoUrl = _videoUserModel.videoUrl;
    NSString *videoPic = _videoUserModel.videoPic;
    
    AFBrowserVideoItem *item = [self videoItem:videoUrl coverUrl:videoPic];
    [self.playerView playVideoItem:item completion:^(NSError *error) {
        
    }];
}

#pragma mark - 音频相关
- (void)startMp3Player
{
    NSURL * url =  [NSBundle.mainBundle URLForResource:@"rtc_recommend.mp3" withExtension:nil];
    
    MWAudioItem *audioItem = [MWAudioItem itemWithUrl:url.absoluteString duration:43.0f];
    audioItem.loopsPlayer = YES;
    [MWAudioPlayer playAudioItem:audioItem completion:^(NSError *error) {
        
    }];
}

- (void)startVideoCall:(GCRtcEntrance)entrance
{
    
    int64_t remoteId = GCRtcModuleService.remoteId;
    
    // 如果当前会话就是正在通话的对象，直接弹出
    if(remoteId == _videoUserModel.userID){
        [GCRtcModuleService startCallWithType:GCCallTypeVideo remoteUserId:remoteId entrance:(entrance) rtcInfo:nil completion:nil];
        return;
    }
    GCUserModel *user = MWCache.user;
    // 被封禁提示
    if (user.isBanned) {
        MWToast.showMsg(GCKey_BannedTip);
        return;
    }

    
    [self stopMedia];
    
    [GCRtcModuleService startCallWithType:(GCCallTypeVideo) remoteUserId:self.videoUserModel.userID entrance:(entrance) rtcInfo:nil completion:^(MWResponseModel *response) {
        if (response.isSuccess) {
            [MWAlerter hideAlerterId:GCAlerterId_RecommendVideo];
        }
    }];
    
    
}


- (void)disMiss
{
    [self stopMedia];
    [MWAlerter hideAlerterId:GCAlerterId_RecommendVideo];
}

@end
