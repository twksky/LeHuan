//
//  GCWithdrawCashRecordViewModel.h
//  GCMine
//
//  Created by HuanZheng on 2022/6/10.
//
// 提现记录viewModel

#import <Foundation/Foundation.h>


@class QX9_GCWithdrawalModel_MY7;

NS_ASSUME_NONNULL_BEGIN

@interface GCWithdrawCashRecordCellItem : NSObject
//订单
@property (nonatomic, copy) NSString *orderNum;
//金额
@property (nonatomic, copy) NSString *value;
//时间
@property (nonatomic, copy) NSString *time;
//是否为最后一条记录
@property (nonatomic, assign) BOOL isLast;
@end

@interface GCWithdrawCashRecordViewModel : NSObject
//提现成功数据源
@property (nonatomic, strong) NSMutableArray<GCWithdrawCashRecordCellItem *> *successDataSource;
//提现失败数据源
@property (nonatomic, strong) NSMutableArray<GCWithdrawCashRecordCellItem *> *failDataSource;
//标题名
@property (nonatomic, copy) NSString *title;
//副标题内容
@property (nonatomic, copy) NSString *subTitle;
/// 点击关闭回调
@property (nonatomic, copy) void(^closeHandler)(void);

/// 设置数据
- (void)setupDataWithModel:(QX9_GCWithdrawalModel_MY7 *)model;

/// 获取显示高度
- (CGFloat)contentHeight;

@end

NS_ASSUME_NONNULL_END
