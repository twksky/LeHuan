//
//  GCInteractionVideoCollectionViewCell.m
//  GCInteraction
//
//  Created by alfie on 2022/7/7.
//

#import "QX9_GCInteractionVideoCollectionViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFBrowser/AFPlayerView.h>
#import <GCPublic/GCRecommendVideoModel.h>


@interface QX9_GCInteractionVideoCollectionViewCell_MY7 ()

/** 在线标签 */
@property (nonatomic, strong) UIImageView       *onlineView;

/** 播放器 */
@property (nonatomic, strong) AFPlayerView      *playerView;

/** 渐变层 */
@property (nonatomic, strong) UIImageView       *gradientView;

/** 昵称 */
@property (nonatomic, strong) UILabel           *nicknameLb;

/** 年龄 */
@property (nonatomic, strong) UILabel           *ageLb;

/** 数据源 */
@property (nonatomic, strong) GCRecommendVideoModel *data;

@end

@implementation QX9_GCInteractionVideoCollectionViewCell_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        
        [self roundCornerRadius:10 borderWidth:0 borderColor:nil];
        
        // 播放器
        _playerView = [AFPlayerView playerViewWithSharePlayer:YES];
        _playerView.userInteractionEnabled = NO;
        [self.contentView addSubview:_playerView];
        
        // 渐变遮罩
        _gradientView = UIImageView.new;
        _gradientView.image = [GCInteractionModuleService imageNamed:@"interaction_video_gradient"];
        [self.contentView addSubview:_gradientView];

        // 在线
        _onlineView = UIImageView.new;
        _onlineView.image = [GCInteractionModuleService imageNamed:@"interaction_video_online"];
        [self.contentView addSubview:_onlineView];
        
        // 昵称
        _nicknameLb = [[[UILabel.new makeTextColor:UIColor.whiteColor] makeFont:GCFont_Regular(12)] makeNumberOfLines:0];
        [self.contentView addSubview:_nicknameLb];
        
        // 年龄
        _ageLb = [[[UILabel.new makeTextColor:[UIColor.whiteColor colorWithAlphaComponent:0.8]] makeFont:GCFont_Regular(11)] makeAlignment:(NSTextAlignmentRight)];
        [self.contentView addSubview:_ageLb];
        
        // 布局
        [_playerView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.edges.offset(0);
        }];
        
        [_onlineView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.top.offset(10);
            make.width.offset(36);
            make.height.offset(18);
        }];
        
        [_gradientView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.bottom.offset(0);
            make.height.offset(75);
        }];
        
        [_nicknameLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(10);
            make.bottom.offset(-10);
            make.right.offset(-50);
        }];
        
        [_ageLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.right.bottom.offset(-10);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachData:(GCRecommendVideoModel *)data atIndexPath:(NSIndexPath *)indexPath {
    self.data = data;
    data.video.browserItem.weakUserInfo = data.user.nickname;
    [GoChat.downloadService preloadingVideo:self.data.video.url];
    [self.playerView prepareVideoItem:data.video.browserItem active:NO];
    self.nicknameLb.text = data.user.nickname;
    self.ageLb.text = data.age;
}


#pragma mark - 播放视频
- (void)playVideo:(void(^)(NSError *error))completion  {
    self.data.video.browserItem.loop = NO;
    [self.playerView playVideoItem:self.data.video.browserItem completion:completion];
}


#pragma mark - 暂停视频
- (void)pauseVideo {
    [self.playerView pause];
}


@end
