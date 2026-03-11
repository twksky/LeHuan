//
//  GCGiftStoreListCell.h
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/26.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftStoreListCell_MY7 : UICollectionViewCell

/// 刷新cell数据
/// @param iconUrl 图标地址
/// @param name 礼物名
/// @param coinCount 礼物金币
/// @param bagNum 背包中礼物数量 （<1 不显示）
- (void)reloadWithIconUrl:(NSString *)iconUrl name:(NSString *)name coinCount:(NSUInteger)coinCount bagNum:(int64_t)bagNum shiti:(BOOL)shiti;

/// 更新背景色
/// @param color color
- (void)reloadBgColor:(UIColor *)color;
@end

NS_ASSUME_NONNULL_END
