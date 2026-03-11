//
//  GCFamilyRecListModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/26.
//
// 家族推荐model

#import <Foundation/Foundation.h>
@class GCFamilyRecItem;
NS_ASSUME_NONNULL_BEGIN

/// 推荐家族列表
@interface QX9_GCFamilyRecListModel_MY7 : NSObject

/// 推荐项
@property (nonatomic, strong) NSArray <GCFamilyRecItem *> * recommends;

//自定义字段，最后一次拉取的时间
@property (nonatomic, assign) int64_t lastTime;

@end

@interface GCFamilyRecItem : NSObject

@property (nonatomic, assign) int64_t familyId; //家族id
@property (nonatomic, copy) NSString * name; //家族名称
@property (nonatomic, copy) NSString * avatar; //家族头像

@end

NS_ASSUME_NONNULL_END
