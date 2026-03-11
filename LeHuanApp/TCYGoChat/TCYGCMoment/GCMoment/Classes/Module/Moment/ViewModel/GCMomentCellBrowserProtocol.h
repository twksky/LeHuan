//
//  GCMomentCellBrowserProtocol.h
//  GCMoment
//
//  Created by HuanZheng on 2022/2/15.
//

#import <Foundation/Foundation.h>

@class UIView;

NS_ASSUME_NONNULL_BEGIN

@protocol GCMomentCellBrowserProtocol <NSObject>

/// 获取正在预览的图片/视频 对应的列表里的UIImageView
- (UIView *)getPreViewingRelationViewWithIndex:(NSUInteger)index;

@end

NS_ASSUME_NONNULL_END
