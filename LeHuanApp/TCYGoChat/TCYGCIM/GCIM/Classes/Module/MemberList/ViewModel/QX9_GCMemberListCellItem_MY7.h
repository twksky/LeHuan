//
//  GCMemberListCellItem.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/14.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMemberListCellItem_MY7 : NSObject
//头像
@property (nonatomic, copy) NSString *avatarUrl;
//昵称
@property (nonatomic, copy) NSString *nickName;
///显示红名
@property (nonatomic, assign) BOOL showRedName;

//贵族图标
@property (nonatomic, copy) NSString *nobleIconUrl;
//年龄
@property (nonatomic, copy) NSString *age;
//魅力值
@property (nonatomic, assign) NSUInteger charmLevel;
//威望值
@property (nonatomic, assign) int64_t prestige;
//是否显示威望值
@property (nonatomic, assign) BOOL showPrestige;
//是否为男性
@property (nonatomic, assign) BOOL isMan;
//是否是自己
@property (nonatomic, assign) BOOL isMe;
//点击事件
@property (nonatomic, copy) void(^didSelectHandler)(void);


@end

NS_ASSUME_NONNULL_END
