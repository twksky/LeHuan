//
//  GCMomentPraiseCell.h
//  Pods
//
//  Created by HuanZheng on 2022/2/16.
//
// 动态点赞cell

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentPraiseCell_MY7 : UITableViewCell

/// 刷新cell数据
/// @param avatarUrl 头像
/// @param name 名字
/// @param timeStr 时间
/// @param showSofaIcon 是否显示沙发icon
/// @param isSelf 是否为楼主本身
/// @param showRedName 是否显示红名
- (void)reloadCellWithAvatarUrl:(NSString *)avatarUrl
                           name:(NSString *)name
                        timeStr:(NSString *)timeStr
                   showSofaIcon:(BOOL)showSofaIcon
                         isSelf:(BOOL)isSelf
                    showRedName:(BOOL)showRedName;

@end

NS_ASSUME_NONNULL_END
