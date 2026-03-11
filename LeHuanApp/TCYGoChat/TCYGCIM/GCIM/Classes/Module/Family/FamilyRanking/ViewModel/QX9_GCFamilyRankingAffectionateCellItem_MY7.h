//
//  GCFamilyRankingAffectionateCellItem.h
//  GCIM
//
//  Created by HuanZheng on 2022/3/3.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyRankingAffectionateCellItem_MY7 : NSObject
//排名
@property (nonatomic, assign) NSUInteger rank;
//名字
@property (nonatomic, copy) NSString *nickName;
//名字2
@property (nonatomic, copy) NSString *nickName2;
//头像
@property (nonatomic, copy) NSString *avatarUrl;
//头像2
@property (nonatomic, copy) NSString *avatarUrl2;
//亲密度
@property (nonatomic, copy) NSString *value;
//用户id
@property (nonatomic, assign) int64_t userId;

@end

NS_ASSUME_NONNULL_END
