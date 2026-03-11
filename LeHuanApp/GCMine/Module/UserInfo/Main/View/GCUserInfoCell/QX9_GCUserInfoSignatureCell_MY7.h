//
//  GCUserInfoSignatureCell.h
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//
//  用户详情 签名cell

#import "QX9_GCUserInfoBaseCell_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserInfoSignatureCell_MY7 : QX9_GCUserInfoBaseCell_MY7


/// 设置数据
/// @param text 数据
/// @param hasRealText 是否有真实的数据，NO：需要显示默认的文本
- (void)setCellText:(NSString *)text title:(NSString *)title hasRealText:(BOOL)hasRealText;
@end

NS_ASSUME_NONNULL_END
