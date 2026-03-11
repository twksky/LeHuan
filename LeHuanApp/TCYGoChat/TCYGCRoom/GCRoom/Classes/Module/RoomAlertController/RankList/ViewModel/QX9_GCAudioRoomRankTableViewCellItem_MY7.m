//
//  GCAudioRoomRankTableViewCellItem.m
//  Pods
//
//  Created by HuanZheng on 2022/4/6.
//

#import "QX9_GCAudioRoomRankTableViewCellItem_MY7.h"

@implementation QX9_GCAudioRoomRankTableViewCellItem_MY7

/// 设置显示的value
- (void)setupValue:(NSInteger)value {
    if (value < 10000 && value >= 0) {
        _value = @(value).stringValue;
    } else if (value >= 10000) {
        NSInteger i = value / 10000;
        NSInteger j = value / 1000 % 10;
        if (j == 0) {
            _value = [NSString stringWithFormat:@"%ld万", i];
        } else {
            _value = [NSString stringWithFormat:@"%ld.%ld万", i, j];
        }
    }
}

@end
