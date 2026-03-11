//
//  GCPhotoModel.m
//  Pods
//
//  Created by HuanZheng on 2022/2/10.
//

#import "GCPhotoModel.h"

@implementation GCPhotoModel

/// 校验宽高是否合法
- (BOOL)validPhotoSize {
    return self.width && self.height;
}

@end
