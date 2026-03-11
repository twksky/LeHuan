//
//  GCAudioRoomOnlineTableViewCellItem.h
//  GCRoom
//
//  Created by HuanZheng on 2022/4/6.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAudioRoomOnlineTableViewCellItem_MY7 : NSObject
//名称
@property (nonatomic, copy) NSString *nickName;
//头像
@property (nonatomic, copy) NSString *avatarUrl;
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
@end

NS_ASSUME_NONNULL_END
