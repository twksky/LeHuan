//
//  GCChatWishGuideView.h
//  GCIM
//
//  引导用户点击心愿单按钮的气泡 + 手指引导视图
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, GCChatWishGuideScene) {
    /// 女角色视角（图一）
    GCChatWishGuideSceneFemale = 0,
    /// 男角色视角（图二）
    GCChatWishGuideSceneMale  = 1,
};

/// 底部心愿单按钮的新功能引导
@interface GCChatWishGuideView : UIView

@property (nonatomic, assign) int64_t targetId;

/// 便捷展示方法，会自动覆盖在传入的父视图上
/// @param superView 承载的父视图，一般传聊天页面的 view
/// @param scene 场景：女/男
+ (void)showInView:(UIView *)superView
             scene:(GCChatWishGuideScene)scene targetId:(int64_t)targetId;

@end

NS_ASSUME_NONNULL_END


