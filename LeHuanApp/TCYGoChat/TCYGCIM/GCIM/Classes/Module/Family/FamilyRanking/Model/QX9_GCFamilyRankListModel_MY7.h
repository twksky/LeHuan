//
//  GCFamilyRankListModel.h
//  Pods
//
//  Created by HuanZheng on 2022/3/5.
//
// 家族排行榜相关model

#import <Foundation/Foundation.h>
#import <GCPublic/GCUserModel.h>

/// 榜单类型
typedef NS_ENUM(NSUInteger, GCFamilyRankListType) {
    GCFamilyRankListTypeNone,
    GCFamilyRankListTypeWealth = 1,
    GCFamilyRankListTypeCharm = 2,
};

NS_ASSUME_NONNULL_BEGIN

/// 请求模型
@interface QX9_GCReqFamilyRankListModel_MY7 : NSObject
@property (nonatomic, assign) int64_t pos;
@property (nonatomic, assign) int64_t size;
//家族id
@property (nonatomic, assign) int64_t familyId;
//榜单类型
@property (nonatomic, assign) GCFamilyRankListType rt;
@end

@interface QX9_GCFamilyRankModel_MY7 : NSObject
//用户信息
@property (nonatomic, strong) GCUserModel *user;
//指数
@property (nonatomic, assign) int64_t indicators;
@end

@interface QX9_GCFamilyRankListModel_MY7 : NSObject
//是否还有数据
@property (nonatomic, assign) BOOL hasNext;
//下个请求pos
@property (nonatomic, assign) int64_t nextPos;
//用户列表
@property (nonatomic, copy) NSArray<QX9_GCFamilyRankModel_MY7 *> *items;
@end

NS_ASSUME_NONNULL_END
