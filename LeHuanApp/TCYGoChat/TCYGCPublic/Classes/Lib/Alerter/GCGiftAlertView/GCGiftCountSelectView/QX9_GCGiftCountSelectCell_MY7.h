//
//  GCGiftCountSelectCell.h
//  GCPublic
//
//  Created by HuanZheng on 2022/1/24.
//
// 送出礼物个数选择列表

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftCountSelectCell_MY7 : UITableViewCell
//点击回调
@property (nonatomic, copy) void(^didSelectHandler)(void);

/// 刷新cell数据
/// @param count 个数
/// @param desc 描述
/// @param showLine 是否显示分割线
- (void)reloadWithCount:(NSUInteger)count desc:(NSString *)desc showLine:(BOOL)showLine;
@end

NS_ASSUME_NONNULL_END
