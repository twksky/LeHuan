//
//  GCReportReasonListModel.h
//  AFBrowser
//
//  Created by pst on 2022/2/21.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface GCReportReasonListItemModel : NSObject
/** 举报原因 */
@property (nonatomic, strong) NSString *name;
/** 举报id */
@property (nonatomic, assign) int64_t reasonId;
@end

@interface GCReportReasonListModel : NSObject
// 列表
@property (nonatomic, strong) NSMutableArray<GCReportReasonListItemModel *> *items;
@end

NS_ASSUME_NONNULL_END
