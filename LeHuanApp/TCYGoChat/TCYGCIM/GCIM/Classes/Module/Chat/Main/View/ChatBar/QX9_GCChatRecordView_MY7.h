//
//  GCChatRecordView.h
//  GCIM
//
//  Created by xqh on 2022/1/25.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCChatRecordView_MY7;
@protocol GCChatRecordViewDelegate <NSObject>

- (void)chatRecordView:(QX9_GCChatRecordView_MY7 *)view finishRecordFilePath:(NSString *)filePath duration:(int)duration;

@end

@interface QX9_GCChatRecordView_MY7 : UIView

@property (nonatomic, weak) id<GCChatRecordViewDelegate> delegate;

///显示
- (void)touchShowWithPoint:(CGPoint)point inView:(UIView * _Nullable)view;
///移动手指
- (void)touchChangeWithPoint:(CGPoint)point;
///结束长按
- (void)touchEndWithPoint:(CGPoint)point;

@end

NS_ASSUME_NONNULL_END
