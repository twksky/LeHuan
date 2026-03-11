//
//  GCMomentVideoCellItem.m
//  GCMoment
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentVideoCellItem_MY7.h"
#import "QX9_GCMomentBaseCell_MY7.h"

@implementation QX9_GCMomentVideoModel_MY7

@end

@implementation QX9_GCMomentVideoCellItem_MY7

/// 返回视频显示区域大小
- (CGSize)videoContentSize {
    CGFloat radio = self.video.width / self.video.height;
    if (radio > 1) {
        return CGSizeMake(182, 182 / radio);
    } else if (radio < 1) {
        return CGSizeMake(182 * radio, 182);
    } else {
        return CGSizeMake(182, 182);
    }
    return CGSizeZero;
}

/// 开始播放视频
- (void)startPlayVideo {
    
}

/// 停止播放视频
- (void)stopPlayVideo {
    
}

#pragma mark - GCMomentCellBrowserProtocol
- (UIView *)getPreViewingRelationViewWithIndex:(NSUInteger)index {
    if ([self.cell conformsToProtocol:@protocol(GCMomentCellBrowserProtocol)]) {
        id<GCMomentCellBrowserProtocol> cell = (id<GCMomentCellBrowserProtocol>)self.cell;
        return [cell getPreViewingRelationViewWithIndex:index];
    }
    return nil;
}

@end
