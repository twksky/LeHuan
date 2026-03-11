//
//  GCChatSquareModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/9.
//
// 聊天室模型

#import <Foundation/Foundation.h>
#import <GCPublic/GCFamilyModel.h>
@class GCChatSquareItem;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatSquareModel_MY7 : NSObject


/// 是否有下一页
@property (nonatomic, assign) BOOL hasNext;

/// 下一页位置
@property (nonatomic, assign) int64_t nextPos;

/// 子项
@property (nonatomic, strong) NSArray <GCChatSquareItem *> * items;

@end


/// 聊天室item子项
@interface GCChatSquareItem : NSObject

/// 家族信息
@property (nonatomic, strong) GCFamilyModel * family;

/// 在线人数
@property (nonatomic, assign) int32_t onlineNum;

/// 日威望值
@property (nonatomic, assign) int64_t dailyExp;

/// 加入红包信息
@property (nonatomic, strong) GCFamilyJoinReward *reward;

@end

NS_ASSUME_NONNULL_END
