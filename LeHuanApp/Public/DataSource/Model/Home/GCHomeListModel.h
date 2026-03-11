//
//  GCHomeListModel.h
//  GCPublic
//
//  Created by pst on 2022/2/14.
//
//  首页列表model
#import <Foundation/Foundation.h>
#import "TAUserModel.h"
NS_ASSUME_NONNULL_BEGIN



@interface GCHomeListItemModel : NSObject
/** 用户信息 */
@property (nonatomic, strong) TAUserModel *user;
/** 距离 单位:m */
@property (nonatomic, assign) int64_t distance;

// 是否在线
//@property (nonatomic ,assign) BOOL online;

// 最近活跃时间
//@property (nonatomic, assign)int64_t latestActive;

@property (nonatomic, strong)GCUserOnlineItem *onlineItem;

// 相册数据
@property (nonatomic, strong)NSArray *pictures;

// 视频播放地址
@property (nonatomic ,copy)NSString *videoLink;

// 视频封面
@property (nonatomic, copy)NSString *videoPhoto;


@property (nonatomic, assign)int32_t creditScore;

// 置信分icon
@property (nonatomic ,copy)NSString *creditIcon;


@end

@interface GCHomeListModel : NSObject
// 列表
@property (nonatomic, strong) NSMutableArray<GCHomeListItemModel *> *items;
@end

NS_ASSUME_NONNULL_END
