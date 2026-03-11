//
//  QX9_GCVideoListModel_MY7.h
//  GCIM
//
//  Created by Apple on 2023/7/6.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCVideoListModel_MY7 : NSObject


@property (nonatomic, assign) int64_t userId; // userId

@property (nonatomic, copy) NSString *name; // 用户昵称

@property (nonatomic, copy) NSString *icon; //用户头像

@property (nonatomic, assign) int64_t coin; //金币/分钟

@property (nonatomic ,copy)NSString *videoUrl; //视频秀链接

@property (nonatomic, copy)NSString *videoPic; //视频秀封面


@end


@interface QX9_GCVideoShowResponseModel_MY7 : NSObject

@property (nonatomic, assign) int64_t uuid;

@property (nonatomic, copy) NSArray<QX9_GCVideoListModel_MY7 *> *users;

@end

NS_ASSUME_NONNULL_END
