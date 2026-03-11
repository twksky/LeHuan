//
//  GCUserInfoHeaderScrollCell.m
//  GCMine
//
//  Created by HuanZheng on 2022/7/8.
//

#import "QX9_GCUserInfoHeaderScrollCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFBrowser/AFPlayerView.h>
#import <AFBrowser/AFBrowserItem.h>
#import "TCYGCVideoRecommendModel.h"


@interface QX9_GCUserInfoHeaderScrollCell_MY7()<AFPlayerViewDelegate>
//图片显示
@property (nonatomic, strong) UIImageView *imgView;
//视频播放器
@property (nonatomic, strong) AFPlayerView *videoPlayer;
@property (nonatomic, strong) GCRecommendVideoInfo *videoInfo;
@end

@implementation QX9_GCUserInfoHeaderScrollCell_MY7






- (void)dealloc
{
    
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self.contentView addSubview:self.videoPlayer];
        [self.videoPlayer mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
        [self.contentView addSubview:self.imgView];
        [self.imgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return self;
}

/// 刷新cell数据
- (void)reloadCellWithImgUrl:(NSString *_Nullable)imgUrl videoInfo:(GCRecommendVideoInfo *_Nullable)videoInfo {
    if (videoInfo.url.length) {
        //todo 改为视频
        _videoInfo = videoInfo;
        self.imgView.hidden = YES;
        self.videoPlayer.hidden = NO;
        
       
        
    } else {
        [self.imgView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(imgUrl)] placeholderImage:PlaceholderImage_Default];
        self.imgView.hidden = NO;
        self.videoPlayer.hidden = YES;
    }
}

/// 开始播放
- (void)startVideoPlayer {
    //self.videoPlayer.item.videoGravity = AVLayerVideoGravityResizeAspectFill;
    if(_videoInfo){
        
        [self.videoPlayer playVideoItem:_videoInfo.browserItem completion:nil];
    }
    
}


- (void)stopVideo
{
    [self.videoPlayer stop];
}

/// 暂停播放
- (void)pauseVideoPlayer {
    [self.videoPlayer pause];
}

#pragma mark - Getter

- (UIImageView *)imgView {
    if (!_imgView) {
        _imgView = [[UIImageView alloc] init];
        _imgView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _imgView;
}

- (AFPlayerView *)videoPlayer {
    if (!_videoPlayer) {
        // 共享播放器，不然循环滚动会闪退
        _videoPlayer = [AFPlayerView playerViewWithSharePlayer:YES];
       // _videoPlayer.delegate = self;
        _videoPlayer.userInteractionEnabled = NO;
        _videoPlayer.playerId = GCPlayerId_UserInfoVideoReocommend;
        
        [GoChat.downloadService preloadingVideo:_videoInfo.url];
       // [_videoPlayer prepareVideoItem:_videoInfo.browserItem active:NO];
    }
    return _videoPlayer;
}

#pragma mark - AFPlayerViewDelegate

/// 更新状态
- (void)playerView:(AFPlayerView *)playerView updatePlayerStatus:(AFPlayerStatus)status
{
    
}

@end
