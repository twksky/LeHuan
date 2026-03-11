//
//  GCRecommendVideoModel.h
//  GCInteraction
//
//  Created by alfie on 2022/7/7.
//
//  视频推荐模型

#import <Foundation/Foundation.h>
#import "GCVideoRecommendModel.h"

@class GCRecommendVideoModel;

#pragma mark - 🌺🌺 列表模型
@interface GCRecommendVideoListModel : NSObject

/** items */
@property (nonatomic, strong) NSArray <GCRecommendVideoModel *>  *items;

/** 是否有下一页 */
@property (nonatomic, assign) BOOL            hasNext;

/** 下一页标志 */
@property (nonatomic, assign) int64_t         nextPos;

@end


#pragma mark - 🌺🌺 推荐视频模型
@interface GCRecommendVideoModel : NSObject

/** 用户信息 */
@property (nonatomic, strong) GCUserModel       *user;

/** 视频信息 */
@property (nonatomic, strong) GCRecommendVideoInfo *video;

/// 获取年龄：25岁
- (NSString *)age;

@end



