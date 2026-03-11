//
//  GCMatchMakingLevelModel.h
//  GCRoom
//
//  Created by alfie on 2022/6/29.
//
//  相亲房-档位信息（动画、心动值档位）

#import <Foundation/Foundation.h>

@class GCMatchMakingLevelInfoModel;

@interface QX9_GCMatchMakingLevelModel_MY7 : NSObject

/** items */
@property (nonatomic, strong) NSArray <GCMatchMakingLevelInfoModel *> *items;

@end


@interface GCMatchMakingLevelInfoModel : NSObject

/** id */
@property (nonatomic, assign) int64_t           levelId;

/** 心动值门槛 */
@property (nonatomic, assign) int64_t           value;

/** 心动旅行名 */
@property (nonatomic, copy) NSString            *name;

/** 动画地址 */
@property (nonatomic, copy) NSString            *url;

@end


