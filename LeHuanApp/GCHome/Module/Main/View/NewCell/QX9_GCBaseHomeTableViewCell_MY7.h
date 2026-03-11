//
//  QX9_GCBaseHomeTableViewCell_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/5/30.
//

#import <UIKit/UIKit.h>


#import "AFBrowserItem.h"
#import <AFBrowser/AFPlayerView.h>
#import "QX9_GCHomeListItemGreetView_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCBaseHomeTableViewCell_MY7 : UITableViewCell


@property (nonatomic, strong)UIView *bgView;

/** 头像 */
@property (nonatomic, strong) UIImageView *headerImg;

@property (nonatomic ,strong)UIImageView *dressUpImgView;

@property (nonatomic, strong)UIImageView *onlineImg;
//新人标识
//@property (nonatomic, strong) UIButton *ntypeBtn;

@property (nonatomic,strong)GCHomeListItemModel *item;



@property (nonatomic,copy) void (^greetHandler)(GCHomeListItemModel *item);

/** 播放器 */
@property (nonatomic, strong) AFPlayerView      *playerView;

// 播放视频数据
@property (nonatomic, strong) AFBrowserVideoItem *videoItem;

/** 打招呼 */
@property (nonatomic, strong) QX9_GCHomeListItemGreetView_MY7 *greetView;

@property (nonatomic ,strong) UIView *bottomLine;

// 更新数据
-(void)updateWithType:(GCHomeIndexType)type model:(GCHomeListItemModel *)model;


+ (CGFloat)imgTopY;


+ (CGFloat)normalImgH;

- (void)configSubviews;


- (void)playVideo:(void(^)(NSError *error))completion;

- (void)pauseVideo;


@end

NS_ASSUME_NONNULL_END
