//
//  GCBlackUserListModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/29.
//
// 黑名单列表数据模型

#import <Foundation/Foundation.h>
#import <GCPublic/GCUserModel.h>

@class GCBlackUserItem;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCBlackUserListModel_MY7 : NSObject

/// 黑名单数组
@property (nonatomic, strong) NSArray <GCBlackUserItem *> * items;
/// 是否还有下一页
@property (nonatomic, assign) BOOL hasNext;
/// 下一页位置
@property (nonatomic, assign) int64_t nextPos;

@end

@interface TCYGCBlackUserItem : NSObject

@property (nonatomic, strong) GCUserModel * user;
@property (nonatomic, assign) int64_t blockTime;

@end

NS_ASSUME_NONNULL_END
