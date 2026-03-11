//
//  GCCommonExpressionViewController.h
//  GCIM
//
//  Created by 轻风 on 2022/1/19.
//
//  常用语

#import "GCBaseTableViewController.h"

@class QX9_GCCommonExpressionViewController_MY7;

@protocol GCCommonExpressionViewControllerDelegate <NSObject>

/// 选中常用语
- (void)commonExpressionVc:(QX9_GCCommonExpressionViewController_MY7 *)commonExpressionVc didSelectedCommonExpression:(NSString *)commonExpression;

@end


@interface QX9_GCCommonExpressionViewController_MY7 : GCBaseTableViewController

/** 代理 */
@property (nonatomic, weak) id <GCCommonExpressionViewControllerDelegate>  delegate;

@end



