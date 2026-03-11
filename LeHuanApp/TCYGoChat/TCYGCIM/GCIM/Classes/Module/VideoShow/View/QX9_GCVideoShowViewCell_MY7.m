//
//  QX9_GCVideoShowViewCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/7/5.
//

#import "QX9_GCVideoShowViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "MWCache+MemoryAndDisk.h"

#import "AFBrowserItem.h"
#import <AFBrowser/AFPlayerView.h>

@interface QX9_GCVideoShowViewCell_MY7 ()

@property (nonatomic, strong)UIView *topInfoView;

@property (nonatomic, strong)UIView *bottomView;

@property (nonatomic, strong)UIImageView *headImg;

@property (nonatomic, strong)UILabel *nameLabel;

@property (nonatomic, strong)UIImageView *onlineImg;

@property (nonatomic, strong)UIImageView *moneyIconView;

@property (nonatomic, strong)UILabel *moneyLabel;

@property (nonatomic, strong)UIButton *closeBtn;

/** 播放器 */
@property (nonatomic, strong) AFPlayerView      *playerView;

// 播放视频数据
@property (nonatomic, strong) AFBrowserVideoItem *videoItem;

@property (nonatomic, strong)QX9_GCVideoListModel_MY7 *model;

@end

@implementation QX9_GCVideoShowViewCell_MY7


- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithReuseIdentifier:reuseIdentifier]) {
        [self initUI];
    }
    return self;
}


- (void)initUI
{
    self.backgroundColor = UIColor.blackColor;
    
    [self addSubview:self.topInfoView];
    [self addSubview:self.bottomView];
    
    CGFloat normalTopH = 80;
    CGFloat topHeight = StatusBar_H + normalTopH;
    
    [self.topInfoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mas_top);
        make.left.equalTo(self.mas_left);
        make.right.equalTo(self.mas_right);
        make.height.equalTo(@(topHeight));
    }];
    
    
    UIView *topInfoView = self.topInfoView;
    [topInfoView addSubview:self.headImg];
    
    CGFloat imgH = 50;
    
    CGFloat topOffsetY = StatusBar_H + (normalTopH-imgH)/2.0f;
    [self.headImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(topInfoView.mas_top).offset(topOffsetY);
        make.left.equalTo(topInfoView.mas_left).offset(15);
        make.height.equalTo(@(imgH));
        make.width.equalTo(@(imgH));
    }];
    

    [topInfoView addSubview:self.nameLabel];
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headImg.mas_top).offset(2);
        make.left.equalTo(self.headImg.mas_right).offset(12);
        make.height.equalTo(@(20));
    }];
    [topInfoView addSubview:self.onlineImg];

    [self.onlineImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLabel.mas_right).offset(5);
        make.centerY.equalTo(self.nameLabel.mas_centerY);
        make.width.height.equalTo(@(12));
    }];

    [topInfoView addSubview:self.moneyIconView];
    [topInfoView addSubview:self.moneyLabel];
    
    [self.moneyIconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.headImg.mas_bottom).offset(-4);
        make.left.equalTo(self.nameLabel.mas_left);
        make.width.height.equalTo(@(14));
    }];

    [self.moneyLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.moneyIconView.mas_centerY);
        make.left.equalTo(self.moneyIconView.mas_right).offset(5);
        make.height.equalTo(@(18));
    }];
    
    [topInfoView addSubview:self.closeBtn];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.headImg.mas_centerY);
        make.right.equalTo(topInfoView.mas_right).offset(-16);
        make.width.height.equalTo(@(44));
    }];
    
//
//
    CGFloat bottomH = SafeArea_H + 44;

    [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.mas_bottom);
        make.left.equalTo(self.mas_left);
        make.right.equalTo(self.mas_right);
        make.height.equalTo(@(bottomH));
    }];

    UIButton *enterBtn = UIButton.new;
    [self.bottomView addSubview:enterBtn];
   // enterBtn.layer.cornerRadius = 6.0f;
    
    [enterBtn setTitle:@"与她视频" forState:UIControlStateNormal];
    enterBtn.titleLabel.font = GCFont_Regular(14);
    [enterBtn addTarget:self action:@selector(inviteVideo) forControlEvents:UIControlEventTouchUpInside];
    enterBtn.backgroundColor = GCColor_Main;
    [enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.bottomView);
    }];
    
    [topInfoView addSubview:self.playerView];
    [self.playerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.topInfoView.mas_bottom);
        make.left.equalTo(self.mas_left);
        make.right.equalTo(self.mas_right);
        make.bottom.equalTo(self.bottomView.mas_top);
    }];
    
   // [self updateItem];
    
}


- (void)updateData:(QX9_GCVideoListModel_MY7 *)model
{
    _model = model;
    [self.headImg sd_setImageWithURL:[NSURL URLWithString:[model.icon gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_UserAvatar completed:nil];
    self.nameLabel.text = model.name;
    
    
    if(model.coin <= 0){
        self.moneyLabel.text = @"通话免费";
    }else{
        int32_t coin = (int32_t)(model.coin/100);
        
        self.moneyLabel.text = [NSString stringWithFormat:@"%@金币/分钟",@(coin)];
    }
    
}


#pragma mark- getter

- (UIView *)topInfoView
{
    if(!_topInfoView){
        _topInfoView = UIView.new;
        _topInfoView.backgroundColor = UIColor.blackColor;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(topClickActions)];
        [_topInfoView addGestureRecognizer:tap];
        
    }
    return _topInfoView;
}


- (UIView *)bottomView
{
    if(!_bottomView){
        _bottomView = UIView.new;
        _bottomView.backgroundColor = UIColor.blackColor;
    }
    return _bottomView;
}

- (UIImageView *)headImg
{
    if(!_headImg){
        _headImg = UIImageView.new;
        _headImg.layer.cornerRadius = 6.0f;
        _headImg.clipsToBounds = YES;
        _headImg.contentMode = UIViewContentModeScaleAspectFill;

    }
    return _headImg;
}

- (UIImageView *)onlineImg
{
    if(!_onlineImg){
        _onlineImg = [UIImageView new];
        _onlineImg.clipsToBounds = YES;
        _onlineImg.layer.cornerRadius = 6;
        
       // _onlineImg.hidden = YES;
        //_onlineImg.layer.borderColor = UIColor.whiteColor.CGColor;
       // _onlineImg.layer.borderWidth = 2;
        _onlineImg.backgroundColor = [UIColor colorWithHexString:@"00c6ab"];
    }
    return _onlineImg;
}

- (UILabel *)nameLabel
{
    if(!_nameLabel){
        _nameLabel = UILabel.new;
        _nameLabel.textColor = UIColor.whiteColor;
        _nameLabel.font = GCFont_Regular(16);
    }
    return _nameLabel;
}

- (UILabel *)moneyLabel
{
    if(!_moneyLabel){
        _moneyLabel = UILabel.new;
        _moneyLabel.textColor = UIColor.whiteColor;
        _moneyLabel.font =  GCFont_Regular(12);
    }
    return _moneyLabel;
}

- (UIImageView *)moneyIconView
{
    if(!_moneyIconView){
        _moneyIconView = UIImageView.new;
        _moneyIconView.image = [GCMineModuleService imageNamed:@"icon_coin_14x14"];
    }
    return _moneyIconView;
}

- (UIButton *)closeBtn
{
    if(!_closeBtn){
        _closeBtn = UIButton.new;
        [_closeBtn setImage:[GCModuleService imageNamed:@"icon_down_white"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}

- (AFPlayerView *)playerView
{
    if(!_playerView){
        // 播放器
        _playerView = [AFPlayerView playerViewWithSharePlayer:YES];
        _playerView.userInteractionEnabled = NO;
      //  [self addSubview:_playerView];
    }
    return _playerView;
}

- (AFBrowserVideoItem *)videoItem {
    
//    NSString *pic = @"https://qianxun-guangzhou.oss-cn-guangzhou.aliyuncs.com/show/5640ea1de51ccae66faacf1c7ac99376.jpeg";
//    NSString *link = @"https://qianxun-guangzhou.oss-cn-guangzhou.aliyuncs.com/show/cbda4fac48c71a5ac68d96a6becbf126.mp4";
    if (!_videoItem) {
        _videoItem = [AFBrowserVideoItem itemWithVideo:self.model.videoUrl coverImage:self.model.videoPic duration:0 width:0 height:0];
        _videoItem.loop = YES;
        _videoItem.videoControlEnable = NO;
        _videoItem.playBtnEnable = YES;
        _videoItem.backgroundColor = UIColor.blackColor;
        _videoItem.muteOption = AFPlayerMuteOptionNever;
        _videoItem.coverContentMode = UIViewContentModeScaleAspectFill;
        //_videoItem.videoContentScale = 1;
        _videoItem.videoGravity = AVLayerVideoGravityResizeAspectFill;
//        if (self.clipStyle == GCVideoClipStyleScaleAspectFill) {
//            _browserItem.videoContentScale = 1;
//        } else {
//            _browserItem.videoGravity = AVLayerVideoGravityResizeAspect;
//        }
    }
    return _videoItem;
}

#pragma mark - actions

- (void)inviteVideo
{
   // [self pauseVideo];
    if(self.videoCallHandler){
        self.videoCallHandler();
    }
}

- (void)closeAction
{
    [self pauseVideo];
    
    if(self.backHandler) self.backHandler();
}


- (void)topClickActions
{
    if(self.topHandler) self.topHandler();
}

#pragma mark -public



- (void)prepareVideo
{
    if(_playerView && self.videoItem){
        [GoChat.downloadService preloadingVideo:self.model.videoUrl];
        [_playerView prepareVideoItem:_videoItem active:NO];
    }
}

- (void)playVideo:(void(^)(NSError *error))completion  {
   
    if(_playerView && self.videoItem){
        [_playerView playVideoItem:_videoItem completion:completion];
    }
    
}

- (void)pauseVideo {
    if(_playerView){
        [_playerView pause];
    }
}

- (void)scrollViewBeginDragging {
    self.bottomView.alpha = 0.4;
}

- (void)scrollViewDidEndDragging {
    self.bottomView.alpha = 1.0;
}



@end
