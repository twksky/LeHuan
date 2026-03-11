//
//  GCHistoryListModel.h
//  AFBrowser
//
//  Created by pst on 2022/2/23.
//
//  访问记录model
#import <Foundation/Foundation.h>
#import <GCPublic/GCDataSource.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHistoryListItemModel_MY7 : NSObject
/** 用户信息 */
@property (nonatomic, strong) GCUserModel *user;
/** 访问时间*/
@property (nonatomic, assign) int64_t createTime;

@end

@interface QX9_GCHistoryListModel_MY7 : NSObject
// 列表
@property (nonatomic, strong) NSMutableArray<QX9_GCHistoryListItemModel_MY7 *> *items;
/** 下一页 */
@property (nonatomic, assign) BOOL hasNext;
/** 偏移量*/
@property (nonatomic, assign) int64_t nextPos;
/** 总人数 */
@property (nonatomic, assign) int64_t total;

@end

NS_ASSUME_NONNULL_END
