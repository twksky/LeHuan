//
//  GCWithdrawCashRecordViewModel.m
//  GCMine
//
//  Created by HuanZheng on 2022/6/10.
//

#import "TCYGCWithdrawCashRecordViewModel.h"
#import "QX9_GCPointRecordModel_MY7.h"
#import "NSString+Extension.h"
#import "NSDate+Extension.h"

@implementation TCYGCWithdrawCashRecordViewModel

- (void)setupDataWithModel:(QX9_GCWithdrawalModel_MY7 *)model {
    if (model.way == GCWithdrawTypeAliPay) {
        self.title = @"已兑换至支付宝";
        self.subTitle = model.account;
    } else if (model.way == GCWithdrawTypeWX) {
        self.title = @"已兑换至微信";
        self.subTitle = model.account;
    } else if (model.way == GCWithdrawTypeBankCard) {
        self.title = @"已兑换至银行卡";
        self.subTitle = [NSString gc_formatBankCardNum:model.account desensitization:YES];
    }
    if (model.detail) {
        NSMutableArray *successItems = [NSMutableArray array];
        GCWithdrawCashRecordCellItem *item = [[GCWithdrawCashRecordCellItem alloc] init];
        item.orderNum = model.detail.orderNo;
        item.value = model.detail.price;
        item.time = [NSDate stringYMDHMSFromTimeInterval:model.detail.finished];
        item.isLast = YES;
        [successItems addObject:item];
        self.successDataSource = successItems;
    }
}

/// 获取显示高度
- (CGFloat)contentHeight {
    CGFloat maxHeight = 448;
    CGFloat minHeight = 209;
    CGFloat contentHeight = minHeight;
    if (self.successDataSource.count && self.failDataSource.count == 0) {
        contentHeight = MIN((((self.successDataSource.count-1) * 56) + minHeight) , maxHeight);
    } else if (self.successDataSource.count && self.failDataSource.count) {
        CGFloat sHeight = (self.successDataSource.count-1) * 56;
        CGFloat fHeight = 70 + self.failDataSource.count * 56;
        contentHeight = MIN((sHeight+fHeight+minHeight), maxHeight);
    } else if (self.successDataSource.count == 0 && self.failDataSource.count) {
        contentHeight = MIN((((self.failDataSource.count-1) * 56) + minHeight) , maxHeight);
    }
    return contentHeight;
}

@end

@implementation GCWithdrawCashRecordCellItem


@end
