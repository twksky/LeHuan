//
//  QX9_GCExampleVideoShowAlertView_MY7.m
//  GCMine
//
//  Created by Apple on 2023/6/2.
//

#import "QX9_GCExampleVideoShowAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFBrowser/AFPlayerView.h>
#import "AFBrowserItem.h"


@interface QX9_GCExampleVideoShowAlertView_MY7 ()

/** 播放器 */
@property (nonatomic, strong) AFPlayerView      *playerView;

@property (nonatomic, strong) UIImageView *coverImgView;

@end

@implementation QX9_GCExampleVideoShowAlertView_MY7

- (instancetype)init
{
    self = [super init];
    if(self){
        self.frame = CGRectMake(0, 0, Screen_W, Screen_H);
        self.backgroundColor = [UIColor clearColor];
        [self setupView];
    }
    return self;
}


- (void)setupView
{
    [self addSubview:self.playerView];
    [self addSubview:self.coverImgView];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(disMiss)];
    
    [self addGestureRecognizer:tap];
    
    CGFloat playerViewH = Screen_H/2.0f;
    CGFloat playerViewW = (playerViewH*9.0f)/16.0f;
    
    [self.playerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.mas_centerY);
        make.centerX.equalTo(self.mas_centerX);
        make.height.equalTo(@(playerViewH));
        make.width.equalTo(@(playerViewW));
    }];
    
    [self.coverImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.playerView);
    }];
    
    
}

- (AFPlayerView *)playerView
{
    if(!_playerView){
        // 播放器
        _playerView = [AFPlayerView playerViewWithSharePlayer:YES];
        _playerView.userInteractionEnabled = YES;
        _playerView.layer.cornerRadius = 6;
      //  [self addSubview:_playerView];
    }
    return _playerView;
}


/** headerImg */
-(UIImageView *)coverImgView{
    if (!_coverImgView) {
        _coverImgView = [UIImageView new];
       // CGFloat headerImgHeight = 70;
        GCViewRadius(_coverImgView, 6);
        _coverImgView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _coverImgView;
}

- (void)playWithVideoUrl:(NSString *)videoUrl coverUrl:(NSString *)coverUrl
{
    self.coverImgView.hidden = YES;
    AFBrowserVideoItem *item = [self videoItem:videoUrl coverUrl:coverUrl];
    
    [self.playerView playVideoItem:item completion:^(NSError *error) {
        
    }];
    

    
}

- (void)showPic:(NSString *)url
{
    self.playerView.hidden = YES;
    [self.coverImgView sd_setImageWithURL:[NSURL URLWithString:[url gc_imageUrlWithQuality:100]] placeholderImage:nil completed:nil];
}

- (AFBrowserVideoItem *)videoItem:(NSString *)videoUrl coverUrl:(NSString *)coverUrl {

    AFBrowserVideoItem * videoItem = [AFBrowserVideoItem itemWithVideo:videoUrl coverImage:coverUrl duration:0 width:0 height:0];
    videoItem.loop = NO;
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

#pragma mark - action

- (void)disMiss
{
    if(!self.playerView.hidden){
        [self.playerView pause];
    }
   
    if(self.cancelHandler) self.cancelHandler();
}

+ (void)showExmpleVideo:(NSString *)url pic:(NSString *)pic
{
    QX9_GCExampleVideoShowAlertView_MY7 *contentView = [[QX9_GCExampleVideoShowAlertView_MY7 alloc] init];
    [contentView playWithVideoUrl:url coverUrl:pic];
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:contentView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:NO];
    [maker style].cornerRadius = 0;

    MWAlerter *alerter = [MWAlerter alertMaker:maker];
    WeakSelf(alerter);
    contentView.cancelHandler = ^{
        [weakalerter hide];
    };
    
}

+ (void)showExmplePic:(NSString *)pic
{
    QX9_GCExampleVideoShowAlertView_MY7 *contentView = [[QX9_GCExampleVideoShowAlertView_MY7 alloc] init];
    [contentView showPic:pic];
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:contentView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:NO];
    [maker style].cornerRadius = 0;

    MWAlerter *alerter = [MWAlerter alertMaker:maker];
    WeakSelf(alerter);
    contentView.cancelHandler = ^{
        [weakalerter hide];
    };
    
}

@end
