//
//  GCFriendListModel.h
//  Pods
//
//  Created by HuanZheng on 2022/1/26.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCUserModel.h>

/// 请求好友列表排序规则
typedef NS_ENUM(NSUInteger, GCReqFriendListOrderType) {
    GCReqFriendListOrderTypeNone,
    GCReqFriendListOrderTypeIntimacy, //亲密度降序
    GCReqFriendListOrderTypeChatTime, //最近聊天时间降序
};

NS_ASSUME_NONNULL_BEGIN
/// 请求接口model
@interface QX9_GCReqFriendListModel_MY7 : NSObject
//排序规则
@property (nonatomic, assign) GCReqFriendListOrderType orderBy;
//请求数据起始位置
@property (nonatomic, assign) int64_t pos;
//页面大小
@property (nonatomic, assign) int64_t size;
@end

@interface QX9_GCFriendModel_MY7 : NSObject
//用户信息
@property (nonatomic, strong) GCUserModel *user;
//亲密度
@property (nonatomic, assign) int64_t intimacy;

// 亲密度等级
@property (nonatomic, assign) int32_t level;


//是否为好友关系
@property (nonatomic, assign) BOOL isFriend;
@end

/// 好友列表
@interface QX9_GCFriendListModel_MY7 : NSObject
//是否还有数据
@property (nonatomic, assign) BOOL hasNext;
//下个请求pos
@property (nonatomic, assign) int64_t nextPos;
//用户列表
@property (nonatomic, copy) NSArray<QX9_GCFriendModel_MY7 *> *items;

@end

NS_ASSUME_NONNULL_END
