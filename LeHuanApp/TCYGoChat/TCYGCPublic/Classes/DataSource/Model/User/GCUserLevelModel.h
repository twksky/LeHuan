//
//  GCUserLevelModel.h
//  GCPublic
//
//  Created by alfie on 2022/4/20.
//
//  用户等级模型（财富、魅力、亲密度等级）

#import <Foundation/Foundation.h>

@interface GCUserLevelModel : NSObject

/// 经验
@property (nonatomic, assign) int64_t exp;

/// 等级
@property (nonatomic, assign) int32_t level;

/// 图标
@property (nonatomic, copy) NSString * icon;

/// 名称
@property (nonatomic, copy) NSString * name;

/// 下一级需要的经验
@property (nonatomic, assign) int64_t nextLevelExp;

/// 下一个等级名字
@property (nonatomic, copy) NSString * nextLevelName;


/// 记录亲密度更新时间
@property (nonatomic, assign)int64_t clientUpdateTime;



@end



