//
//  GCMomentDetailViewController.h
//  GCMoment
//
//  Created by 桓征 on 2022/1/12.
//
//  动态详情控制器

#import "LHBaseTableViewController.h"

@class QX9_GCMomentModel_MY7;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentDetailViewController_MY7 : LHOCBaseViewController
//动态内容
@property (nonatomic, strong) QX9_GCMomentModel_MY7 *moment;
//是否调起评论
@property (nonatomic, assign) BOOL activeCommentBar;

@property(nonatomic,copy)void(^DeleteComnet)(void);
@end

NS_ASSUME_NONNULL_END
