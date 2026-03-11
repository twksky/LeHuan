//
//  GCMapSearchViewController.h
//  AFBrowser
//
//  Created by Apple on 2023/4/26.
//

#import "GCBaseViewController.h"



NS_ASSUME_NONNULL_BEGIN


@class QX9_GCSearchLoactionModel_MY7;

@interface QX9_GCMapSearchViewController_MY7 : GCBaseViewController


@property (nonatomic, copy) void(^selectLocationBlock)(QX9_GCSearchLoactionModel_MY7 *location);

@end

NS_ASSUME_NONNULL_END
