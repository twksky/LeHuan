//
//  GCFriendInfoCellItem.h
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/14.
//
//  消息-好友-好友cellItem

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFriendInfoCellItem_MY7 : NSObject
//唯一id, 外部设置了userId
@property (nonatomic, assign) int64_t itemId;
//头像地址
@property (nonatomic, copy) NSString *iconUrl;
//名字
@property (nonatomic, copy) NSString *name;
//是否显示红名
@property (nonatomic, assign) BOOL showRedName;
//是否为男性
@property (nonatomic, assign) BOOL isMan;
//年龄
@property (nonatomic, copy) NSString *age;
//是否隐藏性别年龄
@property (nonatomic, assign) BOOL hideSexAgeView;
//是否为好友
@property (nonatomic, assign) BOOL isFriend;
//是否展示亲密度
@property (nonatomic, assign) BOOL showCloseValue;
//亲密度
@property (nonatomic, copy) NSString *closeValue;
//亲密度等级
@property (nonatomic ,assign) int32_t closeLevel;

//是否展示亲密度icon
@property (nonatomic, assign) BOOL showCloseIcon;
//是否处于播放状态
@property (nonatomic, assign) BOOL isPlaying;
//是否展示关注按钮
@property (nonatomic, assign) BOOL showAttentionBtn;
//是否为我的家族
@property (nonatomic, assign) BOOL isMyFamily;
//首字母
@property (nonatomic, copy) NSString *firstLetter;

//在线状态数据
@property (nonatomic, strong)GCUserOnlineItem *onlineItem;

/** 音频数据 */
@property (nonatomic, strong, readonly) MWAudioItem *audioItem;
//点击事件
@property (nonatomic, copy) void(^didSelectHandler)(id item);
//长按事件
@property (nonatomic, copy) void(^longPressHanlder)(id item);
//关注事件
@property (nonatomic, copy) void(^attentionHanlder)(id item);
//音频播放状态改变
@property (nonatomic, copy) void(^audioStateChangeHandler)(BOOL isPlaying);



/// 修改音频播放状态 播放-停止 停止-播放
- (void)changePlayState;

/// 创建audioItem
/// @param audioUrl 音频地址
/// @param duration 时长
- (void)setupAudioItemWithUrl:(NSString *)audioUrl duration:(int)duration;

@end

NS_ASSUME_NONNULL_END
