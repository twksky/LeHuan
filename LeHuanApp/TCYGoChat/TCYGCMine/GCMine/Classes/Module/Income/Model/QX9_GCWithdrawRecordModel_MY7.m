//
//  QX9_GCWithdrawRecordModel_MY7.m
//  GCMine
//
//  Created by Apple on 2023/6/8.
//

#import "QX9_GCWithdrawRecordModel_MY7.h"
#import "NSDate+Extension.h"

@interface QX9_GCWithdrawRecordModel_MY7 ()

@end

@implementation QX9_GCWithdrawRecordModel_MY7

- (NSString *)recordStatus
{
    switch (_status) {
        case 1:
            return @"待处理";
            break;
        case 2:
            return @"待打款";
            break;
        case 10:
            return @"打款失败";
            break;
        case 11:
            return @"已拒绝";
            break;
        case 21:
            return @"成功";
            break;
        default:
            return @"打款失败";
            break;
    }
}


- (int64_t)timestamp
{
    int64_t time = [NSDate dateStringToTimeStamp:self.createTime];
    return time;
}


- (int64_t)finishTimeStamp
{
    int64_t time = [NSDate dateStringToTimeStamp:self.finishTime];
    return time;
}

@end
