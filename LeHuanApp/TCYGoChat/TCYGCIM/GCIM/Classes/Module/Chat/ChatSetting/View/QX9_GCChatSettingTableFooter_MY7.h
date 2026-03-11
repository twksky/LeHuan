//
//  GCChatSettingTableFooter.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/18.
//
// 聊天-设置-关注/取消关注 footer

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, GCChatSettingTableFooterType) {
    GCChatSettingTableFooterTypePayAttention,    //关注
    GCChatSettingTableFooterTypeCancelAttention, //取消关注
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatSettingTableFooter_MY7 : UIView
//点击回调
@property (nonatomic, copy) void(^clickHandler)(void);

/// 刷新
- (void)reloadWithType:(GCChatSettingTableFooterType)type clickHandler:(void(^)(void))clickHandler;

@end

NS_ASSUME_NONNULL_END
