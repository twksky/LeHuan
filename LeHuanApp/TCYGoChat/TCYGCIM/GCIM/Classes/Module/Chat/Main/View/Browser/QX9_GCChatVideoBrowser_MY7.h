//
//  QX9_GCChatVideoBrowser_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/6/9.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatVideoBrowser_MY7 : NSObject

- (void)browserVideoLink:(NSString *)videoLink pic:(NSString *)videoPic currentIndex:(NSUInteger)currentIndex;

@property (nonatomic, weak)UIView *transView;

@property (nonatomic, copy) void(^didDismiss)(void);

@property (nonatomic, copy) void(^videoCallHandler)(void);


@end

NS_ASSUME_NONNULL_END
