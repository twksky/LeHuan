//
//  GCOnlineLabelView.h
//  AFBrowser
//
//  Created by Apple on 2023/4/23.
//

#import <UIKit/UIKit.h>


@class GCUserOnlineItem;

NS_ASSUME_NONNULL_BEGIN


// 在线标签样式
typedef NS_ENUM(NSUInteger, GCOnlineLabelViewStyle) {
    GCOnlineLabelViewStyle_None = 0,        // 没有背景
    GCOnlineLabelViewStyle_Block = 1,       ///有背景
};



@interface QX9_GCOnlineLabelView_MY7 : UIView

- (instancetype)initWithFontSize:(CGFloat)font
                           style:(GCOnlineLabelViewStyle)style;

- (void)reloadWithText:(NSString *)text
                online:(BOOL)online;

- (void)reloadWithOnlineItem:(GCUserOnlineItem *)onlineItem;


- (CGFloat)height;
- (CGFloat)width;

@end

NS_ASSUME_NONNULL_END
