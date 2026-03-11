//
//  GCPushView.h
//  GCPublic
//
//  Created by alfie on 2022/3/8.
//
//  应用内推送的自定义视图

#import <UIKit/UIKit.h>

/// 推送类型
typedef NS_ENUM(NSUInteger, GCPushType) {
    GCPushTypeChatMsg, ///< 聊天消息
};


@class GCMessage, GCPushView;

@protocol GCPushViewDelegate <NSObject>

- (void)pushView:(GCPushView *)pushView tapActionWithType:(GCPushType)pushType data:(id)data;

@end

@interface GCPushView : UIView

/** 代理 */
@property (nonatomic, weak) id <GCPushViewDelegate>  delegate;

/// 绑定数据
- (void)attachMsg:(GCMessage *)msg displayContent:(id)content;

@end



