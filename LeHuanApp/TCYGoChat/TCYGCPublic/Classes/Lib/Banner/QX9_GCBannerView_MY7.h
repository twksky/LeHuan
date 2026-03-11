//
//  GCBannerView.h
//  AFBrowser
//
//  Created by Yufei on 2022/3/3.
//
// banner

#import <UIKit/UIKit.h>
#if __has_include(<GCPublic/GCBannerListModel.h>)
#import <GCPublic/GCBannerListModel.h>
#else
#import "GCBannerListModel.h"
#endif
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCBannerView_MY7 : UIView

/// 数据
@property (nonatomic, strong) GCBannerListModel * model;

/// 点击响应
@property (nonatomic, copy) void(^bannerClickBlk)(NSInteger index,GCBannerItem * item);

@end

NS_ASSUME_NONNULL_END
