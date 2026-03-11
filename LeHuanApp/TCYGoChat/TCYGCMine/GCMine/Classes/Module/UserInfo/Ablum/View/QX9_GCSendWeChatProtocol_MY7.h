//
//  QX9_GCSendWeChatProtocol_MY7.h
//  GCMine
//
//  Created by Apple on 2023/5/19.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCSendWeChatProtocol_MY7 : UIView
/// 取消回调
@property (nonatomic, copy) void(^cancelHandler)(void);

@property (nonatomic, copy) void(^enterHandler)(void);

@property (nonatomic, assign)int64_t conversationId;
@end

NS_ASSUME_NONNULL_END
