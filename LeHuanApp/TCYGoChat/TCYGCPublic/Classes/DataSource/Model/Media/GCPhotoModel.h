//
//  GCPhotoModel.h
//  Pods
//
//  Created by HuanZheng on 2022/2/10.
//
// 服务端返回的图片数据模型

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface GCPhotoModel : NSObject
//图片地址
@property (nonatomic, copy) NSString *src;
//宽
@property (nonatomic, assign) int32_t width;
//高
@property (nonatomic, assign) int32_t height;

/// 校验宽高是否合法
- (BOOL)validPhotoSize;

@end

NS_ASSUME_NONNULL_END
