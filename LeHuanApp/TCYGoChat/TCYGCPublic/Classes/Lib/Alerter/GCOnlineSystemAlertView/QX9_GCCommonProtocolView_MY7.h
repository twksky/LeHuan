//
//  QX9_GCCommonProtocolView_MY7.h
//  GCPublic
//
//  Created by Apple on 2023/5/12.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN



@interface QX9_GCCommonProtocolView_MY7 : UIView

@property (nonatomic, copy)void(^agreeHandler)(void);

- (instancetype)initWithTitle:(NSString *)title
                          msg:(NSString *)msg;

+ (QX9_GCCommonProtocolView_MY7*)unlockWeChatView;

+ (void)showVideoProtocolView;

+ (void)showMalePayProtocolView;

+ (void)showGiftProtocolView;

+ (void)showBagsProtocolWithTitle:(NSString *)title des:(NSString *)des;

@end

NS_ASSUME_NONNULL_END
