//
//  GCMomentPraiseListModel.h
//  Pods
//
//  Created by HuanZheng on 2022/2/15.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCUserModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentPraiseModel_MY7 : NSObject
//用户信息
@property (nonatomic, strong) GCUserModel *user;
//点赞事件戳
@property (nonatomic, assign) int64_t timestamp;
@end

@interface QX9_GCMomentPraiseListModel_MY7 : NSObject
//用户表
@property (nonatomic, copy) NSArray<QX9_GCMomentPraiseModel_MY7 *> *items;
//下一页的position参数
@property (nonatomic, assign) int64_t nextPos;
//是否还有下一页
@property (nonatomic, assign) BOOL hasNext;
@end

NS_ASSUME_NONNULL_END
