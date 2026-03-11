//
//  GCHomeHeaderTVWallView.h
//  GCHome
//
//  Created by pst on 2022/2/17.
//
//  电视墙页面（webView）
#import <UIKit/UIKit.h>

#define kHomeHeaderTVBannerH (Screen_W - 2*16)*0.19

#define kHomeHeaderTVViewH kHomeHeaderTVBannerH + 10



NS_ASSUME_NONNULL_BEGIN

/** protocol */
@protocol GCHomeHeaderTVWallViewDelegate <NSObject>

@optional

/** 是否显示电视墙 */
- (void)homeHeaderTVWallViewWithShow:(BOOL)isShow;

@end

@interface QX9_GCHomeHeaderTVWallView_MY7 : UIView

/** delegate */
@property (nonatomic, weak) id <GCHomeHeaderTVWallViewDelegate> delegate;


// 刷新电视墙weburl
-(void)reloadWebview;

-(void)startAnimation;

-(void)stopAnimation;

@end

NS_ASSUME_NONNULL_END
