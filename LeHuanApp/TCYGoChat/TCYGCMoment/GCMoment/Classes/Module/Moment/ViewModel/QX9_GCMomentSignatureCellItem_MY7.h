//
//  GCMomentSignatureCellItem.h
//  GCMoment
//
//  Created by HuanZheng on 2022/1/19.
//
// 动态列表-签名cellItem

#import "TCYGCMomentBaseCellItem.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentSignatureCellItem_MY7 : GCMomentBaseCellItem
//签名内容
@property (nonatomic, copy) NSString *signatureContent;
//签名时间
@property (nonatomic, copy) NSString *signatureTime;

@end

NS_ASSUME_NONNULL_END
