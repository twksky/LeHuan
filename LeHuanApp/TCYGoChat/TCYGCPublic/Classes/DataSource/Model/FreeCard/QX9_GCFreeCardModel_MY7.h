//
//  QX9_GCFreeCardModel_MY7.h
//  AFBrowser
//
//  Created by Apple on 2024/1/4.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCFreeCardItem_MY7;

@interface QX9_GCFreeCardModel_MY7 : NSObject

@property (nonatomic, strong) NSArray<QX9_GCFreeCardItem_MY7 *> *items;


// 不能免费视频的用户id
@property (nonatomic, strong) NSArray *videoCanNot;

// 不能免费语音的用户id
@property (nonatomic, strong) NSArray *voiceCanNot;


// 是否有免费视频聊天卡
- (BOOL)hasFreeVideoCard;

// 是否有免费语音聊天卡
- (BOOL)hasFreeVoiceCard;

// 是否有免费语音聊天卡
- (BOOL)hasFreeChatCard;


- (BOOL)isVideoFreeForUserId:(int64_t)userId;

- (BOOL)isVoiceFreeForUserId:(int64_t)userId;

- (QX9_GCFreeCardItem_MY7 *)getFreeVideoCard;
- (QX9_GCFreeCardItem_MY7 *)getFreeChatCard;

@end



@interface QX9_GCFreeCardItem_MY7 : NSObject

@property (nonatomic ,assign) int32_t count;

@property (nonatomic, copy)NSString *icon;

// 道具类型
@property (nonatomic, assign)int32_t kind;

// 过期时间
@property (nonatomic ,assign)int64_t expireTime;

@property (nonatomic, copy) NSString *time;

@end

NS_ASSUME_NONNULL_END
