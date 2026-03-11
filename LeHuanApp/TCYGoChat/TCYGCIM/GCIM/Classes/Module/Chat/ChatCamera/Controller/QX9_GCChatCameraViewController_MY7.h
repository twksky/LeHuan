//
//  GCChatCameraViewController.h
//  GCIM
//
//  Created by xqh on 2022/1/27.
//
// 消息-录制小视频


#import <GCPublic/GCBaseViewController.h>

NS_ASSUME_NONNULL_BEGIN

@protocol GCChatCameraViewControllerDelegate <NSObject>

- (void)takeVideoDidSuccess:(NSString *)filePath thumImg:(NSString *)thumUrl duration:(NSTimeInterval)duration size:(CGSize)size fileLength:(NSInteger)fileLength;

@end

@interface QX9_GCChatCameraViewController_MY7 : GCBaseViewController

@property (nonatomic, weak) id<GCChatCameraViewControllerDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
