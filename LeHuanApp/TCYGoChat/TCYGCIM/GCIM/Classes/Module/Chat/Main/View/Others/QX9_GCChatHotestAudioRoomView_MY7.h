//
//  GCChatHotestAudioRoomView.h
//  GCIM
//
//  Created by xqh on 2022/5/5.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatHotestAudioRoomView_MY7 : UIView

@property (nonatomic, assign) int64_t roomId;

@property (nonatomic, copy) void(^clickHandler)(int64_t roomId);



- (void)attachDataWithName:(NSString *)name avatar:(NSString *)avatar roomId:(int64_t)roomId;

@end

NS_ASSUME_NONNULL_END
