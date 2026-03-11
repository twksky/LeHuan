//
//  GCHistoryNobleView.h
//  AFBrowser
//
//  Created by pst on 2022/2/23.
//
//  我看过谁 去开通贵族 view
#import <UIKit/UIKit.h>
#import "QX9_GCHistoryListModel_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHistoryNobleView_MY7 : UIView
/** 点击开通贵族回调 */
@property (nonatomic, copy) void(^didHistoryNobleActionHandle)(void);
/** 数据 */
@property (nonatomic, strong)QX9_GCHistoryListModel_MY7  *listModel;
@end

NS_ASSUME_NONNULL_END
