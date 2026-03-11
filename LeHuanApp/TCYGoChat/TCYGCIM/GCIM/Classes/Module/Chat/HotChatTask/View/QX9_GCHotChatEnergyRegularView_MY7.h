//
//  GCHotChatEnergyRegularView.h
//  GCIM
//
//  Created by pst on 2022/4/13.
//
//  热聊-活动规则
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN


@interface QX9_GCHotChatEnergyRegularView_MY7 : UIView

//点击关闭
@property (nonatomic, copy) void(^closeActionHandler)(void);
/* 图片地址 */
@property(nonatomic,copy)NSString *imageUrl;

@end



NS_ASSUME_NONNULL_END
