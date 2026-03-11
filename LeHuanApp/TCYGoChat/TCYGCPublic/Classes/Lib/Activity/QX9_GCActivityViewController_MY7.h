//
//  GCActivityViewController.h
//  AFBrowser
//
//  Created by pst on 2022/3/31.
//
//  H5活动页面控制器
#import "GCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCActivityViewController_MY7 : GCBaseViewController
/* webUrl */
@property(nonatomic,strong)NSString *webUrl;
/* 当前家族群id（V1.0.1:活动需要） */
@property (nonatomic,assign) int64_t familyId;
@end

NS_ASSUME_NONNULL_END
