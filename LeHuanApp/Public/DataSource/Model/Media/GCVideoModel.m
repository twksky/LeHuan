//
//  GCVideoModel.m
//  Pods
//
//  Created by HuanZheng on 2022/2/10.
//

#import "GCVideoModel.h"

@implementation GCVideoModel

/// 校验宽高是否合法
- (BOOL)validVideoSize {
    return self.width && self.height;
}

@end
