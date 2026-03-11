//
//  GCMyPageModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/14.
//
// 我的 好友数等

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMyPageModel_MY7 : NSObject

/// 好友个数
@property (nonatomic, assign) int64_t friends;

/// 关注个数
@property (nonatomic, assign) int64_t follow;

/// 粉丝数
@property (nonatomic, assign) int64_t fans;

/// 被搭讪个数
@property (nonatomic, assign) int64_t beGreet;

/// 谁看过我个数
@property (nonatomic, assign) int64_t beVisited;

/// 谁看过我头像
@property (nonatomic, copy) NSString * beVisitIcon;


@end

NS_ASSUME_NONNULL_END
