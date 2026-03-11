//
//  GCCreateAudioRoomProvacyView.h
//  AFBrowser
//
//  Created by pst on 2022/4/21.
//
//  协议view
#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCCreateAudioRoomProvacyView_MY7 : UIView

// 初始化 isPlayRoom：是否是娱乐房
- (instancetype)initWithIsPlayRoom:(BOOL)isPlayRoom;

//点击同意/不同意
@property (nonatomic, copy) void(^clickAgreeActionHandler)(BOOL isAgree);
//点击协议
@property (nonatomic, copy) void(^clickProvacyActionHandler)(void);

@end

NS_ASSUME_NONNULL_END
