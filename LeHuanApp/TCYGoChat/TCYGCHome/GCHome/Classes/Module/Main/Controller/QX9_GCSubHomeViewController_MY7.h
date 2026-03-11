//
//  GCSubHomeViewController.h
//  GCHome
//
//  Created by pst on 2022/2/10.
//
//  首页（推荐、附近）子控制器
#import "GCBaseViewController.h"
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCApi+Home.h>



static NSString * const GCNotification_HomePageClientToTop = @"GCNotification_HomePageClientToTop";

NS_ASSUME_NONNULL_BEGIN


@interface QX9_GCSubHomeViewController_MY7 : GCBaseViewController<AFPageClientChildViewControllerDelegate>


- (id)init __attribute__((unavailable("init not available, call shareInstance instead")));
- (id)new __attribute__((unavailable("new not available, call shareInstance instead")));
/**
 *  自定义初始化
 */
- (instancetype)initWithType:(GCHomeIndexType)type;

// 刷新列表数据
-(void)reloadListDataWithType:(GCHomeIndexType)type;

// 点击pageClient，停止播放
-(void)didPageClientWithStopPlay;

// 点击pageClient
-(void)didPageClientWithType:(GCHomeIndexType)type;

/** 空数据页面点击设置搜索条件*/
@property (nonatomic, copy) void(^didFilterActionHandle)(GCHomeIndexType type);


- (void)pauseVideo;

- (void)playVideo;


@end

NS_ASSUME_NONNULL_END
