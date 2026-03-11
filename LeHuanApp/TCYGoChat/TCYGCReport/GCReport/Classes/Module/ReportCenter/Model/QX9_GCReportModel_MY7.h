//
//  GCReportModel.h
//  GCReport
//
//  Created by alfie on 2022/8/2.
//
//  举报中心模型

#import <Foundation/Foundation.h>

/// 举报状态
typedef NS_ENUM(NSUInteger, GCReportStatus) {
    GCReportStatusReview = 1, ///< 未处理
    GCReportStatusDone   = 11, ///< 已处理
};

@class AFBrowserItem, QX9_GCReportModel_MY7;

@interface QX9_GCReportListModel_MY7 : NSObject

/** 是否有下一页 */
@property (nonatomic, assign) BOOL            hasNext;

/** 下一页pos */
@property (nonatomic, assign) int64_t         nextPos;

/** 数据 */
@property (nonatomic, strong) NSArray <QX9_GCReportModel_MY7 *> *reportRecordItem;

@end

@interface QX9_GCReportModel_MY7 : NSObject

/** 举报Id */
@property (nonatomic, assign) int64_t           reportId;

/** 举报时间 */
@property (nonatomic, assign) int64_t           createTime;

/** 是否展示红点 */
@property (nonatomic, assign) BOOL              showReddot;

/** 举报状态 */
@property (nonatomic, assign) GCReportStatus    status;

/** 举报类型描述 */
@property (nonatomic, copy) NSString            *reportReason;

/** 举报内容描述 */
@property (nonatomic, copy) NSString            *desc;

/** 举报处理结果描述 */
@property (nonatomic, copy) NSString            *dealDesc;

/** 举报对象 */
@property (nonatomic, copy) NSString            *beRreportPeople;

/** 举报图片 */
@property (nonatomic, copy) NSArray <NSString *>  *images;

/// 浏览器数据源
- (NSMutableArray <AFBrowserItem *> *)browserItems;

/// 状态描述
- (NSString *)displayStatus;

/// 举报原因富文本描述
- (NSAttributedString *)displayReportReason;

@end



