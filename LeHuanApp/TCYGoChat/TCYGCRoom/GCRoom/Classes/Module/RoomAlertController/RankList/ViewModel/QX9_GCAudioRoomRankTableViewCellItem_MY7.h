//
//  GCAudioRoomRankTableViewCellItem.h
//  Pods
//
//  Created by HuanZheng on 2022/4/6.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAudioRoomRankTableViewCellItem_MY7 : NSObject
//排名
@property (nonatomic, assign) NSUInteger rank;
//名称
@property (nonatomic, copy) NSString *nickName;
//头像
@property (nonatomic, copy) NSString *avatarUrl;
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
//用户id
@property (nonatomic, assign) int64_t userId;
//点击回调
@property (nonatomic, copy) void(^didSelectHandler)(int64_t userId);

/// 设置显示的value
- (void)setupValue:(NSInteger)value;

@end

NS_ASSUME_NONNULL_END
