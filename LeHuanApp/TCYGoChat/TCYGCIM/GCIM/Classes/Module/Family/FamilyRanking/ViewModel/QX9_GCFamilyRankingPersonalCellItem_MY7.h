//
//  GCFamilyRankingPersonalCellItem.h
//  GCIM
//
//  Created by HuanZheng on 2022/3/3.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyRankingPersonalCellItem_MY7 : NSObject
//排名
@property (nonatomic, assign) NSUInteger rank;
//名称
@property (nonatomic, copy) NSString *nickName;
//头像
@property (nonatomic, copy) NSString *avatarUrl;
//指数名称
@property (nonatomic, copy) NSString *valueTitle;
//指数值
@property (nonatomic, copy) NSString *value;
//贵族icon
@property (nonatomic, copy) NSString *nobleIconUrl;
//是否为男性
@property (nonatomic, assign) BOOL isMan;
//年龄
@property (nonatomic, copy) NSString *age;
//魅力或土豪等级
@property (nonatomic, copy) NSString *level;
//是否为魅力（否为土豪）
@property (nonatomic, assign) BOOL isCharmType;
//用户id
@property (nonatomic, assign) int64_t userId;
@end

NS_ASSUME_NONNULL_END
