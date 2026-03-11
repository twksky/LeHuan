//
//  QX9_GCUserResultTableViewCell_MY7.h
//  GCHome
//
//  Created by Apple on 2024/4/22.
//

#import <UIKit/UIKit.h>


#import "AFBrowserItem.h"
#import <AFBrowser/AFPlayerView.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserResultTableViewCell_MY7 : UITableViewCell


@property (nonatomic, strong)UIView *bgView;

/** 头像 */
@property (nonatomic, strong) UIImageView *headerImg;

@property (nonatomic ,strong)UIImageView *dressUpImgView;

@property (nonatomic, strong)UIImageView *onlineImg;


@property (nonatomic,strong)GCHomeListItemModel *item;



@property (nonatomic,copy) void (^greetHandler)(GCHomeListItemModel *item);

/** 播放器 */
@property (nonatomic, strong) AFPlayerView      *playerView;

// 播放视频数据
@property (nonatomic, strong) AFBrowserVideoItem *videoItem;



@property (nonatomic ,strong) UIView *bottomLine;

// 更新数据
-(void)updateWithModel:(GCHomeListItemModel *)model;


+ (CGFloat)imgTopY;


+ (CGFloat)normalImgH;

- (void)configSubviews;


- (void)playVideo:(void(^)(NSError *error))completion;

- (void)pauseVideo;

@end

NS_ASSUME_NONNULL_END
