//
//  GCShareAlertView.h
//  AFBrowser
//
//  Created by Yufei on 2022/3/1.
//
// 分享底部弹窗view

#import <UIKit/UIKit.h>
//分享类型
typedef NS_ENUM(NSInteger,GCShareActionType)
{
    GCShareActionTypeNone,
    GCShareActionTypeCycle, //we朋友圈
    GCShareActionTypeWechatFriend, //we好友
};



NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCShareAlertView_MY7 : UIView

/// 关闭按钮点击
@property (nonatomic, copy) void(^closeBlk)(void);
/// 分享点击
@property (nonatomic, copy) void(^shareBlk)(GCShareActionType type);

- (void)attachData:(id)data;
///获取分享海报图片
- (UIImage *)getShareImageForCover;
@end

NS_ASSUME_NONNULL_END
