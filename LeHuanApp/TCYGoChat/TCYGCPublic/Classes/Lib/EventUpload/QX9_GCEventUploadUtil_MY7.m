//
//  GCEventUploadUtil.m
//  AFBrowser
//
//  Created by Yufei on 2022/3/14.
//

#import "QX9_GCEventUploadUtil_MY7.h"
#import "QX9_GCEventUploadModel_MY7.h"
#import <GCPublic/GCDataSource.h>

@implementation QX9_GCEventUploadUtil_MY7

/// 事件上报
/// @param event 事件
/// @param targetId 用户id
- (void)uploadEvent:(GCEventType)event targetId:(int64_t)targetId {
    
    //更新时间内的不再重复上报
    NSMutableArray <QX9_GCEventUploadModel_MY7 *> * arr = [NSMutableArray arrayWithArray:MWCache.eventUploadList];
    QX9_GCEventUploadModel_MY7 * currItem = [self getItemWithEvent:event sourceArr:arr];

    if (currItem && currItem.nextReportTime > ServerTimestamp) {
        return;
    }
    
    [[[[GCApi new] makeDataClass:[QX9_GCEventUploadModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            QX9_GCEventUploadModel_MY7 * model = response.data;
            //记录时间
            NSMutableArray <QX9_GCEventUploadModel_MY7 *> * arr = [NSMutableArray arrayWithArray:MWCache.eventUploadList];
            QX9_GCEventUploadModel_MY7 * currItem = [self getItemWithEvent:event sourceArr:arr];
            if (currItem) {
                currItem.nextReportTime = model.nextReportTime;
            } else {
                [arr addObject:model];
            }
            MWCache.eventUploadList = arr;
        }
    }] eventReportWithEvent:event targetId:targetId] ;
    
}

/// 通过类型获取缓存 对应的项
/// @param event 事件
- (QX9_GCEventUploadModel_MY7 *)getItemWithEvent:(GCEventType)event sourceArr:(NSMutableArray <QX9_GCEventUploadModel_MY7 *> *)sourceArr {

    NSPredicate * pre = [NSPredicate predicateWithFormat:@"event=%d",event];
    NSArray * result = [sourceArr filteredArrayUsingPredicate:pre];
    if (result.count) {
        return [result firstObject];
    }
    return nil;
}

@end
