//
//  GCSendRedPacketView.h
//  GCIM
//
//  Created by xqh on 2022/1/30.
//

#import <UIKit/UIKit.h>
#import <GCPublic/GCDefines_Enum.h>

@class QX9_GCSendRedPacketView_MY7;
NS_ASSUME_NONNULL_BEGIN

@protocol GCSendRedPacketViewDelegate <NSObject>

/// 发送红包
/// @param sendRedPacketView GCSendRedPacketView
/// @param title 红包标题
/// @param num 红包金币数
/// @param count 红包数
- (void)sendRedPacket:(QX9_GCSendRedPacketView_MY7 *)sendRedPacketView title:(NSString *)title goldNum:(int64_t)num packetCount:(int)count;

@end

@interface QX9_GCSendRedPacketView_MY7 : UIView

@property (nonatomic, weak) id<GCSendRedPacketViewDelegate> delegate;

- (id)init __attribute__((unavailable("init not available, call initWithFrame:withType instead")));
- (id)new __attribute__((unavailable("new not available, call initWithFrame:withType instead")));


- (instancetype)initWithFrame:(CGRect)frame withType:(GCConversationType)type conversationId:(int64_t)conversationId;
- (void)showInView:(UIView *)view;

+ (instancetype)showWithType:(GCConversationType)type conversationId:(int64_t)conversationId inView:(UIView *)view complete:(void(^_Nullable)(BOOL isSuccess))complete;

@end

NS_ASSUME_NONNULL_END
