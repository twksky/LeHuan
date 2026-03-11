//
//  GCPersonalMomentViewController.h
//  GCMoment
//
//  Created by 桓征 on 2022/1/12.
//
//  个人主页动态 控制器

#import "LHBaseTableViewController.h"

@class TAUserModel;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCPersonalMomentViewController_MY7 : LHBaseTableViewController
//用户信息
@property (nonatomic, strong) TAUserModel *owner;
@end

NS_ASSUME_NONNULL_END
