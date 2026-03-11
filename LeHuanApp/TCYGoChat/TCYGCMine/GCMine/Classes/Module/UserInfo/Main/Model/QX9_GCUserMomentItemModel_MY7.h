//
//  GCUserMomentItemModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/25.
//
//  个人详情 动态项

#import <Foundation/Foundation.h>
@class GCUserMomentItem;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserMomentItemModel_MY7 : NSObject

@property (nonatomic,assign) BOOL hasNext;     // false, //是否有下一页
@property (nonatomic,assign) int64_t nextPos;     // "0", //下一页页码
@property (nonatomic,copy) NSArray <GCUserMomentItem *> *items; //动态图片数组

/// 总数
@property (nonatomic, assign) int32_t total;
@end


/// 用户动态水平显示图片 模型
@interface TCYGCUserMomentItem : NSObject

@property (nonatomic, copy) NSString * url;

@end

NS_ASSUME_NONNULL_END
