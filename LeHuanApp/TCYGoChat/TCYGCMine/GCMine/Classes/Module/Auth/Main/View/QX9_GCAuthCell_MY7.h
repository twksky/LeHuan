//
//  GCAuthCell.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/17.
//
// 认证cell

#import <UIKit/UIKit.h>
#import <GCPublic/GCAuthListModel.h>

NS_ASSUME_NONNULL_BEGIN


@interface QX9_GCAuthCell_MY7 : UITableViewCell

/// 认证按钮点击
@property (nonatomic, copy) void(^authBlk)(GCAuthType type);
/// 初始化
/// @param iconName 图片
/// @param title 文字
/// @param isAuth 是否认证
- (void)setIconName:(NSString *)iconName title:(NSString *)title desc:(NSString *)desc isAuth:(GCAuthStatus)isAuth type:(GCAuthType)type;


@end

NS_ASSUME_NONNULL_END
